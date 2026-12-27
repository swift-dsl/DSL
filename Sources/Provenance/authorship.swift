/// Who made a text, in the three stages it goes through: whose idea it is,
/// who wrote it, and who went over it afterwards. Each stage names people,
/// a model, or both, and each can be unrecorded: what nobody wrote down is
/// said to be unknown, never taken to mean "no AI".
///
/// ```swift
/// // thought out by a person, written out by a model, read by that person
/// Authorship(
///     idea: .by("Ada"),
///     text: .ai(),
///     checks: [.init(.read, by: "Ada", on: "2026-07-22")]
/// )
/// ```
public struct Authorship:
    Sendable,
    Codable,
    Hashable
{
    /// The ideas, the framework, the choices. Nil when not recorded.
    public let idea: Stage<IdeaHelp>?
    /// The words. Nil when not recorded.
    public let text: Stage<TextHelp>?
    /// Who went over it, in order. Empty when nobody did; nil when not
    /// recorded.
    public let checks: [Check]?
    /// Whose work the text is about, when it renders someone else's. Not a
    /// maker: it says nothing about who wrote this.
    public let renders: Rendering?
    /// What is still open, in the site's words ("The references have not
    /// been looked up yet.").
    public let note: String?

    public init(
        idea: Stage<IdeaHelp>? = nil,
        text: Stage<TextHelp>? = nil,
        checks: [Check]? = nil,
        renders: Rendering? = nil,
        note: String? = nil
    ) {
        self.idea = idea
        self.text = text
        self.checks = checks
        self.renders = renders
        self.note = note
    }

    /// A person's own: their idea and their words. Whether a model helped
    /// is not recorded.
    public static func by(
        _ person: ProvenancePerson
    ) -> Self {
        .init(idea: .by(person), text: .by(person))
    }

    /// A model's own: its idea and its words. `checks` is empty when nobody
    /// went over it, nil when that isn't recorded.
    public static func ai(
        _ model: AIModel? = nil,
        checks: [Check]?,
        note: String? = nil
    ) -> Self {
        .init(idea: .ai(model), text: .ai(model), checks: checks, note: note)
    }

    /// Whose piece it is, for a name on a post or in the metadata: who
    /// wrote it, else whose idea a model wrote out. Nil for a model's own.
    public var person: ProvenancePerson? {
        text?.people.first ?? idea?.people.first
    }

    /// The name a post carries: the person's, else the model's.
    public var signature: String {
        person?.rawValue ?? (text?.model ?? idea?.model)?.label ?? "AI"
    }

    /// What idea and text make of it together.
    public var kind: Kind {
        guard let text else { return .unrecorded }

        if text.isByModel {
            guard text.people.isEmpty else { return .cowritten }
            guard let idea else { return renders == nil ? .unattributed : .rendered }
            return idea.people.isEmpty ? .generated : .composed
        }

        guard let idea, idea.people.isEmpty else { return .written }
        return .proposed
    }

    /// Whether a model had any part in it; nil when the record does not say.
    public var usesAI: Bool? {
        let shares = [idea?.usesAI, text?.usesAI, checks?.contains { $0.by.isModel }]

        if shares.contains(true) { return true }
        return shares.contains(nil) ? nil : false
    }

    /// A person read or edited the finished text. Someone's spelling check
    /// is not that, and neither is a model's reading.
    public var isReadByPerson: Bool {
        (checks ?? []).contains { !$0.by.isModel && $0.kind.coversContent }
    }

    /// A model wrote it alone and no person is on record as having read it.
    public var awaitsReader: Bool {
        text.map { $0.isByModel && $0.people.isEmpty } == true && !isReadByPerson
    }
}

public extension Authorship {
    /// One stage: the people in it and what a model did.
    struct Stage<Help: AuthorshipHelp>:
        Sendable,
        Codable,
        Hashable
    {
        public enum Share:
            Sendable,
            Codable,
            Hashable
        {
            /// Nobody wrote down whether a model helped.
            case unrecorded
            /// No model was used.
            case none
            /// The people did it, a model helped with these. Never empty.
            case help(Set<Help>, AIModel?)
            /// The model did it, alone or with the people named.
            case maker(AIModel?)
        }

        public let people: [ProvenancePerson]
        public let share: Share

        private init(
            people: [ProvenancePerson],
            share: Share
        ) {
            self.people = people
            self.share = share
        }

        /// People did it. `help` is what a model did beside them: an empty
        /// set says that none was used, nil that it isn't recorded.
        public static func by(
            _ person: ProvenancePerson,
            _ others: ProvenancePerson...,
            help: Set<Help>? = nil,
            model: AIModel? = nil
        ) -> Self {
            .init(
                people: [person] + others,
                share: help.map { $0.isEmpty ? .none : .help($0, model) } ?? .unrecorded
            )
        }

        /// A model did it.
        public static func ai(
            _ model: AIModel? = nil
        ) -> Self {
            .init(people: [], share: .maker(model))
        }

        /// People and a model did it together.
        public static func together(
            _ person: ProvenancePerson,
            _ others: ProvenancePerson...,
            model: AIModel? = nil
        ) -> Self {
            .init(people: [person] + others, share: .maker(model))
        }

        public var isByModel: Bool {
            if case .maker = share { return true }
            return false
        }

        public var help: Set<Help> {
            if case .help(let help, _) = share { return help }
            return []
        }

        public var usesAI: Bool? {
            switch share {
            case .unrecorded: nil
            case .none: false
            case .help, .maker: true
            }
        }

        public var model: AIModel? {
            switch share {
            case .unrecorded, .none: nil
            case .help(_, let model), .maker(let model): model
            }
        }

        private enum CodingKeys: String, CodingKey {
            case people
            case share
        }

        public init(
            from decoder: any Decoder
        ) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let people = try container.decode([ProvenancePerson].self, forKey: .people)
            let share = try container.decode(Share.self, forKey: .share)

            func reject(_ message: String) -> DecodingError {
                .dataCorruptedError(forKey: .share, in: container, debugDescription: message)
            }

            switch share {
            case .maker:
                break
            case .help(let help, _) where help.isEmpty:
                throw reject("Help names at least one thing.")
            case .unrecorded, .none, .help:
                guard !people.isEmpty else { throw reject("A stage names a person or a model.") }
            }

            self.init(people: people, share: share)
        }
    }

    enum Maker:
        Sendable,
        Codable,
        Hashable,
        ExpressibleByStringLiteral
    {
        case person(ProvenancePerson)
        case model(AIModel?)

        public init(
            stringLiteral value: String
        ) {
            self = .person(.init(rawValue: value))
        }

        public var isModel: Bool {
            if case .model = self { return true }
            return false
        }
    }

    /// Someone, or a model, going over the finished text.
    struct Check:
        Sendable,
        Codable,
        Hashable
    {
        public enum Kind:
            String,
            Sendable,
            Codable,
            Hashable,
            CaseIterable
        {
            case spelling
            case translation
            /// The facts and the references.
            case facts
            /// Read in full, and let stand.
            case read
            /// Read in full, and changed where needed.
            case edited

            /// The whole text was judged, not one side of it.
            public var coversContent: Bool {
                self == .read || self == .edited
            }
        }

        public let kind: Kind
        public let by: Maker
        /// An ISO date (`2026-11-12`).
        public let on: String?

        public init(
            _ kind: Kind,
            by maker: Maker,
            on date: String? = nil
        ) {
            self.kind = kind
            self.by = maker
            self.on = date
        }
    }

    struct Rendering:
        Sendable,
        Codable,
        Hashable
    {
        public let of: ProvenancePerson
        /// The person had a hand in this text, or approved it.
        public let tookPart: Bool

        public init(
            of person: ProvenancePerson,
            tookPart: Bool = false
        ) {
            self.of = person
            self.tookPart = tookPart
        }
    }
}

/// What a model can help with in one stage.
public protocol AuthorshipHelp:
    AuthorshipTerm,
    Codable,
    Hashable,
    CaseIterable
{
    /// The bare noun in a list: "sources and structure".
    func noun(
        _ language: Provenance.Language
    ) -> String
}

public extension Authorship {
    enum IdeaHelp:
        String,
        AuthorshipHelp
    {
        /// Finding and gathering sources.
        case sources
        /// Ordering the argument.
        case structure
    }

    enum TextHelp:
        String,
        AuthorshipHelp
    {
        /// Wording of sentences the person wrote.
        case phrasing
        /// Some passages are the model's.
        case passages
    }

    /// What idea and text make of it together. Every authorship has one.
    enum Kind:
        String,
        Sendable,
        Codable,
        Hashable,
        CaseIterable
    {
        /// A person wrote it.
        case written
        /// A person wrote it from a model's idea.
        case proposed
        /// A person wrote it together with a model.
        case cowritten
        /// A person's idea, a model's words.
        case composed
        /// A model's idea and words.
        case generated
        /// Someone else's work, described by a model.
        case rendered
        /// A model's words; whose idea is not recorded.
        case unattributed
        /// Who wrote it is not recorded.
        case unrecorded
    }
}

/// A model, as exactly as is known: a name alone will do.
public struct AIModel:
    Sendable,
    Codable,
    Hashable
{
    public let name: String
    public let provider: String?
    public let generation: String?
    /// The identifier it was called by, for repeating the work.
    public let identifier: String?

    public init(
        _ name: String,
        generation: String? = nil,
        provider: String? = nil,
        identifier: String? = nil
    ) {
        self.name = name
        self.generation = generation
        self.provider = provider
        self.identifier = identifier
    }

    /// "Opus 5.5".
    public var label: String {
        [name, generation].compactMap { $0 }.joined(separator: " ")
    }
}
