import DSL
import Foundation
import Provenance
import Testing

private enum DSLTestFailure: Error {
    case lowering
}

@main
struct DSLTestMain {
    static func main() async {
        await TestCLI.run(DSLFlowSuite.suite)
    }
}

enum DSLFlowSuite {
    static let suite = TestSuite("dsl", title: "DSL") {
        Test("authorship-kinds") { try authorshipKinds() }
        Test("authorship-unknowns") { try authorshipUnknowns() }
        Test("authorship-glossary") { try authorshipGlossary() }
        Test("provenance-rules") { try provenanceRules() }
        Test("provenance-sentence") { try provenanceSentence() }
        Test("theme-tokens") { try themeTokens() }
        Test("theme-language") { try themeLanguage() }
        Test("theme-language-expression") { try themeLanguageExpression() }
        Test("theme-glow") { try themeGlow() }
        Test("theme-tones") { try themeTones() }
        Test("theme-roles") { try themeRoles() }
        Test("structured-content-markdown") { try structuredContentMarkdown() }
    }

    static let author = ProvenancePerson(rawValue: "Ada")
    static let reviewer = ProvenancePerson(rawValue: "Ben")

    static func structuredContentMarkdown() throws {
        let writer = StructuredContentMarkdown()
        let content: StructuredContent = .collection([
            .heading(level: 2, anchor: nil, content: [.text("Title")]),
            .paragraph([
                .text("A "),
                .strong([.text("bold")]),
                .text(" and "),
                .emphasis([.text("soft")]),
                .text(" line\nwith "),
                .code("code"),
                .text(", "),
                .link(target: .external("https://example.org"), content: [.text("a link")]),
            ]),
            .list(style: .ordered, items: [
                .paragraph([.text("one")]),
                .collection([
                    .paragraph([.text("two")]),
                    .list(style: .unordered, items: [.paragraph([.text("nested")])]),
                ]),
            ]),
            .quote(.paragraph([.text("Said.")]), attribution: [.text("Someone")]),
            .table(
                header: [.paragraph([.text("a|b")]), .paragraph([.text("c")])],
                rows: [[.paragraph([.text("1")]), .paragraph([.text("2")])]]
            ),
            .code(language: "swift", source: "let x = 1"),
            .rule,
        ])

        try Expect.equal(
            writer.markdown(content),
            """
            ## Title

            A **bold** and *soft* line with `code`, [a link](https://example.org)

            1. one
            2. two
              - nested

            > Said.
            >
            > — Someone

            | a\\|b | c |
            | --- | --- |
            | 1 | 2 |

            ```swift
            let x = 1
            ```

            * * *
            """,
            "markdown blocks and inlines"
        )

        try Expect.equal(
            StructuredContentMarkdown(capabilities: .plainText)
                .inline(.link(target: .external("https://example.org"), content: [.text("site")])),
            "site (https://example.org)",
            "a target without hyperlinks shows the URL"
        )

        let away = StructuredContentMarkdown(
            resolver: StructuredContentURLTable(pages: [.init(rawValue: "guide"): "/guide/"]),
            base: "https://example.org/"
        )
        try Expect.equal(
            away.inline([
                .link(target: .page(.init(rawValue: "guide"), anchor: nil), content: [.text("guide")]),
                .text(", "),
                .link(target: .external("//cdn.example.org/x"), content: [.text("cdn")]),
                .text(", "),
                .link(target: .external("https://other.org/"), content: [.text("other")]),
            ]),
            "[guide](https://example.org/guide/), [cdn](//cdn.example.org/x), [other](https://other.org/)",
            "a base makes root-relative URLs absolute, others stay"
        )

        try Expect.equal(
            writer.markdown(.collection([
                .paragraph([.text("# not a heading, *not* bold, snake_case, [x] <b>")]),
                .paragraph([.text("- not a list")]),
                .paragraph([.text("1. not a list either")]),
                .paragraph([.text("2026 was good. -5 degrees")]),
                .paragraph([.code("a `tick`"), .text(" "), .link(target: .external("/a b (c)"), content: [.text("odd")])]),
            ])),
            """
            \\# not a heading, \\*not\\* bold, snake\\_case, \\[x\\] \\<b>

            \\- not a list

            1\\. not a list either

            2026 was good. -5 degrees

            `` a `tick` `` [odd](</a b (c)>)
            """,
            "text reads as itself: markers escaped, code spans and destinations hold their characters"
        )
    }

    static func authorshipKinds() throws {
        typealias Kind = Authorship.Kind
        let opus = AIModel("Opus", generation: "5.5", provider: "Anthropic")
        let cases: [(Authorship, Kind, String, String)] = [
            (
                .init(idea: .by("Ada", help: []), text: .by("Ada", help: []), checks: []),
                .written,
                "Geschreven door Ada, zonder AI; niet nagekeken.",
                "Written by Ada, without AI; not checked."
            ),
            (
                .init(idea: .by("Ada", help: [.structure, .sources]), text: .by("Ada", help: [.phrasing]), checks: [.init(.spelling, by: .model(nil))]),
                .written,
                "Geschreven door Ada, met hulp van AI bij bronnen, opbouw en formulering; op spelling gecontroleerd door AI.",
                "Written by Ada, with AI help on sources, structure and phrasing; spell-checked by AI."
            ),
            (
                .init(idea: .by("Ben"), text: .by("Ada")),
                .written,
                "Bedacht door Ben, geschreven door Ada.",
                "Conceived by Ben, written by Ada."
            ),
            (
                .init(idea: .ai(), text: .by("Ada", "Ben")),
                .proposed,
                "Geschreven door Ada en Ben, naar een voorstel van AI.",
                "Written by Ada and Ben, from an AI proposal."
            ),
            (
                .init(idea: .by("Ada"), text: .together("Ada")),
                .cowritten,
                "Geschreven door Ada en AI.",
                "Written by Ada and AI."
            ),
            (
                .init(idea: .by("Ada"), text: .ai(opus), checks: [.init(.facts, by: .model(opus)), .init(.edited, by: "Ada", on: "2026-07-22")]),
                .composed,
                "Bedacht door Ada, uitgeschreven door AI; op feiten gecontroleerd door AI (Opus 5.5) en bewerkt door Ada op 22 juli 2026.",
                "Conceived by Ada, written out by AI; fact-checked by AI (Opus 5.5) and edited by Ada on 22 July 2026."
            ),
            (
                .init(idea: .ai(), text: .ai(), checks: [.init(.read, by: .model(nil))]),
                .generated,
                "Gemaakt door AI; nagelezen door AI.",
                "Made by AI; read by AI."
            ),
            (
                .init(text: .ai(), renders: .init(of: "Cleo")),
                .rendered,
                "Werk van Cleo, weergegeven door AI. Dit is onze weergave van het werk van Cleo. Cleo heeft niet aan deze tekst meegewerkt.",
                "The work of Cleo, rendered by AI. This is our rendering of the work of Cleo, who had no part in this text."
            ),
            (.init(text: .ai()), .unattributed, "Uitgeschreven door AI.", "Written out by AI."),
            (.init(idea: .by("Ada")), .unrecorded, "Niet vastgelegd wie dit schreef.", "Who wrote this is not recorded."),
        ]

        for (authorship, kind, dutch, english) in cases {
            try Expect.equal(authorship.kind, kind, "kind of: \(english)")
            try Expect.equal(authorship.sentence(.dutch), dutch, "dutch \(kind)")
            try Expect.equal(authorship.sentence(.english), english, "english \(kind)")
            let decoded = try JSONDecoder().decode(Authorship.self, from: JSONEncoder().encode(authorship))
            try Expect.equal(decoded, authorship, "codable \(kind)")
        }
        try Expect.equal(Set(cases.map(\.1)), Set(Kind.allCases), "every kind has a sentence here")

        let rendered = Authorship(text: .ai(), renders: .init(of: "Cleo"), note: "Nog niet compleet.")
        try Expect.equal(rendered.rows(.dutch).map(\.value), ["Werk van Cleo", "AI", "Niet vastgelegd"], "the idea is the other's work")
        try Expect.true(rendered.sentence(.dutch).hasSuffix(" Nog niet compleet."), "what is open comes last")

        try Expect.equal(cases[5].0.signature, "Ada", "signed by whose idea it is")
        try Expect.equal(Authorship.ai(opus, checks: []).signature, "Opus 5.5", "a model's own by the model")
        try Expect.equal(Authorship.ai(checks: []).person, nil, "and no person's")
        try Expect.equal(
            cases[5].0.rows(.dutch).map(\.value),
            ["Ada", "AI (Opus 5.5)", "Op feiten gecontroleerd door AI (Opus 5.5) en bewerkt door Ada op 22 juli 2026"],
            "the card names the model"
        )
    }

    static func authorshipUnknowns() throws {
        // a name alone does not say that no model was used
        let named = Authorship(text: .by("Ada"))
        try Expect.equal(named.usesAI, nil, "unknown is not none")
        try Expect.equal(named.sentence(.english), "Written by Ada.", "and is not said either way")
        try Expect.equal(named.rows(.english).map(\.value), ["Not recorded", "Ada", "Not recorded"], "unrecorded stages say so")
        try Expect.equal(named.rows(.english).map(\.isRecorded), [false, true, false], "and are marked")

        try Expect.equal(named.unknown(.english), "Whether AI helped is not recorded.", "but it is said to be unknown")
        try Expect.equal(Authorship.ai(checks: nil).unknown(.english), nil, "not where a model is on record")

        // nor do two stages without one, while the checks are unknown
        try Expect.equal(Authorship(idea: .by("Ada", help: []), text: .by("Ada", help: [])).usesAI, nil, "one unknown stage keeps it open")
        try Expect.equal(Authorship(idea: .by("Ada", help: []), text: .by("Ada", help: []), checks: [.init(.read, by: "Ben")]).usesAI, false, "all three without")
        try Expect.equal(Authorship(text: .by("Ada"), checks: [.init(.spelling, by: .model(nil))]).usesAI, true, "one known use is enough")

        try Expect.true(Authorship(text: .ai()).awaitsReader, "a model's text waits for a reader")
        try Expect.true(Authorship(text: .ai(), checks: [.init(.read, by: .model(nil))]).awaitsReader, "a model's reading does not count")
        try Expect.true(!Authorship(text: .ai(), checks: [.init(.read, by: "Ada")]).awaitsReader, "a person's does")
        try Expect.true(!named.awaitsReader, "a person's text waits for nobody")

        let sound = #"{"text":{"people":["Ada"],"share":{"help":{"_0":["phrasing"]}}}}"#
        try Expect.equal(
            try JSONDecoder().decode(Authorship.self, from: Data(sound.utf8)),
            Authorship(text: .by("Ada", help: [.phrasing])),
            "the shape the next two break"
        )
        // what the factories cannot make does not decode either
        for broken in [
            #"{"text":{"people":[],"share":{"none":{}}}}"#,
            #"{"text":{"people":["Ada"],"share":{"help":{"_0":[]}}}}"#,
        ] {
            let decoded = try? JSONDecoder().decode(Authorship.self, from: Data(broken.utf8))
            try Expect.true(decoded == nil, "rejects \(broken)")
        }
    }

    static func authorshipGlossary() throws {
        for language in [Provenance.Language.dutch, .english] {
            let glossary = Authorship.glossary(language)
            let terms = glossary.flatMap(\.terms)
            let ids = glossary.map(\.id) + terms.map(\.id)
            try Expect.equal(terms.count, 3 + 8 + 4 + 5, "every term, \(language)")
            try Expect.equal(Set(ids).count, ids.count, "anchors are unique, \(language)")
            for term in terms {
                try Expect.true(!term.title(language).isEmpty && term.explanation(language).hasSuffix("."), "explained: \(term.id)")
            }
            guard case .collection(let blocks) = glossary[1].structuredContent(language), case .definitions(let definitions) = blocks.last else {
                throw DSLTestFailure.lowering
            }
            try Expect.equal(definitions.count, 8, "a section as definitions, \(language)")
        }
    }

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
            violation(.init(authorship: .init(idea: .by(author), text: .ai(), checks: []), sources: [sessions], audience: .internal)),
            .clientSourcesNeedRedaction,
            "client sources need redaction"
        )
        try Expect.equal(
            violation(.init(authorship: .init(idea: .by(author), text: .ai(), checks: [.init(.read, by: .person(reviewer), on: "2026-11-12")]), sources: [sessions], redaction: .init(.pseudonymized), audience: .public)),
            .publicClientSourcesNeedAnonymization,
            "public client sources need anonymization"
        )
        try Expect.equal(
            violation(.init(authorship: .init(idea: .by(author), text: .ai(), checks: [.init(.read, by: .person(reviewer), on: "2026-11-12")]), sources: [sessions], redaction: .init(.aggregated, by: .automatic), audience: .public)),
            .publicAutomaticRedactionNeedsCheck,
            "public automatic redaction needs a check"
        )
        try Expect.equal(
            violation(.init(authorship: .init(idea: .by(author), text: .ai(), checks: []), audience: .public)),
            .publicGeneratedTextNeedsReview,
            "public generated text needs review"
        )
        try Expect.equal(
            violation(.init(authorship: .init(idea: .by(author), text: .ai(), checks: [.init(.edited, by: .model(nil)), .init(.spelling, by: .person(author))]), audience: .public)),
            .publicGeneratedTextNeedsReview,
            "a model's edit and a person's spelling check are not a person reading it"
        )
        try Expect.equal(
            violation(.init(authorship: .init(idea: .ai(), text: .ai(), checks: [.init(.read, by: .person(reviewer))]), audience: .internal)),
            .unattendedGenerationNeedsTrace,
            "unattended generation needs a trace"
        )
        try Expect.equal(
            violation(.init(authorship: .init(idea: .by(author), text: .by(author, help: [.phrasing])), trace: .init(sessions: ["540E0A9F-3C9C-4BE2-8A7A-61F8695EE1B8"], build: .init(commit: "abc", clean: false)), audience: .public)),
            .publicDirtyBuildNeedsAcknowledgement,
            "public dirty build needs acknowledgement"
        )
        try Expect.equal(
            violation(.init(authorship: .init(idea: .by(author), text: .by(author, help: [.phrasing])), trace: .init(sessions: []), audience: .internal)),
            .traceNeedsSessions,
            "trace needs sessions"
        )
        try Expect.equal(
            violation(.init(authorship: .init(idea: .by(author), text: .by(author, help: [.phrasing])), audience: .public)),
            nil,
            "a person's own text needs nothing more"
        )

        let internalDirty = try Provenance(
            .init(authorship: .init(idea: .by(author), text: .by(author, help: [.phrasing])), trace: .init(sessions: ["540E0A9F-3C9C"], build: .init(commit: "abc", clean: false)), audience: .internal)
        )
        try Expect.true(internalDirty.isFromDirtyBuild, "internal dirty build is allowed and flagged")

    }

    static func provenanceSentence() throws {
        let provenance = try Provenance(
            .init(
                authorship: .init(
                    idea: .by(author),
                    text: .ai(),
                    checks: [.init(.read, by: .person(reviewer), on: "2026-11-12")]
                ),
                sources: [.sessions(count: 14, years: 2025...2026), .literature],
                redaction: .init(.aggregated, by: .automaticChecked(by: reviewer)),
                trace: .init(sessions: ["540E0A9F-3C9C-4BE2-8A7A-61F8695EE1B8"], build: .init(commit: "0123456789abcdef", clean: true)),
                audience: .public
            )
        )

        try Expect.equal(
            provenance.sentence(.dutch),
            "Bedacht door Ada, uitgeschreven door AI, op basis van 14 sessietranscripten (2025–2026) en literatuur; geaggregeerd, nagelezen door Ben op 12 november 2026.",
            "dutch sentence"
        )
        try Expect.equal(
            provenance.sentence(.english),
            "Conceived by Ada, written out by AI, based on 14 session transcripts (2025–2026) and literature; aggregated, read by Ben on 12 November 2026.",
            "english sentence"
        )

        guard case .group(let role, _, .collection(let blocks)) = provenance.structuredContent(.english),
              role == .note,
              case .definitions(let details) = blocks.last
        else {
            throw DSLTestFailure.lowering
        }

        try Expect.equal(details.count, 5, "three stages, the redaction and the trace")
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

    /// The expected values are what design.lan's script computes for the
    /// same language (run in node): the page previews exactly what Swift
    /// ships.
    static func themeLanguage() throws {
        let helder = Theme.Language(
            name: "Helder",
            palette: .init(
                neutral: .init(hue: 235, chroma: 0.012),
                brand: .init(hex: 0x0F4C81),
                accent: .init(hex: 0x0081F8),
                focus: .init(hex: 0x0F4C81)
            ),
            typography: .init(
                families: .init(body: "Instrument Sans", heading: "Instrument Sans", mono: "DM Mono")
            ),
            shape: .init(radius: 10),
            layering: .init(
                page: .init(light: 0.972, dark: 0.185),
                step: .init(light: 0.024, dark: 0.038)
            ),
            transparency: .init(scrim: 0.48)
        )
        let tokens = helder.tokens()

        func hex(_ role: Theme.Tokens.Color, _ scheme: Theme.Scheme = .light) -> String? {
            tokens.color(role, scheme: scheme)?.hex
        }

        try Expect.equal(hex(.surface), "#eef7fd", "page from the neutral")
        try Expect.equal(hex(.text_muted), "#5e6f79", "muted solved to 4.5:1 on soft")
        try Expect.equal(hex(.accent), "#006bd0", "accent darkened for text")
        try Expect.equal(hex(.accent_mark), "#0081f8", "accent kept for marks")
        try Expect.equal(hex(.focus), "#0f4c81", "focus kept")
        try Expect.equal(hex(.success), "#007d37", "status solved")
        try Expect.equal(hex(.surface, .dark), "#0b1419", "dark page")
        try Expect.equal(hex(.accent, .dark), "#1e8aff", "dark accent lightened")
        try Expect.equal(hex(.brand, .dark), "#4e87c0", "dark brand lightened")
        try Expect.equal(hex(.accent_contrast, .dark), "#060f14", "dark text on accent")
        try Expect.equal(tokens.sizes[.m], .init(minimum: 1, maximum: 1.0625), "body size")
        try Expect.equal(tokens.sizes[.xl], .init(minimum: 1.3087, maximum: 1.53), "xl size")
        try Expect.equal(tokens.radii[.l], 1, "radius l = 1.6 × base")
        try Expect.equal(tokens.lineHeights[.xl], 1.325, "xl line height")
        try Expect.equal(tokens.shadows[.low], "0 1px 2px oklch(0.25 0.024 235 / 0.08)", "shadow tinted by the neutral")

        let failing = helder.checks().filter { !$0.passed }.map(\.name)
        try Expect.equal(failing, [], "every check passes")
        try Expect.equal(Theme.Language.standard.checks().filter { !$0.passed }.map(\.name), [], "standard passes")

        let small = tokens.sizes[.xs]!
        try Expect.true(small.maximum >= small.minimum, "small steps never shrink as the screen widens")

        let decoded = try JSONDecoder().decode(Theme.Language.self, from: JSONEncoder().encode(helder))
        try Expect.equal(decoded, helder, "codable round trip")

        // the additions leave a language that does not use them as it was
        try Expect.equal(hex(.action), hex(.accent), "action defaults to the accent")
        try Expect.equal(tokens.spaces[.m], .init(1), "fixed spacing by default")
        try Expect.equal(tokens.effects[.focus_halo], "none", "one-colour ring by default")
        try Expect.equal(tokens.tracking[.display], 0, "no tracking by default")
        try Expect.equal(tokens.radii[.pill], 999, "pill controls by default")
        try Expect.equal(
            Theme.Language(typography: .init(families: .init(body: "EB Garamond, Adobe Garamond Pro, Georgia, serif"))).tokens().fonts[.body],
            "\"EB Garamond\", \"Adobe Garamond Pro\", Georgia, serif",
            "a stack of its own, multi-word names quoted"
        )
        try Expect.equal(Theme.Language(shape: .init(radius: 0, controls: .box)).tokens().radii[.pill], 0, "square controls follow the base radius")
    }

    /// Navy ink on a warm page, a dark button turning brand, a display
    /// range, heading and label tracking, fluid spacing, a two-tone yellow
    /// focus ring: what the artifacts.lan concepts are made of.
    static func themeLanguageExpression() throws {
        let language = Theme.Language(
            name: "Pakketten",
            palette: .init(
                neutral: .init(hue: 91, chroma: 0.004),
                brand: .init(hex: 0x0F4C81),
                accent: .init(hex: 0x0081F8),
                focus: .init(hex: 0xFFD24A),
                ink: .init(hex: 0x0B1B2E),
                text: .ink,
                action: .ink
            ),
            typography: .init(
                families: .init(body: "Inter", heading: "Inter", mono: "DM Mono"),
                ratio: .init(min: 1.15, max: 1.25),
                weights: .init(body: 400, strong: 600, heading: 500, label: 600),
                tracking: .init(heading: -0.015, display: -0.03, label: 0.12),
                display: .init(min: 32, max: 54)
            ),
            spacing: .init(fluid: .init(min: 0.75, max: 1.25)),
            shape: .init(radius: 16),
            layering: .init(page: .init(light: 0.97, dark: 0.185), step: .init(light: 0.028, dark: 0.038), shadow: 0.6, shadowTint: .text),
            states: .init(focus: .init(width: 3, offset: 3, style: .twoTone), selection: .init(width: 5, opacity: 0.14))
        )
        let tokens = language.tokens()

        func hex(_ role: Theme.Tokens.Color, _ scheme: Theme.Scheme = .light) -> String? {
            tokens.color(role, scheme: scheme)?.hex
        }

        try Expect.equal(hex(.text), "#0b1b2e", "ink kept: it reads")
        try Expect.equal(hex(.action), "#0b1b2e", "the button is ink")
        try Expect.equal(hex(.action_contrast), "#ffffff", "white on ink")
        try Expect.equal(hex(.action_hover), "#0f4c81", "brand on hover")
        try Expect.equal(hex(.focus), "#ffd24a", "two-tone keeps the yellow")
        try Expect.equal(tokens.effects[.focus_halo], "0 0 0 3px #0b1b2e", "the ink band carries the contrast")
        try Expect.equal(tokens.sizes[.display], .init(minimum: 2, maximum: 3.375), "display 32–54px")
        try Expect.equal(tokens.tracking[.l], -0.015, "first heading step")
        try Expect.equal(tokens.tracking[.display], -0.03, "display step")
        try Expect.equal(tokens.tracking[.m], 0, "body untouched")
        try Expect.equal(tokens.label, .init(size: .xs, uppercase: true, weight: 600, tracking: 0.12), "label")
        try Expect.equal(tokens.weights[.heading], 500, "heading weight")
        try Expect.equal(tokens.spaces[.xl], .init(minimum: 1.5, maximum: 2.5), "xl 24–40px")
        try Expect.true(tokens.shadows[.low]?.contains("253.881") == true, "shadows in the ink's hue: \(tokens.shadows[.low] ?? "")")
        try Expect.true(tokens.effects[.selection]?.hasPrefix("0 0 0 5px rgb(15 76 129 / 0.14)") == true, "selection ring")
        try Expect.true(tokens.effects[.photo]?.contains("rgb(11 27 46 / 0.6)") == true, "photo overlay in ink")

        let brandSoft = tokens.color(.brand_soft)?.oklch.hue ?? 0
        try Expect.true(brandSoft > 240 && brandSoft < 260, "brand soft in the brand's hue: \(brandSoft)")

        let failing = language.checks().filter { !$0.passed }.map(\.name)
        try Expect.equal(failing, [], "every check passes")

        let decoded = try JSONDecoder().decode(Theme.Language.self, from: JSONEncoder().encode(language))
        try Expect.equal(decoded, language, "codable round trip")
    }

    /// Bands of light with grain, gradient figures and typewritten labels:
    /// off by default, the page's own when on, and still readable.
    static func themeGlow() throws {
        let plain = Theme.Language().tokens()
        try Expect.equal(plain.effects[.glow], "none", "no light by default")
        try Expect.equal(plain.effects[.grain], "none", "no grain by default")
        try Expect.equal(plain.effects[.figure], "linear-gradient(\(plain.colors[.brand]!.hex), \(plain.colors[.brand]!.hex))", "flat figures by default")
        try Expect.equal(plain.label.font, .body, "labels in the body family by default")

        let language = Theme.Language(
            palette: .init(
                neutral: .init(hue: 95, chroma: 0.005),
                brand: .init(hex: 0x34493C),
                glow: .init(strength: 0.9, grain: 0.5, deep: .init(hex: 0x101913), shade: .init(hex: 0x34493C), light: .init(hex: 0xDDD08A), ember: .init(hex: 0xBB925B))
            ),
            typography: .init(label: .init(family: .mono))
        )
        let tokens = language.tokens()
        let glow = tokens.effects[.glow] ?? ""
        try Expect.true(glow.hasPrefix("url(\"data:image/svg+xml,%3Csvg") && glow.contains("stroke='%23ddd08a'"), "the light as an escaped SVG")
        try Expect.false(glow.contains("<") || glow.contains("#"), "nothing a URL may not hold")
        try Expect.true(tokens.effects[.glow_panel]?.contains("fill='%23101913'") == true, "the panel on its deep ground")
        try Expect.equal(tokens.effects[.glow_ink], tokens.colors[.surface]!.hex, "the page's cream on the panel")
        try Expect.isNil(tokens.darkEffects[.glow], "one light in both schemes")
        try Expect.isNil(tokens.tones[.inverse]?.effects[.glow_panel], "the light is the page's, never a tone's")
        try Expect.true(tokens.tones[.inverse]?.effects[.figure] != tokens.effects[.figure], "figures are solved per tone")
        try Expect.equal(tokens.label.font, .mono, "typewritten labels")
        try Expect.equal(language.checks().filter { !$0.passed }.map(\.name), [], "every check passes")
        var pale = language
        pale.palette.glow.deep = .init(hex: 0xF0E0C0)
        try Expect.true(pale.checks().contains { !$0.passed && $0.name == "text on glow panel" }, "a pale panel is caught")

        let encoder = JSONEncoder()
        try Expect.equal(try JSONDecoder().decode(Theme.Language.self, from: encoder.encode(language)), language, "codable round trip")
        // a language stored before the two fields existed
        let old = String(decoding: try encoder.encode(Theme.Language.Label()), as: UTF8.self)
            .replacingOccurrences(of: ",\"family\":\"body\"", with: "")
            .replacingOccurrences(of: "\"family\":\"body\",", with: "")
        try Expect.false(old.contains("family"), "the key is gone")
        try Expect.equal(try JSONDecoder().decode(Theme.Language.Label.self, from: Data(old.utf8)), .init(), "an older label decodes")
    }

    /// Tones: the inverse band swaps ground and ink, every tone is a
    /// complete role set in both schemes, and every pair reads inside it.
    static func themeTones() throws {
        let language = Theme.Language(
            name: "Ink",
            palette: .init(
                neutral: .init(hue: 91, chroma: 0.004),
                brand: .init(hex: 0x0F4C81),
                accent: .init(hex: 0x0081F8),
                focus: .init(hex: 0xFFD24A),
                ink: .init(hex: 0x0B1B2E),
                text: .ink,
                action: .ink
            ),
            states: .init(focus: .init(width: 3, offset: 3, style: .twoTone))
        )
        let tokens = language.tokens()
        let inverse = try Expect.notNil(tokens.tones[.inverse], "inverse tone")

        try Expect.equal(Set(tokens.tones.keys), Set(Theme.Tokens.Tone.allCases), "every tone")
        for (tone, roles) in tokens.tones {
            try Expect.equal(Set(roles.colors.keys), Set(Theme.Tokens.Color.allCases), "\(tone) light complete")
            try Expect.equal(Set(roles.darkColors.keys), Set(Theme.Tokens.Color.allCases), "\(tone) dark complete")
            try Expect.isNil(roles.effects[.photo], "\(tone): the photo overlay stays the page's")
            try Expect.isNil(roles.effects[.photo_ink], "\(tone): so does the text on it")
        }
        try Expect.equal(tokens.tones[.base]?.colors, tokens.colors, "base is the page")
        try Expect.equal(inverse.colors[.surface], tokens.colors[.text], "inverse ground: the ink")
        try Expect.equal(inverse.colors[.text], tokens.colors[.surface], "inverse ink: the page")
        try Expect.equal(inverse.darkColors[.surface], tokens.darkColors[.text], "dark inverse ground: the light text")
        try Expect.equal(inverse.colors[.action], inverse.colors[.text], "the ink button turns light on the band")
        try Expect.equal(inverse.effects[.focus_halo], "0 0 0 3px \(tokens.colors[.surface]!.hex)", "the focus band in the band's ink")
        try Expect.equal(tokens.tones[.brand]?.colors[.surface], language.palette.brand, "brand ground")
        try Expect.equal(tokens.effects[.photo_ink], "#ffffff", "white on the ink overlay")
        try Expect.isNil(tokens.darkEffects[.photo_ink], "the photo's text is the same in dark")
        try Expect.equal(tokens.effects[.shadow], "oklch(0.2 0.008 91 / 0.16)", "light shadow: the neutral tint")
        try Expect.equal(tokens.darkEffects[.shadow], "oklch(0 0 0 / 0.55)", "dark shadow: black, never the light text")
        try Expect.equal(inverse.effects[.shadow], tokens.darkEffects[.shadow], "a dark band casts black shadows")
        try Expect.notNil(Theme.Tokens.standard.tones[.inverse]?.effects[.shadow], "standard tones carry the shadow colour")

        let failing = language.checks().filter { !$0.passed }.map { "\($0.name) \($0.scheme?.rawValue ?? "")" }
        try Expect.equal(failing, [], "every check passes in every tone")
        try Expect.true(language.checks().contains { $0.name == "inverse tone: text on surface" }, "tone checks are listed")

        let standard = Theme.Tokens.standard
        try Expect.equal(standard.tones[.inverse]?.colors[.surface], standard.darkColors[.surface], "standard inverse: the dark scheme")
        try Expect.equal(standard.merging(.init()).tones, standard.tones, "merging keeps tones")

        // the page's frame: today's concept values by default, carried into the tokens
        let layout = Theme.Language().tokens().layout
        try Expect.equal(layout, .init(width: 1240, gutterMin: 12, gutterViewport: 2.4, gutterMax: 32), "layout defaults")
        try Expect.equal(layout.gutter(at: 1000), 24, "gutter 2.4vw at 1000px")
        try Expect.equal(layout.gutter(at: 300), 12, "gutter floor")
        try Expect.equal(layout.content(at: 1240), 1240 - 2 * 29.76, "content at 1240px: the window minus both gutters")
        try Expect.equal(layout.content(at: 2000), 1240, "content capped at the width")
    }

    static func themeRoles() throws {
        let language = Theme.Language(
            typography: .init(roles: .init(chapter: .init(min: 32, max: 48, weight: 700))),
            sections: .init(gap: .init(min: 96, max: 160), divider: .tone, quiet: .soft, loud: .inverse)
        )
        let tokens = language.tokens()
        let chapter = try Expect.notNil(tokens.roles[.chapter], "chapter role")
        try Expect.equal(chapter.size, .init(minimum: 2, maximum: 3), "chapter 32–48px in rem")
        try Expect.equal(chapter.weight, 700, "chapter weight")
        try Expect.equal(chapter.font, .heading, "chapter in the heading family")
        try Expect.equal(tokens.roles[.caption]?.font, .body, "caption in the body family")
        try Expect.equal(tokens.roles[.caption]?.lineHeight, language.typography.lineHeight.body, "caption at body line height")
        try Expect.true((tokens.roles[.statement]?.lineHeight ?? 9) <= chapter.lineHeight && chapter.lineHeight < (tokens.roles[.lead]?.lineHeight ?? 0), "louder roles set tighter")
        try Expect.true(abs(Theme.Language.logarithm(2.718281828459045) - 1) < 1e-12, "series logarithm")
        try Expect.true(abs(language.step(px: 17 * 1.2 * 1.2) - 2) < 1e-9, "a size on the scale stands at its step")

        // a 0 gap takes the spacing scale; a set one is the language's own
        try Expect.equal(Theme.Language().tokens().sections.gap, Theme.Language().tokens().spaces[.section], "default gap is the section space")
        try Expect.equal(tokens.sections.gap, .init(minimum: 6, maximum: 10), "gap 96–160px in rem")
        try Expect.equal(tokens.sections.tone(.loud), .inverse, "a loud band takes the loud tone")
        try Expect.equal(tokens.sections.tone(.plain), .base, "a plain band stays base")

        let failing = Theme.Language().checks().filter { !$0.passed }.map(\.name)
        try Expect.true(failing.isEmpty, "default roles pass: \(failing)")
        let upside = Theme.Language(typography: .init(roles: .init(title: .init(min: 50, max: 60, weight: 600))))
        try Expect.true(upside.checks().contains { !$0.passed && $0.name.hasPrefix("chapter at least title") }, "a title louder than a chapter fails")

        let decoded = try JSONDecoder().decode(Theme.Tokens.self, from: JSONEncoder().encode(tokens))
        try Expect.equal(decoded.roles, tokens.roles, "role tokens round-trip")
        try Expect.equal(Theme.Tokens.standard.merging(tokens).sections, tokens.sections, "merging takes the overlay's sections")
    }
}
