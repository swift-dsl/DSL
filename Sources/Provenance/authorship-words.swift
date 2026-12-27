import DSL

// What an authorship says, written once: the line under a title, the rows
// behind it, and the glossary a site's explainer page is made from. The
// sentences follow from the stages, so no combination needs its own.

/// Something the glossary explains. `id` is its anchor there.
public protocol AuthorshipTerm: Sendable {
    var id: String { get }

    func title(
        _ language: Provenance.Language
    ) -> String

    func explanation(
        _ language: Provenance.Language
    ) -> String
}

public extension Authorship {
    enum Part:
        String,
        Sendable,
        Hashable,
        CaseIterable
    {
        case idea
        case text
        case checks
    }

    /// One stage as a reader sees it.
    struct Row:
        Sendable,
        Hashable
    {
        public let part: Part
        public let label: String
        public let value: String
        /// False when the value says that nothing is recorded.
        public let isRecorded: Bool
    }

    /// Who made it, on one line without a full stop: "Bedacht door Ada,
    /// uitgeschreven door AI".
    func headline(
        _ language: Provenance.Language
    ) -> String {
        let words = AuthorshipWords(language)
        let dutch = words.dutch
        let writers = text.map { words.names($0) } ?? ""
        let thinkers = idea.map { words.names($0) } ?? ""

        switch kind {
        case .written:
            let ownIdea = idea == nil || idea?.people == text?.people
            let line = ownIdea
                ? (dutch ? "Geschreven door " : "Written by ") + writers
                : (dutch ? "Bedacht door \(thinkers), geschreven door " : "Conceived by \(thinkers), written by ") + writers
            return line + words.help(idea: idea, text: text, none: usesAI == false)
        case .proposed:
            return dutch ? "Geschreven door \(writers), naar een voorstel van AI" : "Written by \(writers), from an AI proposal"
        case .cowritten:
            return dutch ? "Geschreven door \(writers)" : "Written by \(writers)"
        case .composed:
            return dutch ? "Bedacht door \(thinkers), uitgeschreven door AI" : "Conceived by \(thinkers), written out by AI"
        case .generated:
            return dutch ? "Gemaakt door AI" : "Made by AI"
        case .rendered:
            let name = renders?.of.rawValue ?? ""
            return dutch ? "Werk van \(name), weergegeven door AI" : "The work of \(name), rendered by AI"
        case .unattributed:
            return dutch ? "Uitgeschreven door AI" : "Written out by AI"
        case .unrecorded:
            return dutch ? "Niet vastgelegd wie dit schreef" : "Who wrote this is not recorded"
        }
    }

    /// Who went over it: "nagelezen door Ada op 22 juli 2026". Nil when
    /// that isn't recorded. A check always says who did it.
    func checked(
        _ language: Provenance.Language
    ) -> String? {
        let words = AuthorshipWords(language)
        guard let checks else { return nil }
        guard !checks.isEmpty else { return words.dutch ? "niet nagekeken" : "not checked" }
        return words.list(checks.map(words.check))
    }

    /// Whose work it renders, as a sentence of its own.
    func rendering(
        _ language: Provenance.Language
    ) -> String? {
        guard let renders else { return nil }
        let name = renders.of.rawValue

        switch language {
        case .dutch:
            return renders.tookPart
                ? "Dit is een weergave van het werk van \(name), met medewerking van \(name)."
                : "Dit is onze weergave van het werk van \(name). \(name) heeft niet aan deze tekst meegewerkt."
        case .english:
            return renders.tookPart
                ? "This renders the work of \(name), who took part in it."
                : "This is our rendering of the work of \(name), who had no part in this text."
        }
    }

    /// The headline and who went over it, without a full stop.
    func line(
        _ language: Provenance.Language
    ) -> String {
        headline(language) + (checked(language).map { "; " + $0 } ?? "")
    }

    /// All of it in a sentence or two.
    func sentence(
        _ language: Provenance.Language
    ) -> String {
        [line(language) + ".", rendering(language), note].compactMap { $0 }.joined(separator: " ")
    }

    /// Said where it is known who made a text but not whether a model
    /// helped: silence would read as "no AI".
    func unknown(
        _ language: Provenance.Language
    ) -> String? {
        guard usesAI == nil else { return nil }
        return language == .dutch ? "Of AI hierbij hielp, is niet vastgelegd." : "Whether AI helped is not recorded."
    }

    /// The three stages, always all three and in order: for the card
    /// behind the line.
    func rows(
        _ language: Provenance.Language
    ) -> [Row] {
        let words = AuthorshipWords(language)

        func row(
            _ part: Part,
            _ value: String?
        ) -> Row {
            .init(
                part: part,
                label: part.title(language),
                value: value ?? (words.dutch ? "Niet vastgelegd" : "Not recorded"),
                isRecorded: value != nil
            )
        }

        return [
            row(.idea, idea.map(words.stage) ?? renders.map { (words.dutch ? "Werk van " : "The work of ") + $0.of.rawValue }),
            row(.text, text.map(words.stage)),
            row(.checks, checked(language).map(words.capitalized)),
        ]
    }

    /// Everything a site's explainer page has to say about its labels, from
    /// the types: the stages, the kinds, what a model may help with, and
    /// what a check means.
    static func glossary(
        _ language: Provenance.Language
    ) -> [GlossarySection] {
        let dutch = language == .dutch

        return [
            .init(
                id: "stages",
                title: dutch ? "Drie stappen" : "Three stages",
                lead: dutch
                    ? "Van elke tekst houden we bij van wie het idee is, wie de tekst schreef en wie die daarna nakeek. Wat we niet weten, staat er als niet vastgelegd; dat betekent niet dat er geen AI is gebruikt."
                    : "For every text we keep whose idea it is, who wrote it and who went over it. What we don't know is shown as not recorded; that does not mean no AI was used.",
                terms: Part.allCases
            ),
            .init(
                id: "kinds",
                title: dutch ? "Wie maakte het" : "Who made it",
                lead: dutch
                    ? "Het idee en de tekst samen bepalen wat er boven een pagina staat."
                    : "The idea and the text together decide what stands above a page.",
                terms: Kind.allCases
            ),
            .init(
                id: "help",
                title: dutch ? "Waar AI bij kan helpen" : "What AI may help with",
                lead: dutch
                    ? "Als een mens iets bedacht of schreef en AI daarbij hielp, noemen we waarmee."
                    : "Where a person thought of or wrote something and AI helped, we name with what.",
                terms: IdeaHelp.allCases as [any AuthorshipTerm] + TextHelp.allCases as [any AuthorshipTerm]
            ),
            .init(
                id: "checking",
                title: dutch ? "Wat nagekeken betekent" : "What checked means",
                lead: dutch
                    ? "Er staat altijd bij wie iets nakeek. Nagelezen door AI is iets anders dan nagelezen door een mens."
                    : "It always says who did the checking. Read by AI is not the same as read by a person.",
                terms: Check.Kind.allCases
            ),
        ]
    }

    struct GlossarySection: Sendable {
        public let id: String
        public let title: String
        public let lead: String
        public let terms: [any AuthorshipTerm]

        public func structuredContent(
            _ language: Provenance.Language
        ) -> StructuredContent {
            .collection([
                .paragraph([.text(lead)]),
                .definitions(terms.map { term in
                    .init(
                        term: [.text(term.title(language))],
                        description: .paragraph([.text(term.explanation(language))])
                    )
                }),
            ])
        }
    }
}

public extension AuthorshipTerm where Self: RawRepresentable, RawValue == String {
    var id: String { rawValue }
}

extension Authorship.Part: AuthorshipTerm {
    public func title(
        _ language: Provenance.Language
    ) -> String {
        switch self {
        case .idea: language == .dutch ? "Idee" : "Idea"
        case .text: language == .dutch ? "Tekst" : "Text"
        case .checks: language == .dutch ? "Nagekeken" : "Checked"
        }
    }

    public func explanation(
        _ language: Provenance.Language
    ) -> String {
        switch (self, language) {
        case (.idea, .dutch): "Van wie de gedachte, het kader en de keuzes zijn."
        case (.idea, .english): "Whose thinking, framework and choices it is."
        case (.text, .dutch): "Wie de woorden schreef."
        case (.text, .english): "Who wrote the words."
        case (.checks, .dutch): "Wie de tekst daarna nakeek, en waarop."
        case (.checks, .english): "Who went over the text afterwards, and for what."
        }
    }
}

extension Authorship.Kind: AuthorshipTerm {
    public func title(
        _ language: Provenance.Language
    ) -> String {
        switch (self, language) {
        case (.written, .dutch): "Geschreven door een mens"
        case (.written, .english): "Written by a person"
        case (.proposed, .dutch): "Geschreven door een mens, naar een voorstel van AI"
        case (.proposed, .english): "Written by a person, from an AI proposal"
        case (.cowritten, .dutch): "Samen met AI geschreven"
        case (.cowritten, .english): "Written together with AI"
        case (.composed, .dutch): "Bedacht door een mens, uitgeschreven door AI"
        case (.composed, .english): "Conceived by a person, written out by AI"
        case (.generated, .dutch): "Gemaakt door AI"
        case (.generated, .english): "Made by AI"
        case (.rendered, .dutch): "Werk van een ander, weergegeven door AI"
        case (.rendered, .english): "Someone else's work, rendered by AI"
        case (.unattributed, .dutch): "Uitgeschreven door AI"
        case (.unattributed, .english): "Written out by AI"
        case (.unrecorded, .dutch): "Niet vastgelegd"
        case (.unrecorded, .english): "Not recorded"
        }
    }

    public func explanation(
        _ language: Provenance.Language
    ) -> String {
        switch (self, language) {
        case (.written, .dutch): "De genoemde persoon schreef de tekst. Hielp AI ergens bij, dan staat erbij waarmee. Is er geen AI gebruikt, dan staat dat er ook."
        case (.written, .english): "The person named wrote the text. If AI helped, it says with what. If no AI was used, it says that too."
        case (.proposed, .dutch): "Het idee kwam van een AI-model. De genoemde persoon werkte het uit en schreef de tekst."
        case (.proposed, .english): "The idea came from an AI model. The person named worked it out and wrote the text."
        case (.cowritten, .dutch): "Een mens en een AI-model schreven allebei delen van de tekst."
        case (.cowritten, .english): "A person and an AI model each wrote parts of the text."
        case (.composed, .dutch): "Het idee en de keuzes zijn van de genoemde persoon. Een AI-model schreef de tekst. De formulering kan daardoor fouten of onnauwkeurigheden bevatten."
        case (.composed, .english): "The idea and the choices are the named person's. An AI model wrote the text, so the wording may contain mistakes or be imprecise."
        case (.generated, .dutch): "Een AI-model bedacht en schreef dit. Bij Nagekeken staat of een mens het daarna las."
        case (.generated, .english): "An AI model thought of this and wrote it. Under Checked it says whether a person read it afterwards."
        case (.rendered, .dutch): "Een AI-model beschreef het werk van iemand anders. Bij de pagina staat of die persoon eraan meewerkte. De weergave kan onvolledig of onnauwkeurig zijn."
        case (.rendered, .english): "An AI model described someone else's work. The page says whether that person took part. The rendering may be incomplete or imprecise."
        case (.unattributed, .dutch): "Een AI-model schreef de tekst. Van wie het idee is, is niet vastgelegd."
        case (.unattributed, .english): "An AI model wrote the text. Whose idea it is, is not recorded."
        case (.unrecorded, .dutch): "We hebben niet bijgehouden wie dit schreef of hoe het is gemaakt."
        case (.unrecorded, .english): "We did not keep who wrote this or how it was made."
        }
    }
}

extension Authorship.IdeaHelp {
    public func noun(
        _ language: Provenance.Language
    ) -> String {
        switch self {
        case .sources: language == .dutch ? "bronnen" : "sources"
        case .structure: language == .dutch ? "opbouw" : "structure"
        }
    }

    public func title(
        _ language: Provenance.Language
    ) -> String {
        AuthorshipWords(language).capitalized(noun(language))
    }

    public func explanation(
        _ language: Provenance.Language
    ) -> String {
        switch (self, language) {
        case (.sources, .dutch): "AI hielp bij het zoeken en verzamelen van bronnen."
        case (.sources, .english): "AI helped find and gather sources."
        case (.structure, .dutch): "AI hielp bij het ordenen van het betoog."
        case (.structure, .english): "AI helped order the argument."
        }
    }
}

extension Authorship.TextHelp {
    public func noun(
        _ language: Provenance.Language
    ) -> String {
        switch self {
        case .phrasing: language == .dutch ? "formulering" : "phrasing"
        case .passages: language == .dutch ? "losse passages" : "some passages"
        }
    }

    public func title(
        _ language: Provenance.Language
    ) -> String {
        AuthorshipWords(language).capitalized(noun(language))
    }

    public func explanation(
        _ language: Provenance.Language
    ) -> String {
        switch (self, language) {
        case (.phrasing, .dutch): "Een mens schreef de zinnen; AI deed voorstellen om ze anders te zeggen."
        case (.phrasing, .english): "A person wrote the sentences; AI suggested other ways to put them."
        case (.passages, .dutch): "Een mens schreef de tekst; enkele passages zijn door AI geschreven."
        case (.passages, .english): "A person wrote the text; a few passages were written by AI."
        }
    }
}

extension Authorship.Check.Kind: AuthorshipTerm {
    public func title(
        _ language: Provenance.Language
    ) -> String {
        AuthorshipWords(language).capitalized(verb(language))
    }

    func verb(
        _ language: Provenance.Language
    ) -> String {
        switch (self, language) {
        case (.spelling, .dutch): "op spelling gecontroleerd"
        case (.spelling, .english): "spell-checked"
        case (.translation, .dutch): "vertaald"
        case (.translation, .english): "translated"
        case (.facts, .dutch): "op feiten gecontroleerd"
        case (.facts, .english): "fact-checked"
        case (.read, .dutch): "nagelezen"
        case (.read, .english): "read"
        case (.edited, .dutch): "bewerkt"
        case (.edited, .english): "edited"
        }
    }

    public func explanation(
        _ language: Provenance.Language
    ) -> String {
        switch (self, language) {
        case (.spelling, .dutch): "Alleen op taalfouten bekeken; de inhoud is niet beoordeeld."
        case (.spelling, .english): "Looked at for language mistakes only; the content was not judged."
        case (.translation, .dutch): "Uit een andere taal overgezet."
        case (.translation, .english): "Brought over from another language."
        case (.facts, .dutch): "De feiten en bronverwijzingen zijn nagezocht."
        case (.facts, .english): "The facts and references were looked up."
        case (.read, .dutch): "Helemaal gelezen en zo gelaten."
        case (.read, .english): "Read in full and let stand."
        case (.edited, .dutch): "Helemaal gelezen en aangepast waar dat nodig was."
        case (.edited, .english): "Read in full and changed where needed."
        }
    }
}

struct AuthorshipWords {
    let language: Provenance.Language

    init(
        _ language: Provenance.Language
    ) {
        self.language = language
    }

    var dutch: Bool { language == .dutch }

    /// "Ada, Ben en AI".
    func names<Help>(
        _ stage: Authorship.Stage<Help>
    ) -> String {
        list(stage.people.map(\.rawValue) + (stage.isByModel ? ["AI"] : []))
    }

    /// A stage in the card: who, the model where it is known, and the help.
    func stage<Help>(
        _ stage: Authorship.Stage<Help>
    ) -> String {
        switch stage.share {
        case .unrecorded:
            return names(stage)
        case .none:
            return names(stage) + (dutch ? ", zonder AI" : ", without AI")
        case .help(let help, let model):
            return names(stage) + (dutch ? ", met hulp van \(ai(model)) bij " : ", with help from \(ai(model)) on ") + list(nouns(help))
        case .maker(let model):
            return list(stage.people.map(\.rawValue) + [ai(model)])
        }
    }

    /// What follows a person's name on the line.
    func help(
        idea: Authorship.Stage<Authorship.IdeaHelp>?,
        text: Authorship.Stage<Authorship.TextHelp>?,
        none: Bool
    ) -> String {
        if none { return dutch ? ", zonder AI" : ", without AI" }
        let with = nouns(idea?.help ?? []) + nouns(text?.help ?? [])
        guard !with.isEmpty else { return "" }
        return (dutch ? ", met hulp van AI bij " : ", with AI help on ") + list(with)
    }

    func check(
        _ check: Authorship.Check
    ) -> String {
        let who: String

        switch check.by {
        case .person(let person): who = person.rawValue
        case .model(let model): who = ai(model)
        }

        return check.kind.verb(language)
            + (dutch ? " door " : " by ") + who
            + (check.on.map { (dutch ? " op " : " on ") + day($0) } ?? "")
    }

    private func ai(
        _ model: AIModel?
    ) -> String {
        model.map { "AI (\($0.label))" } ?? "AI"
    }

    /// In the order they are declared, so the line never shuffles.
    private func nouns<Help: AuthorshipHelp>(
        _ help: Set<Help>
    ) -> [String] {
        Help.allCases.filter(help.contains).map { $0.noun(language) }
    }

    /// `2026-11-12` → `12 november 2026`; anything else unchanged.
    func day(
        _ date: String
    ) -> String {
        let months = dutch
            ? ["januari", "februari", "maart", "april", "mei", "juni", "juli", "augustus", "september", "oktober", "november", "december"]
            : ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
        let parts = date.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, months.indices.contains(parts[1] - 1) else { return date }
        return "\(parts[2]) \(months[parts[1] - 1]) \(parts[0])"
    }

    func list(
        _ items: [String]
    ) -> String {
        guard items.count > 1 else { return items.first ?? "" }
        return items.dropLast().joined(separator: ", ") + (dutch ? " en " : " and ") + items[items.count - 1]
    }

    func capitalized(
        _ text: String
    ) -> String {
        text.prefix(1).uppercased() + text.dropFirst()
    }
}
