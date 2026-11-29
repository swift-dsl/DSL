import DSL
import Foundation
import Provenance
import Testing

private enum DSLTestFailure: Error {
    case failed
    case lowering
}

@main
struct DSLTestMain {
    static func main() async throws {
        let reporter = PlainTextTestReporter()
        let result = await TestRunner.run(
            DSLFlowSuite.suite,
            sink: reporter
        )
        let output = await reporter.rendered()
        if !output.isEmpty {
            print(output)
        }
        if result.isFailure {
            throw DSLTestFailure.failed
        }
    }
}

enum DSLFlowSuite {
    static let suite = TestSuite("dsl", title: "DSL") {
        Test("provenance-rules") { try provenanceRules() }
        Test("provenance-sentence") { try provenanceSentence() }
        Test("theme-tokens") { try themeTokens() }
    }

    static let author = ProvenancePerson(rawValue: "Ada")
    static let reviewer = ProvenancePerson(rawValue: "Ben")

    static func provenanceRules() throws {
        func violation(_ raw: Provenance.Raw) -> Provenance.Violation? {
            do {
                _ = try Provenance(raw)
                return nil
            } catch {
                return error
            }
        }

        let sessions = Provenance.Source.sessions(count: 14, years: 2025...2026)

        try Expect.equal(
            violation(.init(involvement: .derived, control: .instructed(by: author), sources: [sessions], audience: .internal)),
            .clientSourcesNeedRedaction,
            "client sources need redaction"
        )
        try Expect.equal(
            violation(.init(involvement: .derived, control: .instructed(by: author), sources: [sessions], redaction: .init(.pseudonymized), review: .reviewed(by: reviewer, on: "2026-11-12"), audience: .public)),
            .publicClientSourcesNeedAnonymization,
            "public client sources need anonymization"
        )
        try Expect.equal(
            violation(.init(involvement: .derived, control: .instructed(by: author), sources: [sessions], redaction: .init(.aggregated, by: .automatic), review: .reviewed(by: reviewer, on: "2026-11-12"), audience: .public)),
            .publicAutomaticRedactionNeedsCheck,
            "public automatic redaction needs a check"
        )
        try Expect.equal(
            violation(.init(involvement: .drafted, control: .handGuided(by: author), audience: .public)),
            .publicGeneratedTextNeedsReview,
            "public generated text needs review"
        )
        try Expect.equal(
            violation(.init(involvement: .drafted, control: .automatic, review: .reviewed(by: reviewer, on: "2026-11-12"), audience: .internal)),
            .unattendedGenerationNeedsTrace,
            "unattended generation needs a trace"
        )
        try Expect.equal(
            violation(.init(involvement: .assisted, control: .supervised(by: author), trace: .init(sessions: ["540E0A9F-3C9C-4BE2-8A7A-61F8695EE1B8"], build: .init(commit: "abc", clean: false)), audience: .public)),
            .publicDirtyBuildNeedsAcknowledgement,
            "public dirty build needs acknowledgement"
        )
        try Expect.equal(
            violation(.init(involvement: .assisted, control: .supervised(by: author), trace: .init(sessions: []), audience: .internal)),
            .traceNeedsSessions,
            "trace needs sessions"
        )
        try Expect.equal(
            violation(.init(involvement: .assisted, control: .handGuided(by: author), audience: .public)),
            nil,
            "assisted, hand-guided text needs nothing more"
        )

        let internalDirty = try Provenance(
            .init(involvement: .assisted, control: .supervised(by: author), trace: .init(sessions: ["540E0A9F-3C9C"], build: .init(commit: "abc", clean: false)), audience: .internal)
        )
        try Expect.true(internalDirty.isFromDirtyBuild, "internal dirty build is allowed and flagged")

    }

    static func provenanceSentence() throws {
        let provenance = try Provenance(
            .init(
                involvement: .drafted,
                control: .instructed(by: author),
                sources: [.sessions(count: 14, years: 2025...2026), .literature],
                redaction: .init(.aggregated, by: .automaticChecked(by: reviewer)),
                review: .reviewed(by: reviewer, on: "2026-11-12"),
                trace: .init(sessions: ["540E0A9F-3C9C-4BE2-8A7A-61F8695EE1B8"], build: .init(commit: "0123456789abcdef", clean: true)),
                audience: .public
            )
        )

        try Expect.equal(
            provenance.sentence(.dutch),
            "Opgesteld met AI in opdracht van Ada, op basis van 14 sessietranscripten (2025–2026) en literatuur; geaggregeerd, nagelezen door Ben op 12-11-2026.",
            "dutch sentence"
        )
        try Expect.equal(
            provenance.sentence(.english),
            "Drafted with AI as instructed by Ada, based on 14 session transcripts (2025–2026) and literature; aggregated, reviewed by Ben on 2026-11-12.",
            "english sentence"
        )

        guard case .group(let role, _, .collection(let blocks)) = provenance.structuredContent(.english),
              role == .note,
              case .definitions(let details) = blocks.last
        else {
            throw DSLTestFailure.lowering
        }

        try Expect.equal(
            details.last?.description,
            .paragraph([.code("540E0A9F · build 0123456789")]),
            "trace shows the short session id and build"
        )

        let decoded = try JSONDecoder().decode(Provenance.self, from: JSONEncoder().encode(provenance))
        try Expect.equal(decoded, provenance, "codable round trip")

    }

    static func themeTokens() throws {
        let site = Theme.Tokens(
            colors: [.brand: ThemeColor(hex: 0x0F4C81)],
            darkColors: [.surface: ThemeColor(hex: 0x111827)],
            radii: [.m: 0.6]
        )
        let tokens = Theme.Tokens.standard.merging(site)

        try Expect.equal(tokens.color(.brand)?.hex, "#0f4c81", "site colour over the standard")
        try Expect.equal(tokens.color(.text)?.hex, "#1f2328", "standard kept where the site is silent")
        try Expect.equal(tokens.color(.surface, scheme: .dark)?.hex, "#111827", "dark override")
        try Expect.equal(tokens.color(.brand, scheme: .dark)?.hex, "#e6edf3", "standard dark brand kept")
        try Expect.equal(tokens.radii[.m], 0.6, "radius")

        let theme = Theme(tokens: tokens)
        let decoded = try JSONDecoder().decode(Theme.self, from: JSONEncoder().encode(theme))
        try Expect.equal(decoded, theme, "codable round trip")
    }
}
