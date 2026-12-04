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
            case info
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
        /// In rem; `pill` is any large value.
        public var radii: [Radius: Double]
        /// How a box's radius follows its container's: 1 = concentric
        /// (outer radius minus the padding between), 0 = the same radius.
        public var radiusNesting: Double
        /// In rem.
        public var spaces: [Space: Double]
        /// Shadow values as the target writes them (CSS `box-shadow`).
        public var shadows: [Shadow: String]
        /// Overrides on top of `shadows` for the dark scheme.
        public var darkShadows: [Shadow: String]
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

        public init(
            colors: [Color: ThemeColor] = [:],
            darkColors: [Color: ThemeColor] = [:],
            fonts: [Font: String] = [:],
            sizes: [Size: Fluid] = [:],
            lineHeight: Double = 1.5,
            lineHeights: [Size: Double] = [:],
            viewport: Viewport = .init(),
            radii: [Radius: Double] = [:],
            radiusNesting: Double = 1,
            spaces: [Space: Double] = [:],
            shadows: [Shadow: String] = [:],
            darkShadows: [Shadow: String] = [:],
            durations: [Duration: Int] = [:],
            easing: String = "cubic-bezier(.2, 0, 0, 1)",
            states: [State: Double] = [:],
            focusRing: FocusRing = .init(),
            layers: [Layer: Int] = [:],
            glass: Glass = .init(),
            scrim: Double = 0.5
        ) {
            self.colors = colors
            self.darkColors = darkColors
            self.fonts = fonts
            self.sizes = sizes
            self.lineHeight = lineHeight
            self.lineHeights = lineHeights
            self.viewport = viewport
            self.radii = radii
            self.radiusNesting = radiusNesting
            self.spaces = spaces
            self.shadows = shadows
            self.darkShadows = darkShadows
            self.durations = durations
            self.easing = easing
            self.states = states
            self.focusRing = focusRing
            self.layers = layers
            self.glass = glass
            self.scrim = scrim
        }

        /// `overlay`'s tokens where it sets them, these elsewhere: a site
        /// theme is `standard.merging(site)`, so it sets only what differs.
        /// Single values (line height, viewport, easing, focus ring, glass,
        /// scrim, nesting) are always the overlay's.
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
                radii: radii.merging(overlay.radii) { $1 },
                radiusNesting: overlay.radiusNesting,
                spaces: spaces.merging(overlay.spaces) { $1 },
                shadows: shadows.merging(overlay.shadows) { $1 },
                darkShadows: darkShadows.merging(overlay.darkShadows) { $1 },
                durations: durations.merging(overlay.durations) { $1 },
                easing: overlay.easing,
                states: states.merging(overlay.states) { $1 },
                focusRing: overlay.focusRing,
                layers: layers.merging(overlay.layers) { $1 },
                glass: overlay.glass,
                scrim: overlay.scrim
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

        /// Neutral greys, a blue accent, system fonts: every token set.
        public static var standard: Self {
            .init(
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
                    .accent: .init(hex: 0x0969DA),
                    .accent_contrast: .init(hex: 0xFFFFFF),
                    .accent_mark: .init(hex: 0x0969DA),
                    .link: .init(hex: 0x0969DA),
                    .focus: .init(hex: 0x54AEFF),
                    .success: .init(hex: 0x1A7F37),
                    .warning: .init(hex: 0x9A6700),
                    .danger: .init(hex: 0xCF222E),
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
                    .accent: .init(hex: 0x4493F8),
                    .accent_contrast: .init(hex: 0x0D1117),
                    .accent_mark: .init(hex: 0x4493F8),
                    .link: .init(hex: 0x4493F8),
                    .focus: .init(hex: 0x1F6FEB),
                    .success: .init(hex: 0x3FB950),
                    .warning: .init(hex: 0xD29922),
                    .danger: .init(hex: 0xF85149),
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
