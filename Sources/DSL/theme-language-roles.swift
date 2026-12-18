/// Text roles and section rhythm: how loud each kind of text is, and how
/// a page divides into sections. A page names a role (`chapter`,
/// `caption`), never a size, and picks its heading level for the outline
/// alone: a footer's `h2` can be a `minor`, a statement can be a `p`.
public extension Theme.Language {
    /// One text role: its size in px at the two viewport ends and its
    /// weight. Line height and tracking follow the size, as the scale's
    /// steps do (`tokens()`).
    struct Role:
        Sendable,
        Hashable,
        Codable
    {
        public var min: Double
        public var max: Double
        public var weight: Int

        public init(
            min: Double,
            max: Double,
            weight: Int
        ) {
            self.min = min
            self.max = max
            self.weight = weight
        }
    }

    /// The roles, loudest first. The heading roles (`statement` to
    /// `item`, and `minor`) are set in the heading family and style; the
    /// text roles (`lead`, `small`, `caption`) in the body family.
    struct Roles:
        Sendable,
        Hashable,
        Codable
    {
        /// The page's loudest line: a claim on its own band.
        public var statement: Role
        /// The page's name or promise, at the top.
        public var hero: Role
        /// A section's header: the compare, a router band.
        public var headline: Role
        /// A chapter of the main story.
        public var chapter: Role
        /// A card's or tile's heading.
        public var title: Role
        /// A name in a list or grid: a product, a column.
        public var item: Role
        /// The sentence under a headline.
        public var lead: Role
        /// Secondary text: compare cells, meta lines.
        public var small: Role
        /// A heading in lesser content: the footer, notes, asides.
        public var minor: Role
        /// Captions, footnotes, legal.
        public var caption: Role

        public init(
            statement: Role = .init(min: 40, max: 72, weight: 700),
            hero: Role = .init(min: 36, max: 60, weight: 700),
            headline: Role = .init(min: 32, max: 52, weight: 700),
            chapter: Role = .init(min: 28, max: 44, weight: 700),
            title: Role = .init(min: 21, max: 28, weight: 600),
            item: Role = .init(min: 18, max: 22, weight: 600),
            lead: Role = .init(min: 18, max: 21, weight: 400),
            small: Role = .init(min: 14, max: 15, weight: 400),
            minor: Role = .init(min: 13, max: 14, weight: 600),
            caption: Role = .init(min: 12, max: 12, weight: 400)
        ) {
            self.statement = statement
            self.hero = hero
            self.headline = headline
            self.chapter = chapter
            self.title = title
            self.item = item
            self.lead = lead
            self.small = small
            self.minor = minor
            self.caption = caption
        }

        public subscript(
            role: Theme.Tokens.Role
        ) -> Role {
            switch role {
            case .statement: return statement
            case .hero: return hero
            case .headline: return headline
            case .chapter: return chapter
            case .title: return title
            case .item: return item
            case .lead: return lead
            case .small: return small
            case .minor: return minor
            case .caption: return caption
            }
        }
    }

    /// How sections divide: the gap between them, the gap under a
    /// section's header, what marks the seam, and which tones a quiet and
    /// a loud band take. A gap of 0 at both ends takes the spacing scale
    /// (`section` for the gap, `xl` for the header), as `display` does.
    struct Sections:
        Sendable,
        Hashable,
        Codable
    {
        public var gap: Span
        public var header: Span
        public var divider: Divider
        public var quiet: QuietTone
        public var loud: LoudTone

        public init(
            gap: Span = .init(min: 0, max: 0),
            header: Span = .init(min: 0, max: 0),
            divider: Divider = .space,
            quiet: QuietTone = .soft,
            loud: LoudTone = .inverse
        ) {
            self.gap = gap
            self.header = header
            self.divider = divider
            self.quiet = quiet
            self.loud = loud
        }
    }

    /// What marks the seam between two sections: space alone, a hairline,
    /// or a change of tone (bands).
    enum Divider:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        case space
        case rule
        case tone
    }

    /// The tone of a quiet band (side matter, routers, notes).
    enum QuietTone:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        case base
        case soft
        case raised

        public var tone: Theme.Tokens.Tone {
            switch self {
            case .base: return .base
            case .soft: return .soft
            case .raised: return .raised
            }
        }
    }

    /// The tone of a loud band (a statement).
    enum LoudTone:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        case base
        case inverse
        case brand

        public var tone: Theme.Tokens.Tone {
            switch self {
            case .base: return .base
            case .inverse: return .inverse
            case .brand: return .brand
            }
        }
    }
}

public extension Theme.Language {
    /// The step on the scale a size in px stands at (fractional): where
    /// body is 0 and each ratio step 1, at the wide end.
    func step(
        px: Double
    ) -> Double {
        let ratio = typography.ratio.max
        guard px > 0, ratio > 1, typography.base.max > 0 else {
            return 0
        }
        return Self.logarithm(px / typography.base.max) / Self.logarithm(ratio)
    }

    /// A role's tokens: its fluid size, and line height and tracking by
    /// the step its wide size stands at, on the scale's own rules.
    func role(
        _ role: Theme.Tokens.Role
    ) -> Theme.Tokens.TypeRole {
        let spec = typography.roles[role]
        let step = step(px: spec.max)
        let rule = typography.lineHeight
        let lineHeight = step > 0
            ? Self.rounded(Swift.max(rule.minimum, rule.body - rule.tightening * (step + 0.5)))
            : rule.body
        let share = Swift.min(1, Swift.max(0, (step - 1) / 3))
        let tracking = step > 0
            ? Self.rounded(typography.tracking.heading + (typography.tracking.display - typography.tracking.heading) * share)
            : 0
        return .init(
            size: .init(minimum: Self.rem(spec.min), maximum: Self.rem(spec.max)),
            lineHeight: lineHeight,
            tracking: tracking,
            weight: spec.weight,
            font: role.isHeading ? .heading : .body
        )
    }

    /// The sections' tokens: a gap of 0 takes the spacing scale's step.
    func sectionTokens(
        spaces: [Theme.Tokens.Space: Theme.Tokens.Fluid]
    ) -> Theme.Tokens.Sections {
        func span(_ span: Span, else space: Theme.Tokens.Space) -> Theme.Tokens.Fluid {
            span.min > 0 && span.max > 0
                ? .init(minimum: Self.rem(span.min), maximum: Self.rem(span.max))
                : spaces[space] ?? 0
        }
        return .init(
            gap: span(sections.gap, else: .section),
            header: span(sections.header, else: .xl),
            divider: sections.divider.rawValue,
            quiet: sections.quiet.tone,
            loud: sections.loud.tone
        )
    }

    /// Natural logarithm by its series around 1 (no Foundation): exact to
    /// the 3 decimals line height and tracking keep.
    static func logarithm(
        _ x: Double
    ) -> Double {
        guard x > 0 else {
            return 0
        }
        // ln x = 2 artanh((x − 1) / (x + 1))
        let y = (x - 1) / (x + 1)
        let y2 = y * y
        var term = y
        var sum = 0.0
        var n = 1.0
        for _ in 0..<60 {
            sum += term / n
            term *= y2
            n += 2
        }
        return 2 * sum
    }
}

extension Theme.Language {
    /// The orders the roles keep: the heading roles, loudest first, and
    /// the text roles.
    static let roleLadders: [[Theme.Tokens.Role]] = [
        [.statement, .hero, .headline, .chapter, .title, .item, .minor],
        [.lead, .small, .caption],
    ]
}
