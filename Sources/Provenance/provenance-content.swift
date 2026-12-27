import DSL

public extension Provenance {
    enum Language:
        String,
        Sendable,
        Codable,
        Hashable
    {
        case english
        case dutch
    }

    /// Who made it, what it draws on, the redaction and who checked it.
    /// "Bedacht door Ada, uitgeschreven door AI, op basis van 14
    /// sessietranscripten (2025–2026) en literatuur; geaggregeerd, nagelezen
    /// door Ben op 12 november 2026."
    func sentence(
        _ language: Language
    ) -> String {
        let words = Words(language: language)
        var head = authorship.headline(language)

        if !sources.isEmpty {
            head += ", " + words.basedOn + " " + words.list(sources.map(words.source))
        }

        var tail: [String] = []

        if redaction.level != .none {
            tail.append(words.redaction(redaction.level))
        }

        if let checked = authorship.checked(language) {
            tail.append(checked)
        }

        let made = head + (tail.isEmpty ? "" : "; " + tail.joined(separator: ", ")) + "."
        return [made, authorship.rendering(language)].compactMap { $0 }.joined(separator: " ")
    }

    /// The details behind the headline: the stages, redaction method, trace.
    func details(
        _ language: Language
    ) -> [StructuredContent.Definition] {
        let words = Words(language: language)
        var details = authorship.rows(language).map { row in
            StructuredContent.Definition(
                term: [.text(row.label)],
                description: .paragraph([.text(row.value)])
            )
        }

        if let method = redaction.method {
            details.append(
                .init(
                    term: [.text(words.redactionTerm)],
                    description: .paragraph([.text(words.redactionMethod(method))])
                )
            )
        }

        if let trace {
            var text = trace.shortSessions.joined(separator: ", ")

            if let build = trace.build {
                text += " · " + words.build + " " + String(build.commit.prefix(10))
                    + (build.clean ? "" : " (" + words.dirty + ")")
            }

            details.append(
                .init(
                    term: [.text(words.traceTerm)],
                    description: .paragraph([.code(text)])
                )
            )
        }

        return details
    }

    /// A note with the sentence and its details: the lowering for Markdown,
    /// the terminal and reports. The HTML card is its own component.
    func structuredContent(
        _ language: Language
    ) -> StructuredContent {
        .group(
            role: .note,
            title: [.text(Words(language: language).title)],
            content: .collection([
                .paragraph([.text(sentence(language))]),
                .definitions(details(language)),
            ])
        )
    }
}

private extension Provenance {
    struct Words {
        let language: Language

        var dutch: Bool { language == .dutch }

        var title: String { dutch ? "Totstandkoming" : "How this was made" }
        var basedOn: String { dutch ? "op basis van" : "based on" }
        var redactionTerm: String { dutch ? "Redactie" : "Redaction" }
        var traceTerm: String { dutch ? "Herkomst" : "Trace" }
        var build: String { dutch ? "build" : "build" }
        var dirty: String { dutch ? "niet-gecommitte wijzigingen" : "uncommitted changes" }

        func source(_ source: Source) -> String {
            let noun: String
            switch source.kind {
            case .sessions: noun = dutch ? "sessietranscripten" : "session transcripts"
            case .calls: noun = dutch ? "gesprekken" : "calls"
            case .notes: noun = dutch ? "interne notities" : "internal notes"
            case .experience: noun = dutch ? "trainerservaring" : "trainer experience"
            case .literature: noun = dutch ? "literatuur" : "literature"
            }

            var text = source.count.map { "\($0) " + noun } ?? noun

            if let years = source.years {
                text += years.lowerBound == years.upperBound
                    ? " (\(years.lowerBound))"
                    : " (\(years.lowerBound)–\(years.upperBound))"
            }

            return text
        }

        func redaction(_ level: Redaction.Level) -> String {
            switch level {
            case .none: ""
            case .pseudonymized: dutch ? "gepseudonimiseerd" : "pseudonymized"
            case .anonymized: dutch ? "geanonimiseerd" : "anonymized"
            case .aggregated: dutch ? "geaggregeerd" : "aggregated"
            }
        }

        func redactionMethod(_ method: Redaction.Method) -> String {
            switch method {
            case .manual(let person): (dutch ? "Met de hand, door " : "By hand, by ") + person.rawValue
            case .automatic: dutch ? "Automatisch" : "Automatically"
            case .automaticChecked(let person): (dutch ? "Automatisch, gecontroleerd door " : "Automatically, checked by ") + person.rawValue
            }
        }

        func list(_ items: [String]) -> String {
            guard items.count > 1 else { return items.first ?? "" }
            return items.dropLast().joined(separator: ", ") + (dutch ? " en " : " and ") + items[items.count - 1]
        }
    }
}
