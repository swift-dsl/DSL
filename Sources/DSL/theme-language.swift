/// A design language: the few intentions a theme is made of (neutral hue,
/// brand and accent colours, contrast targets, a type ratio, a spacing
/// unit, a base radius and how it nests, how layers lift, how strongly
/// states show, what may be see-through, how fast things move). Every
/// interface token is computed from it (`tokens()`), and `checks()` says
/// whether the result holds up (contrast in both schemes, a sound type
/// scale). Nothing in it is a final colour: text colours are solved
/// against the surfaces they sit on.
///
/// Written as a literal it is the exchange format of the design page
/// (design.lan): every initializer has defaults, so a literal may leave
/// out what it doesn't change, and labels keep declaration order.
public extension Theme {
    struct Language:
        Sendable,
        Hashable,
        Codable
    {
        public var name: String
        public var palette: Palette
        public var contrast: Contrast
        public var typography: Typography
        public var spacing: Spacing
        public var shape: Shape
        public var layering: Layering
        public var states: States
        public var transparency: Transparency
        public var motion: Motion

        public init(
            name: String = "Standard",
            palette: Palette = .init(),
            contrast: Contrast = .init(),
            typography: Typography = .init(),
            spacing: Spacing = .init(),
            shape: Shape = .init(),
            layering: Layering = .init(),
            states: States = .init(),
            transparency: Transparency = .init(),
            motion: Motion = .init()
        ) {
            self.name = name
            self.palette = palette
            self.contrast = contrast
            self.typography = typography
            self.spacing = spacing
            self.shape = shape
            self.layering = layering
            self.states = states
            self.transparency = transparency
            self.motion = motion
        }

        /// Every default: a neutral grey-blue language on system fonts.
        public static var standard: Self {
            .init()
        }
    }
}

public extension Theme.Language {
    /// A range: the narrow and the wide end.
    struct Span:
        Sendable,
        Hashable,
        Codable
    {
        public var min: Double
        public var max: Double

        public init(
            min: Double,
            max: Double
        ) {
            self.min = min
            self.max = max
        }
    }

    /// One value per colour scheme.
    struct Pair:
        Sendable,
        Hashable,
        Codable
    {
        public var light: Double
        public var dark: Double

        public init(
            light: Double,
            dark: Double
        ) {
            self.light = light
            self.dark = dark
        }

        public subscript(
            scheme: Theme.Scheme
        ) -> Double {
            scheme == .light ? light : dark
        }
    }

    // MARK: colour

    struct Palette:
        Sendable,
        Hashable,
        Codable
    {
        /// Every surface, border and text colour is this hue and chroma
        /// at a computed lightness.
        public var neutral: Neutral
        /// Identity: bands, eyebrows, the mark. Lightened in dark mode
        /// until it reads.
        public var brand: ThemeColor
        /// Action. Kept as is for marks (`accent_mark`), darkened (light)
        /// or lightened (dark) for text and filled buttons until it reads
        /// on every surface.
        public var accent: ThemeColor
        /// The focus ring's starting colour (light scheme); dark mode
        /// starts from the accent.
        public var focus: ThemeColor
        public var status: Status

        public init(
            neutral: Neutral = .init(),
            brand: ThemeColor = .init(hex: 0x1F2328),
            accent: ThemeColor = .init(hex: 0x0969DA),
            focus: ThemeColor = .init(hex: 0x0969DA),
            status: Status = .init()
        ) {
            self.neutral = neutral
            self.brand = brand
            self.accent = accent
            self.focus = focus
            self.status = status
        }
    }

    struct Neutral:
        Sendable,
        Hashable,
        Codable
    {
        /// Degrees.
        public var hue: Double
        /// 0 is pure grey; 0.01–0.03 tints.
        public var chroma: Double

        public init(
            hue: Double = 250,
            chroma: Double = 0.01
        ) {
            self.hue = hue
            self.chroma = chroma
        }
    }

    /// Hues of the status colours, at one chroma; lightness is solved.
    struct Status:
        Sendable,
        Hashable,
        Codable
    {
        public var success: Double
        public var warning: Double
        public var danger: Double
        public var info: Double
        public var chroma: Double

        public init(
            success: Double = 150,
            warning: Double = 75,
            danger: Double = 27,
            info: Double = 250,
            chroma: Double = 0.15
        ) {
            self.success = success
            self.warning = warning
            self.danger = danger
            self.info = info
            self.chroma = chroma
        }
    }

    /// WCAG contrast targets: text (and filled controls with text), and
    /// marks without text (focus rings, borders that mean something).
    struct Contrast:
        Sendable,
        Hashable,
        Codable
    {
        public var text: Double
        public var ui: Double

        public init(
            text: Double = 4.5,
            ui: Double = 3
        ) {
            self.text = text
            self.ui = ui
        }
    }

    // MARK: type

    struct Typography:
        Sendable,
        Hashable,
        Codable
    {
        public var families: Families
        /// Body size in px at the narrow and wide viewport.
        public var base: Span
        /// The step ratio at the narrow and wide viewport (narrow is
        /// usually smaller: headings grow more than body text). Steps below
        /// body use `max` at both ends.
        public var ratio: Span
        /// Viewport widths in px between which sizes grow.
        public var viewport: Span
        public var lineHeight: LineHeight

        public init(
            families: Families = .init(),
            base: Span = .init(min: 16, max: 17),
            ratio: Span = .init(min: 1.144, max: 1.2),
            viewport: Span = .init(min: 360, max: 1280),
            lineHeight: LineHeight = .init()
        ) {
            self.families = families
            self.base = base
            self.ratio = ratio
            self.viewport = viewport
            self.lineHeight = lineHeight
        }
    }

    /// Family names; the fallback stack is added (a generic name such as
    /// `system-ui` or `ui-serif` is used as is).
    struct Families:
        Sendable,
        Hashable,
        Codable
    {
        public var body: String
        public var heading: String
        public var mono: String

        public init(
            body: String = "system-ui",
            heading: String = "system-ui",
            mono: String = "ui-monospace"
        ) {
            self.body = body
            self.heading = heading
            self.mono = mono
        }
    }

    /// `body` for reading sizes, tightening by `tightening` per step above
    /// body, never below `minimum`.
    struct LineHeight:
        Sendable,
        Hashable,
        Codable
    {
        public var body: Double
        public var tightening: Double
        public var minimum: Double

        public init(
            body: Double = 1.55,
            tightening: Double = 0.09,
            minimum: Double = 1.1
        ) {
            self.body = body
            self.tightening = tightening
            self.minimum = minimum
        }
    }

    // MARK: space and shape

    /// Steps are `unit × density × [1, 2, 4, 6, 8, 12, 16]` px.
    struct Spacing:
        Sendable,
        Hashable,
        Codable
    {
        public var unit: Double
        public var density: Double

        public init(
            unit: Double = 4,
            density: Double = 1
        ) {
            self.unit = unit
            self.density = density
        }
    }

    struct Shape:
        Sendable,
        Hashable,
        Codable
    {
        public enum Nesting:
            String,
            Sendable,
            Hashable,
            Codable,
            CaseIterable
        {
            /// Inner radius = outer radius − padding: parallel curves.
            case concentric
            /// Every box its own radius, whatever it sits in.
            case uniform
        }

        /// The base radius (px): `m`. `s` is half, `l` is 1.6×, buttons
        /// and chips are pills.
        public var radius: Double
        public var nesting: Nesting

        public init(
            radius: Double = 8,
            nesting: Nesting = .concentric
        ) {
            self.radius = radius
            self.nesting = nesting
        }
    }

    // MARK: layers

    /// Surfaces are the page's lightness moved in steps: sunken below,
    /// raised and overlay above (in light mode raised sits near white and
    /// lifts with a shadow; in dark mode it lifts by being lighter).
    struct Layering:
        Sendable,
        Hashable,
        Codable
    {
        /// The page's OKLCH lightness.
        public var page: Pair
        /// One lightness step between layers.
        public var step: Pair
        /// Shadow strength, 0 (flat) – 2.
        public var shadow: Double

        public init(
            page: Pair = .init(light: 0.985, dark: 0.18),
            step: Pair = .init(light: 0.02, dark: 0.036),
            shadow: Double = 1
        ) {
            self.page = page
            self.step = step
            self.shadow = shadow
        }
    }

    // MARK: feedback

    struct States:
        Sendable,
        Hashable,
        Codable
    {
        public var hover: Double
        public var pressed: Double
        public var disabled: Double
        public var focus: Focus

        public init(
            hover: Double = 0.08,
            pressed: Double = 0.14,
            disabled: Double = 0.42,
            focus: Focus = .init()
        ) {
            self.hover = hover
            self.pressed = pressed
            self.disabled = disabled
            self.focus = focus
        }
    }

    /// The focus ring in px.
    struct Focus:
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

    struct Transparency:
        Sendable,
        Hashable,
        Codable
    {
        public var glass: Glass
        /// Dimming behind dialogs, 0–1.
        public var scrim: Double

        public init(
            glass: Glass = .init(),
            scrim: Double = 0.5
        ) {
            self.glass = glass
            self.scrim = scrim
        }
    }

    /// Raised surface over content: opacity 0–1, backdrop blur in px.
    struct Glass:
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

    // MARK: motion

    struct Motion:
        Sendable,
        Hashable,
        Codable
    {
        /// Milliseconds.
        public var fast: Int
        public var normal: Int
        public var slow: Int
        public var easing: Easing

        public init(
            fast: Int = 120,
            normal: Int = 200,
            slow: Int = 320,
            easing: Easing = .init(0.2, 0, 0, 1)
        ) {
            self.fast = fast
            self.normal = normal
            self.slow = slow
            self.easing = easing
        }
    }

    /// A cubic Bézier timing function.
    struct Easing:
        Sendable,
        Hashable,
        Codable
    {
        public var x1: Double
        public var y1: Double
        public var x2: Double
        public var y2: Double

        public init(
            _ x1: Double,
            _ y1: Double,
            _ x2: Double,
            _ y2: Double
        ) {
            self.x1 = x1
            self.y1 = y1
            self.x2 = x2
            self.y2 = y2
        }
    }
}
