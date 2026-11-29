/// Interface tokens: what components are styled with. A component reads
/// tokens, never a site's own values, so a site restyles every component
/// by its theme and adjusts single components by their local tokens.
/// `standard` is neutral and complete: components render without a theme.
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
            /// Quiet fills: hover, stripes, code.
            case surface_soft
            /// Emphasised fills: selection, active.
            case surface_strong

            case text
            case text_muted

            case border
            case border_subtle

            /// The brand colour: primary actions.
            case brand
            /// Text and icons on `brand`.
            case brand_contrast
            /// Highlights, links, selection.
            case accent
            /// Text and icons on `accent`.
            case accent_contrast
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

        public var colors: [Color: ThemeColor]
        /// Overrides on top of `colors` for the dark scheme.
        public var darkColors: [Color: ThemeColor]
        /// Font stacks (`"Inter", system-ui, sans-serif`).
        public var fonts: [Font: String]
        /// In rem.
        public var sizes: [Size: Double]
        public var lineHeight: Double
        /// In rem; `pill` is any large value.
        public var radii: [Radius: Double]
        /// In rem.
        public var spaces: [Space: Double]
        /// Shadow values as the target writes them (CSS `box-shadow`).
        public var shadows: [Shadow: String]
        /// In milliseconds.
        public var durations: [Duration: Int]
        /// The standard easing (CSS `transition-timing-function`).
        public var easing: String

        public init(
            colors: [Color: ThemeColor] = [:],
            darkColors: [Color: ThemeColor] = [:],
            fonts: [Font: String] = [:],
            sizes: [Size: Double] = [:],
            lineHeight: Double = 1.5,
            radii: [Radius: Double] = [:],
            spaces: [Space: Double] = [:],
            shadows: [Shadow: String] = [:],
            durations: [Duration: Int] = [:],
            easing: String = "cubic-bezier(.2, 0, 0, 1)"
        ) {
            self.colors = colors
            self.darkColors = darkColors
            self.fonts = fonts
            self.sizes = sizes
            self.lineHeight = lineHeight
            self.radii = radii
            self.spaces = spaces
            self.shadows = shadows
            self.durations = durations
            self.easing = easing
        }

        /// `overlay`'s tokens where it sets them, these elsewhere: a site
        /// theme is `standard.merging(site)`, so it sets only what differs.
        public func merging(
            _ overlay: Tokens
        ) -> Tokens {
            .init(
                colors: colors.merging(overlay.colors) { $1 },
                darkColors: darkColors.merging(overlay.darkColors) { $1 },
                fonts: fonts.merging(overlay.fonts) { $1 },
                sizes: sizes.merging(overlay.sizes) { $1 },
                lineHeight: overlay.lineHeight,
                radii: radii.merging(overlay.radii) { $1 },
                spaces: spaces.merging(overlay.spaces) { $1 },
                shadows: shadows.merging(overlay.shadows) { $1 },
                durations: durations.merging(overlay.durations) { $1 },
                easing: overlay.easing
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

        /// Neutral greys, a blue accent, system fonts: every token set.
        public static var standard: Self {
            .init(
                colors: [
                    .surface: .init(hex: 0xFFFFFF),
                    .surface_raised: .init(hex: 0xFFFFFF),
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
                ],
                lineHeight: 1.5,
                radii: [
                    .s: 0.25,
                    .m: 0.5,
                    .l: 0.75,
                    .pill: 999,
                ],
                spaces: [
                    .xs: 0.25,
                    .s: 0.5,
                    .m: 1,
                    .l: 1.5,
                    .xl: 2,
                    .xxl: 3,
                ],
                shadows: [
                    .low: "0 1px 2px rgba(15, 23, 42, .08)",
                    .medium: "0 4px 12px rgba(15, 23, 42, .10)",
                    .high: "0 12px 32px rgba(15, 23, 42, .16)",
                ],
                durations: [
                    .fast: 120,
                    .normal: 200,
                    .slow: 320,
                ],
                easing: "cubic-bezier(.2, 0, 0, 1)"
            )
        }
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
