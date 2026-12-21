/// Interface tokens: what components are styled with. A component reads
/// tokens, never a site's own values, so a site restyles every component
/// by its theme and adjusts single components by their local tokens.
/// `standard` is neutral and complete: components render without a theme.
/// A `Theme.Language` computes a complete set from a few intentions.
public extension Theme {
    struct Tokens:
        Sendable,
        Hashable,
        Codable
    {
        public enum Color:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            /// The page.
            case surface
            /// Cards, panels and inputs on the page.
            case surface_raised
            /// Menus, popovers and dialogs: above raised.
            case surface_overlay
            /// Sunken fills: wells, quiet sections, hover, stripes, code.
            case surface_soft
            /// Emphasised fills: selection, active.
            case surface_strong

            case text
            case text_muted

            case border
            case border_subtle

            /// The brand colour: identity (bands, eyebrows, the mark).
            case brand
            /// Text and icons on `brand`.
            case brand_contrast
            /// A light fill in the brand's hue (dark: a deep one): guarantees,
            /// check marks, selected rows. Text reads on it.
            case brand_soft
            /// The primary button's fill (accent, brand or ink).
            case action
            /// Text and icons on `action`.
            case action_contrast
            /// `action` on hover.
            case action_hover
            /// Primary actions and accent text: readable on every surface.
            case accent
            /// Text and icons on `accent`.
            case accent_contrast
            /// The accent for marks that carry no text (selected borders,
            /// progress, chips): needs only the UI contrast.
            case accent_mark
            case link
            case focus

            case success
            case warning
            case danger
            /// Text and icons on `danger` (an armed destructive button).
            case danger_contrast
            case info

            /// Figures: the diverging pair and its midpoint
            /// (`palette.data`), for added/removed, appetitive/aversive.
            case data_positive
            case data_negative
            case data_neutral
            /// Figures: the categorical series, one hue each.
            case data_1
            case data_2
            case data_3
            case data_4
            case data_5
        }

        public enum Font:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case body
            case heading
            case mono
        }

        /// Steps of the type scale.
        public enum Size:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case xs
            case s
            case m
            case l
            case xl
            case xxl
            case display
        }

        public enum Radius:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case s
            case m
            case l
            case pill
        }

        /// Steps of the spacing scale.
        public enum Space:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case xs
            case s
            case m
            case l
            case xl
            case xxl
            /// Between page sections.
            case section
        }

        public enum Shadow:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case low
            case medium
            case high
        }

        public enum Duration:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case fast
            case normal
            case slow
        }

        /// Interaction states: the opacity of the state layer (the
        /// element's own text colour over it), or of the whole element
        /// when disabled.
        public enum State:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case hover
            case pressed
            case disabled
        }

        /// Font weights by role.
        public enum Weight:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case body
            case strong
            case heading
            case label
        }

        /// Composite effects, written as the target writes them: the
        /// selection ring and the focus halo (`box-shadow`), the overlay
        /// over photographs (a gradient).
        public enum Effect:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case selection
            /// `none` for a one-colour ring.
            case focus_halo
            case photo
            /// Text over `photo` (a colour): light in both schemes, as the
            /// overlay is dark in both.
            case photo_ink
            /// A shadow's colour, at the `high` shadow's strength: the
            /// light scheme's tint on a light ground, black on a dark one.
            /// For shadows the shadow tokens don't shape (a drawer's
            /// sideways shadow): never mix the text colour into a shadow,
            /// as it turns light in dark mode and the shadow glows.
            case shadow
            /// Bands of light over the page's ground (a background image;
            /// `none` without a glow), never under running text.
            case glow
            /// The light on its own dark ground, a whole panel's background.
            case glow_panel
            /// Text on `glow_panel` (a colour).
            case glow_ink
            /// A tile of film grain to blend over either (`none` without).
            case grain
            /// What large figures are filled with (`background-clip: text`).
            case figure
        }

        /// The label style: a type step, its family, case, weight and
        /// tracking.
        public struct Label:
            Sendable,
            Hashable,
            Codable
        {
            public var size: Size
            public var uppercase: Bool
            public var weight: Int
            /// em.
            public var tracking: Double
            public var font: Font

            public init(
                size: Size = .xs,
                uppercase: Bool = false,
                weight: Int = 600,
                tracking: Double = 0,
                font: Font = .body
            ) {
                self.size = size
                self.uppercase = uppercase
                self.weight = weight
                self.tracking = tracking
                self.font = font
            }
        }

        /// A context a container sets for everything inside it (CSS:
        /// `data-tone`): the colour roles are redefined for its subtree, so
        /// a component inside contrasts with its container without knowing
        /// which one it is. `base` is the page's own roles (to return to
        /// them inside another tone), `soft` and `raised` sit on those
        /// surfaces, `inverse` swaps ground and ink (a dark band on a light
        /// page, a light one on a dark page), `brand` sits on the brand.
        public enum Tone:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case base
            case soft
            case raised
            case inverse
            case brand
        }

        /// A tone's roles: every colour role, and the effects drawn in
        /// them (the selection ring and the focus halo), complete in both
        /// schemes (`darkColors` is a full set, not overrides).
        public struct ToneRoles:
            Sendable,
            Hashable,
            Codable
        {
            public var colors: [Color: ThemeColor]
            public var darkColors: [Color: ThemeColor]
            public var effects: [Effect: String]
            public var darkEffects: [Effect: String]

            public init(
                colors: [Color: ThemeColor] = [:],
                darkColors: [Color: ThemeColor] = [:],
                effects: [Effect: String] = [:],
                darkEffects: [Effect: String] = [:]
            ) {
                self.colors = colors
                self.darkColors = darkColors
                self.effects = effects
                self.darkEffects = darkEffects
            }

            public func colors(
                _ scheme: Scheme
            ) -> [Color: ThemeColor] {
                scheme == .light ? colors : darkColors
            }

            public func effects(
                _ scheme: Scheme
            ) -> [Effect: String] {
                scheme == .light ? effects : darkEffects
            }
        }

        /// Text roles, loudest first: a page names one (`chapter`,
        /// `caption`) instead of a size, and picks the heading level for
        /// the outline alone (CSS: `data-type`).
        public enum Role:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case statement
            case hero
            case headline
            case chapter
            case title
            case item
            case lead
            case small
            case minor
            case caption

            /// Set in the heading family and style.
            public var isHeading: Bool {
                switch self {
                case .lead, .small, .caption: return false
                default: return true
                }
            }
        }

        /// A text role's type: size (rem, fluid), line height, tracking
        /// (em), weight and family.
        public struct TypeRole:
            Sendable,
            Hashable,
            Codable
        {
            public var size: Fluid
            public var lineHeight: Double
            public var tracking: Double
            public var weight: Int
            public var font: Font

            public init(
                size: Fluid,
                lineHeight: Double,
                tracking: Double = 0,
                weight: Int,
                font: Font
            ) {
                self.size = size
                self.lineHeight = lineHeight
                self.tracking = tracking
                self.weight = weight
                self.font = font
            }
        }

        /// How sections divide: the gap between them and under a header
        /// (rem, fluid), the seam (`space`, `rule` or `tone`), and the
        /// tones a quiet and a loud band take.
        public struct Sections:
            Sendable,
            Hashable,
            Codable
        {
            /// A section's kind of band: the page itself, side matter, a
            /// statement.
            public enum Band:
                String,
                Sendable,
                Hashable,
                Codable,
                CaseIterable
            {
                case plain
                case quiet
                case loud
            }

            public var gap: Fluid
            public var header: Fluid
            public var divider: String
            public var quiet: Tone
            public var loud: Tone

            public init(
                gap: Fluid = 4,
                header: Fluid = 2,
                divider: String = "space",
                quiet: Tone = .soft,
                loud: Tone = .inverse
            ) {
                self.gap = gap
                self.header = header
                self.divider = divider
                self.quiet = quiet
                self.loud = loud
            }

            /// The tone a band of `band` takes.
            public func tone(
                _ band: Band
            ) -> Tone {
                switch band {
                case .plain: return .base
                case .quiet: return quiet
                case .loud: return loud
                }
            }

            /// Whether a hairline marks the seam.
            public var ruled: Bool {
                divider == "rule"
            }
        }

        /// Named stacking levels (`z-index`).
        public enum Layer:
            String,
            Sendable,
            Hashable,
            Codable,
            CodingKeyRepresentable,
            CaseIterable
        {
            case raised
            case sticky
            case dropdown
            case overlay
            case modal
            case toast
        }

        /// A size that grows with the viewport: `minimum` rem at the
        /// narrow end of `Tokens.viewport`, `maximum` rem at the wide end.
        /// A plain number is a fixed size.
        public struct Fluid:
            Sendable,
            Hashable,
            ExpressibleByFloatLiteral,
            ExpressibleByIntegerLiteral
        {
            public var minimum: Double
            public var maximum: Double

            public init(
                minimum: Double,
                maximum: Double
            ) {
                self.minimum = minimum
                self.maximum = maximum
            }

            public init(
                _ fixed: Double
            ) {
                self.init(
                    minimum: fixed,
                    maximum: fixed
                )
            }

            public init(
                floatLiteral value: Double
            ) {
                self.init(value)
            }

            public init(
                integerLiteral value: Int
            ) {
                self.init(Double(value))
            }

            public var isFixed: Bool {
                minimum == maximum
            }
        }

        /// The viewport widths (px) between which fluid sizes grow.
        public struct Viewport:
            Sendable,
            Hashable,
            Codable
        {
            public var minimum: Double
            public var maximum: Double

            public init(
                minimum: Double = 360,
                maximum: Double = 1280
            ) {
                self.minimum = minimum
                self.maximum = maximum
            }
        }

        /// The page's frame: the widest content and the side margin
        /// (`viewport` vw between `gutterMin` and `gutterMax`), in px.
        public struct Layout:
            Sendable,
            Hashable,
            Codable
        {
            public var width: Double
            public var gutterMin: Double
            public var gutterViewport: Double
            public var gutterMax: Double

            public init(
                width: Double = 1240,
                gutterMin: Double = 12,
                gutterViewport: Double = 2.4,
                gutterMax: Double = 32
            ) {
                self.width = width
                self.gutterMin = gutterMin
                self.gutterViewport = gutterViewport
                self.gutterMax = gutterMax
            }

            /// The margin at a window `width` px wide.
            public func gutter(
                at window: Double
            ) -> Double {
                min(gutterMax, max(gutterMin, window * gutterViewport / 100))
            }

            /// The content's width in a window `window` px wide.
            public func content(
                at window: Double
            ) -> Double {
                min(width, window - 2 * gutter(at: window))
            }
        }

        /// The focus outline, in px.
        public struct FocusRing:
            Sendable,
            Hashable,
            Codable
        {
            public var width: Double
            public var offset: Double

            public init(
                width: Double = 2,
                offset: Double = 2
            ) {
                self.width = width
                self.offset = offset
            }
        }

        /// See-through surfaces over content (a sticky header over a
        /// photo): the surface's opacity and the backdrop blur (px).
        public struct Glass:
            Sendable,
            Hashable,
            Codable
        {
            public var opacity: Double
            public var blur: Double

            public init(
                opacity: Double = 0.72,
                blur: Double = 14
            ) {
                self.opacity = opacity
                self.blur = blur
            }
        }

        public var colors: [Color: ThemeColor]
        /// Overrides on top of `colors` for the dark scheme.
        public var darkColors: [Color: ThemeColor]
        /// Font stacks (`"Inter", system-ui, sans-serif`).
        public var fonts: [Font: String]
        /// In rem, fixed or fluid.
        public var sizes: [Size: Fluid]
        /// Body line height.
        public var lineHeight: Double
        /// Line height per type step; steps without one use `lineHeight`.
        public var lineHeights: [Size: Double]
        public var viewport: Viewport
        public var weights: [Weight: Int]
        /// Letter-spacing per type step in em; steps without one are 0.
        public var tracking: [Size: Double]
        public var label: Label
        /// `normal` or `italic`.
        public var headingStyle: String
        /// The reading width of running text, in `ch`.
        public var measure: Double
        /// In rem; `pill` (controls) is any large value, or the base radius
        /// for square-cornered controls.
        public var radii: [Radius: Double]
        /// How a box's radius follows its container's: 1 = concentric
        /// (outer radius minus the padding between), 0 = the same radius.
        public var radiusNesting: Double
        /// In rem, fixed or fluid.
        public var spaces: [Space: Fluid]
        /// Shadow values as the target writes them (CSS `box-shadow`).
        public var shadows: [Shadow: String]
        /// Overrides on top of `shadows` for the dark scheme.
        public var darkShadows: [Shadow: String]
        public var effects: [Effect: String]
        /// Overrides on top of `effects` for the dark scheme.
        public var darkEffects: [Effect: String]
        /// In milliseconds.
        public var durations: [Duration: Int]
        /// The standard easing (CSS `transition-timing-function`).
        public var easing: String
        /// Opacities, 0–1.
        public var states: [State: Double]
        public var focusRing: FocusRing
        /// `z-index` per layer.
        public var layers: [Layer: Int]
        public var glass: Glass
        /// The opacity of the dimming behind modal layers, 0–1.
        public var scrim: Double
        /// The roles inside each tone.
        public var tones: [Tone: ToneRoles]
        public var layout: Layout
        /// The text roles.
        public var roles: [Role: TypeRole]
        public var sections: Sections

        public init(
            colors: [Color: ThemeColor] = [:],
            darkColors: [Color: ThemeColor] = [:],
            fonts: [Font: String] = [:],
            sizes: [Size: Fluid] = [:],
            lineHeight: Double = 1.5,
            lineHeights: [Size: Double] = [:],
            viewport: Viewport = .init(),
            weights: [Weight: Int] = [:],
            tracking: [Size: Double] = [:],
            label: Label = .init(),
            headingStyle: String = "normal",
            measure: Double = 66,
            radii: [Radius: Double] = [:],
            radiusNesting: Double = 1,
            spaces: [Space: Fluid] = [:],
            shadows: [Shadow: String] = [:],
            darkShadows: [Shadow: String] = [:],
            effects: [Effect: String] = [:],
            darkEffects: [Effect: String] = [:],
            durations: [Duration: Int] = [:],
            easing: String = "cubic-bezier(.2, 0, 0, 1)",
            states: [State: Double] = [:],
            focusRing: FocusRing = .init(),
            layers: [Layer: Int] = [:],
            glass: Glass = .init(),
            scrim: Double = 0.5,
            tones: [Tone: ToneRoles] = [:],
            layout: Layout = .init(),
            roles: [Role: TypeRole] = [:],
            sections: Sections = .init()
        ) {
            self.colors = colors
            self.darkColors = darkColors
            self.fonts = fonts
            self.sizes = sizes
            self.lineHeight = lineHeight
            self.lineHeights = lineHeights
            self.viewport = viewport
            self.weights = weights
            self.tracking = tracking
            self.label = label
            self.headingStyle = headingStyle
            self.measure = measure
            self.radii = radii
            self.radiusNesting = radiusNesting
            self.spaces = spaces
            self.shadows = shadows
            self.darkShadows = darkShadows
            self.effects = effects
            self.darkEffects = darkEffects
            self.durations = durations
            self.easing = easing
            self.states = states
            self.focusRing = focusRing
            self.layers = layers
            self.glass = glass
            self.scrim = scrim
            self.tones = tones
            self.layout = layout
            self.roles = roles
            self.sections = sections
        }

        /// `overlay`'s tokens where it sets them, these elsewhere: a site
        /// theme is `standard.merging(site)`, so it sets only what differs.
        /// Single values (line height, viewport, label, heading style,
        /// measure, easing, focus ring, glass, scrim, nesting, layout,
        /// sections) are always the overlay's; a tone or a role the overlay
        /// sets replaces the whole tone or role.
        public func merging(
            _ overlay: Tokens
        ) -> Tokens {
            .init(
                colors: colors.merging(overlay.colors) { $1 },
                darkColors: darkColors.merging(overlay.darkColors) { $1 },
                fonts: fonts.merging(overlay.fonts) { $1 },
                sizes: sizes.merging(overlay.sizes) { $1 },
                lineHeight: overlay.lineHeight,
                lineHeights: lineHeights.merging(overlay.lineHeights) { $1 },
                viewport: overlay.viewport,
                weights: weights.merging(overlay.weights) { $1 },
                tracking: tracking.merging(overlay.tracking) { $1 },
                label: overlay.label,
                headingStyle: overlay.headingStyle,
                measure: overlay.measure,
                radii: radii.merging(overlay.radii) { $1 },
                radiusNesting: overlay.radiusNesting,
                spaces: spaces.merging(overlay.spaces) { $1 },
                shadows: shadows.merging(overlay.shadows) { $1 },
                darkShadows: darkShadows.merging(overlay.darkShadows) { $1 },
                effects: effects.merging(overlay.effects) { $1 },
                darkEffects: darkEffects.merging(overlay.darkEffects) { $1 },
                durations: durations.merging(overlay.durations) { $1 },
                easing: overlay.easing,
                states: states.merging(overlay.states) { $1 },
                focusRing: overlay.focusRing,
                layers: layers.merging(overlay.layers) { $1 },
                glass: overlay.glass,
                scrim: overlay.scrim,
                tones: tones.merging(overlay.tones) { $1 },
                layout: overlay.layout,
                roles: roles.merging(overlay.roles) { $1 },
                sections: overlay.sections
            )
        }

        /// The colour in `scheme`: the dark override, else the light value.
        public func color(
            _ color: Color,
            scheme: Scheme = .light
        ) -> ThemeColor? {
            switch scheme {
            case .light:
                return colors[color]
            case .dark:
                return darkColors[color] ?? colors[color]
            }
        }

        /// The shadow in `scheme`: the dark override, else the light value.
        public func shadow(
            _ shadow: Shadow,
            scheme: Scheme = .light
        ) -> String? {
            switch scheme {
            case .light:
                return shadows[shadow]
            case .dark:
                return darkShadows[shadow] ?? shadows[shadow]
            }
        }

        /// The effect in `scheme`: the dark override, else the light value.
        public func effect(
            _ effect: Effect,
            scheme: Scheme = .light
        ) -> String? {
            switch scheme {
            case .light:
                return effects[effect]
            case .dark:
                return darkEffects[effect] ?? effects[effect]
            }
        }

        /// Neutral greys, a blue accent, system fonts: every token set. Its
        /// tones are `base` and `inverse` (the other scheme's roles).
        public static var standard: Self {
            var standard = Self(
                colors: [
                    .surface: .init(hex: 0xFFFFFF),
                    .surface_raised: .init(hex: 0xFFFFFF),
                    .surface_overlay: .init(hex: 0xFFFFFF),
                    .surface_soft: .init(hex: 0xF5F6F8),
                    .surface_strong: .init(hex: 0xE6E9EE),
                    .text: .init(hex: 0x1F2328),
                    .text_muted: .init(hex: 0x5F6B76),
                    .border: .init(hex: 0xD0D7DE),
                    .border_subtle: .init(hex: 0xE6E9EE),
                    .brand: .init(hex: 0x1F2328),
                    .brand_contrast: .init(hex: 0xFFFFFF),
                    .brand_soft: .init(hex: 0xEEF1F4),
                    .action: .init(hex: 0x0969DA),
                    .action_contrast: .init(hex: 0xFFFFFF),
                    .action_hover: .init(hex: 0x0858B8),
                    .accent: .init(hex: 0x0969DA),
                    .accent_contrast: .init(hex: 0xFFFFFF),
                    .accent_mark: .init(hex: 0x0969DA),
                    .link: .init(hex: 0x0969DA),
                    .focus: .init(hex: 0x54AEFF),
                    .success: .init(hex: 0x1A7F37),
                    .warning: .init(hex: 0x9A6700),
                    .danger: .init(hex: 0xCF222E),
                    .danger_contrast: .init(hex: 0xFFFFFF),
                    .info: .init(hex: 0x0969DA),
                ],
                darkColors: [
                    .surface: .init(hex: 0x0D1117),
                    .surface_raised: .init(hex: 0x161B22),
                    .surface_overlay: .init(hex: 0x1C2128),
                    .surface_soft: .init(hex: 0x161B22),
                    .surface_strong: .init(hex: 0x30363D),
                    .text: .init(hex: 0xE6EDF3),
                    .text_muted: .init(hex: 0x8D96A0),
                    .border: .init(hex: 0x30363D),
                    .border_subtle: .init(hex: 0x21262D),
                    .brand: .init(hex: 0xE6EDF3),
                    .brand_contrast: .init(hex: 0x0D1117),
                    .brand_soft: .init(hex: 0x1B2230),
                    .action: .init(hex: 0x4493F8),
                    .action_contrast: .init(hex: 0x0D1117),
                    .action_hover: .init(hex: 0x6CA9FA),
                    .accent: .init(hex: 0x4493F8),
                    .accent_contrast: .init(hex: 0x0D1117),
                    .accent_mark: .init(hex: 0x4493F8),
                    .link: .init(hex: 0x4493F8),
                    .focus: .init(hex: 0x1F6FEB),
                    .success: .init(hex: 0x3FB950),
                    .warning: .init(hex: 0xD29922),
                    .danger: .init(hex: 0xF85149),
                    .danger_contrast: .init(hex: 0x0D1117),
                    .info: .init(hex: 0x4493F8),
                ],
                fonts: [
                    .body: "system-ui, -apple-system, \"Segoe UI\", Roboto, sans-serif",
                    .heading: "system-ui, -apple-system, \"Segoe UI\", Roboto, sans-serif",
                    .mono: "ui-monospace, SFMono-Regular, Menlo, Consolas, monospace",
                ],
                sizes: [
                    .xs: 0.75,
                    .s: 0.875,
                    .m: 1,
                    .l: 1.25,
                    .xl: 1.5,
                    .xxl: 2,
                    .display: 2.5,
                ],
                lineHeight: 1.5,
                lineHeights: [
                    .xs: 1.5,
                    .s: 1.5,
                    .m: 1.5,
                    .l: 1.4,
                    .xl: 1.3,
                    .xxl: 1.25,
                    .display: 1.15,
                ],
                viewport: .init(),
                weights: [
                    .body: 400,
                    .strong: 600,
                    .heading: 700,
                    .label: 600,
                ],
                tracking: [:],
                label: .init(),
                headingStyle: "normal",
                measure: 66,
                radii: [
                    .s: 0.25,
                    .m: 0.5,
                    .l: 0.75,
                    .pill: 999,
                ],
                radiusNesting: 1,
                spaces: [
                    .xs: 0.25,
                    .s: 0.5,
                    .m: 1,
                    .l: 1.5,
                    .xl: 2,
                    .xxl: 3,
                    .section: 4,
                ],
                shadows: [
                    .low: "0 1px 2px rgba(15, 23, 42, .08)",
                    .medium: "0 4px 12px rgba(15, 23, 42, .10)",
                    .high: "0 12px 32px rgba(15, 23, 42, .16)",
                ],
                darkShadows: [
                    .low: "0 1px 2px rgba(0, 0, 0, .4)",
                    .medium: "0 4px 14px rgba(0, 0, 0, .45)",
                    .high: "0 18px 48px rgba(0, 0, 0, .55)",
                ],
                effects: [
                    .selection: "0 0 0 4px rgba(9, 105, 218, .16)",
                    .focus_halo: "none",
                    .photo: "linear-gradient(180deg, rgba(15, 23, 42, .6) 0, rgba(15, 23, 42, .18) 42%, rgba(15, 23, 42, 0) 62%)",
                    .photo_ink: "#ffffff",
                    .shadow: "rgba(15, 23, 42, .16)",
                    .glow: "none",
                    .glow_panel: "linear-gradient(#1f2328, #1f2328)",
                    .glow_ink: "#ffffff",
                    .grain: "none",
                    .figure: "linear-gradient(currentColor, currentColor)",
                ],
                darkEffects: [
                    .selection: "0 0 0 4px rgba(68, 147, 248, .24)",
                    .shadow: "rgba(0, 0, 0, .55)",
                ],
                durations: [
                    .fast: 120,
                    .normal: 200,
                    .slow: 320,
                ],
                easing: "cubic-bezier(.2, 0, 0, 1)",
                states: [
                    .hover: 0.08,
                    .pressed: 0.14,
                    .disabled: 0.42,
                ],
                focusRing: .init(),
                layers: [
                    .raised: 1,
                    .sticky: 100,
                    .dropdown: 200,
                    .overlay: 300,
                    .modal: 400,
                    .toast: 500,
                ],
                glass: .init(),
                scrim: 0.5
            )
            let effects = standard.effects.filter { !$0.key.isPageOnly }
            let darkEffects = effects.merging(standard.darkEffects.filter { !$0.key.isPageOnly }) { $1 }
            // the roles and sections the standard language computes
            let language = Theme.Language.standard
            standard.roles = Dictionary(uniqueKeysWithValues: Role.allCases.map { ($0, language.role($0)) })
            standard.sections = language.sectionTokens(spaces: standard.spaces)
            standard.tones = [
                .base: .init(
                    colors: standard.colors,
                    darkColors: standard.colors.merging(standard.darkColors) { $1 },
                    effects: effects,
                    darkEffects: darkEffects
                ),
                .inverse: .init(
                    colors: standard.colors.merging(standard.darkColors) { $1 },
                    darkColors: standard.colors,
                    effects: darkEffects,
                    darkEffects: effects
                ),
            ]
            return standard
        }
    }
}

/// A fixed size encodes as a number, a fluid one as
/// `{"minimum": …, "maximum": …}`.
extension Theme.Tokens.Fluid: Codable {
    private enum CodingKeys: String, CodingKey {
        case minimum
        case maximum
    }

    public init(
        from decoder: any Decoder
    ) throws {
        if let fixed = try? decoder.singleValueContainer().decode(Double.self) {
            self.init(fixed)
            return
        }

        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            minimum: try container.decode(Double.self, forKey: .minimum),
            maximum: try container.decode(Double.self, forKey: .maximum)
        )
    }

    public func encode(
        to encoder: any Encoder
    ) throws {
        if isFixed {
            var container = encoder.singleValueContainer()
            try container.encode(minimum)
            return
        }

        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(minimum, forKey: .minimum)
        try container.encode(maximum, forKey: .maximum)
    }
}

public extension ThemeColor {
    /// `0xRRGGBB`.
    init(
        hex: UInt32
    ) {
        self.init(
            red: UInt8((hex >> 16) & 0xFF),
            green: UInt8((hex >> 8) & 0xFF),
            blue: UInt8(hex & 0xFF)
        )
    }
}

public extension Theme.Tokens.Effect {
    /// The photo overlay, the light and the text on them bring their own
    /// ground: the page's, the same in both schemes, never a tone's.
    var isPageOnly: Bool {
        switch self {
        case .photo, .photo_ink, .glow, .glow_panel, .glow_ink, .grain: return true
        case .selection, .focus_halo, .shadow, .figure: return false
        }
    }
}
