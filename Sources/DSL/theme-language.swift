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
        public var layout: Layout
        /// How sections divide: gaps, seams and band tones.
        public var sections: Sections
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
            layout: Layout = .init(),
            sections: Sections = .init(),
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
            self.layout = layout
            self.sections = sections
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
    /// How wide content gets, and the margin beside it: the page's frame,
    /// shared by every section, header and footer so their edges line up.
    struct Layout:
        Sendable,
        Hashable,
        Codable
    {
        /// The widest content, px.
        public var width: Double
        public var gutter: Gutter

        public init(
            width: Double = 1240,
            gutter: Gutter = .init()
        ) {
            self.width = width
            self.gutter = gutter
        }
    }

    /// The side margin: `viewport` percent of the window's width, kept
    /// between `min` and `max` px (`clamp(12px, 2.4vw, 32px)`).
    struct Gutter:
        Sendable,
        Hashable,
        Codable
    {
        public var min: Double
        public var viewport: Double
        public var max: Double

        public init(
            min: Double = 12,
            viewport: Double = 2.4,
            max: Double = 32
        ) {
            self.min = min
            self.viewport = viewport
            self.max = max
        }

        /// The margin at a window `width` px wide.
        public func at(
            _ width: Double
        ) -> Double {
            Swift.min(max, Swift.max(min, width * viewport / 100))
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
        /// starts from the accent. A `.twoTone` ring keeps it as is.
        public var focus: ThemeColor
        public var status: Status
        /// Colours that carry meaning in figures (added and removed,
        /// appetitive and aversive, one series per hue): not alerts, so
        /// tuning `danger` never changes what a chart says.
        public var data: DataColors
        /// The text colour to start from when `text` is `.ink`: a navy ink
        /// on a warm page, rather than the neutral's own near-black.
        public var ink: ThemeColor
        /// Where text takes its hue: the neutral (surfaces and text one
        /// family) or `ink` (text its own colour).
        public var text: TextSource
        /// What a primary button is filled with.
        public var action: Action
        /// `brand_soft`'s chroma as a share of the brand's: the tinted fill
        /// behind guarantees, check marks, selected rows.
        public var tint: Double
        /// Bands of light under heroes and closing panels, their grain, and
        /// the gradient large figures take.
        public var glow: Glow

        public init(
            neutral: Neutral = .init(),
            brand: ThemeColor = .init(hex: 0x1F2328),
            accent: ThemeColor = .init(hex: 0x0969DA),
            focus: ThemeColor = .init(hex: 0x0969DA),
            status: Status = .init(),
            data: DataColors = .init(),
            ink: ThemeColor = .init(hex: 0x1F2328),
            text: TextSource = .neutral,
            action: Action = .accent,
            tint: Double = 0.12,
            glow: Glow = .init()
        ) {
            self.neutral = neutral
            self.brand = brand
            self.accent = accent
            self.focus = focus
            self.status = status
            self.data = data
            self.ink = ink
            self.text = text
            self.action = action
            self.tint = tint
            self.glow = glow
        }
    }

    enum TextSource:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        /// The neutral's hue, near black (light) or near white (dark).
        case neutral
        /// `ink`, kept where it reads; muted text in its hue.
        case ink
    }

    /// The primary action's fill, and what it turns to on hover.
    enum Action:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        /// The accent (solved to read), a little darker on hover.
        case accent
        /// The brand, turning to the text colour on hover.
        case brand
        /// The text colour (a dark button on a light page), turning to the
        /// brand on hover.
        case ink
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

    /// Hues of the figures' colours, at one chroma; lightness is solved
    /// per scheme and tone like the status colours. `positive` and
    /// `negative` are a diverging pair (`data_neutral` sits between them);
    /// `series` are the categorical hues, `data_1` onward.
    struct DataColors:
        Sendable,
        Hashable,
        Codable
    {
        public var positive: Double
        public var negative: Double
        public var series: [Double]
        public var chroma: Double

        public init(
            positive: Double = 155,
            negative: Double = 25,
            series: [Double] = [250, 155, 70, 320, 200],
            chroma: Double = 0.13
        ) {
            self.positive = positive
            self.negative = negative
            self.series = series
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
        public var weights: Weights
        /// Letter-spacing in em: headings tighten (negative) as they grow,
        /// labels open up.
        public var tracking: Tracking
        /// The small label above headings, on terms and crumbs.
        public var label: Label
        /// The display step in px at the two viewport ends; 0 at both ends
        /// takes the ratio's fourth step above body like every other step.
        public var display: Span
        /// Headings upright or italic (an editorial serif).
        public var headingStyle: FontStyle
        /// The reading width of running text, in characters.
        public var measure: Double
        /// The text roles, loudest first: what a page names instead of a size.
        public var roles: Roles

        public init(
            families: Families = .init(),
            base: Span = .init(min: 16, max: 17),
            ratio: Span = .init(min: 1.144, max: 1.2),
            viewport: Span = .init(min: 360, max: 1280),
            lineHeight: LineHeight = .init(),
            weights: Weights = .init(),
            tracking: Tracking = .init(),
            label: Label = .init(),
            display: Span = .init(min: 0, max: 0),
            headingStyle: FontStyle = .normal,
            measure: Double = 66,
            roles: Roles = .init()
        ) {
            self.families = families
            self.base = base
            self.ratio = ratio
            self.viewport = viewport
            self.lineHeight = lineHeight
            self.weights = weights
            self.tracking = tracking
            self.label = label
            self.display = display
            self.headingStyle = headingStyle
            self.measure = measure
            self.roles = roles
        }

        /// Whether `display` is set (else the ratio decides).
        public var hasDisplay: Bool {
            display.min > 0 && display.max > 0
        }
    }

    struct Weights:
        Sendable,
        Hashable,
        Codable
    {
        public var body: Int
        /// Bold within text, buttons, prices.
        public var strong: Int
        public var heading: Int
        public var label: Int

        public init(
            body: Int = 400,
            strong: Int = 600,
            heading: Int = 700,
            label: Int = 600
        ) {
            self.body = body
            self.strong = strong
            self.heading = heading
            self.label = label
        }
    }

    /// Letter-spacing in em. Heading steps run from `heading` (the step
    /// above body) to `display` (the display step); body and below are 0.
    struct Tracking:
        Sendable,
        Hashable,
        Codable
    {
        public var heading: Double
        public var display: Double
        public var label: Double

        public init(
            heading: Double = 0,
            display: Double = 0,
            label: Double = 0
        ) {
            self.heading = heading
            self.display = display
            self.label = label
        }
    }

    struct Label:
        Sendable,
        Hashable,
        Codable
    {
        public var size: LabelSize
        public var textCase: TextCase
        /// Which of the language's families labels are set in.
        public var family: LabelFamily

        public init(
            size: LabelSize = .xs,
            textCase: TextCase = .uppercase,
            family: LabelFamily = .body
        ) {
            self.size = size
            self.textCase = textCase
            self.family = family
        }
    }

    enum LabelFamily:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        case body
        case heading
        /// Typewritten labels over a sans page.
        case mono
    }

    /// The type steps a label may take.
    enum LabelSize:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        case xs
        case s
        case m
    }

    enum TextCase:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        case uppercase
        case none
    }

    enum FontStyle:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        case normal
        case italic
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

    /// Steps are `unit × density × [1, 2, 4, 6, 8, 12, 16]` px, times
    /// `fluid.min` at the narrow viewport and `fluid.max` at the wide one
    /// (1 and 1: fixed).
    struct Spacing:
        Sendable,
        Hashable,
        Codable
    {
        public var unit: Double
        public var density: Double
        public var fluid: Span

        public init(
            unit: Double = 4,
            density: Double = 1,
            fluid: Span = .init(min: 1, max: 1)
        ) {
            self.unit = unit
            self.density = density
            self.fluid = fluid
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

        /// Buttons, chips and segmented controls: fully round, or the
        /// base radius like every other box (an editorial, square look).
        public enum Controls:
            String,
            Sendable,
            Hashable,
            Codable,
            CaseIterable
        {
            case pill
            case box
        }

        /// The base radius (px): `m`. `s` is half, `l` is 1.6×; `pill` is
        /// for controls.
        public var radius: Double
        public var nesting: Nesting
        public var controls: Controls

        public init(
            radius: Double = 8,
            nesting: Nesting = .concentric,
            controls: Controls = .pill
        ) {
            self.radius = radius
            self.nesting = nesting
            self.controls = controls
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
        /// Light-mode shadows in the neutral's hue, or the text's (navy
        /// shadows under white cards on a warm page).
        public var shadowTint: ShadowTint

        public init(
            page: Pair = .init(light: 0.985, dark: 0.18),
            step: Pair = .init(light: 0.02, dark: 0.036),
            shadow: Double = 1,
            shadowTint: ShadowTint = .neutral
        ) {
            self.page = page
            self.step = step
            self.shadow = shadow
            self.shadowTint = shadowTint
        }
    }

    enum ShadowTint:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        case neutral
        case text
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
        /// The ring around a selected control (a slider's thumb, an input
        /// being typed in): the brand at `opacity`, `width` px wide.
        public var selection: Selection

        public init(
            hover: Double = 0.08,
            pressed: Double = 0.14,
            disabled: Double = 0.42,
            focus: Focus = .init(),
            selection: Selection = .init()
        ) {
            self.hover = hover
            self.pressed = pressed
            self.disabled = disabled
            self.focus = focus
            self.selection = selection
        }
    }

    /// The focus ring in px. `.ring` is one colour, solved to read on every
    /// surface; `.twoTone` keeps the focus colour as chosen (a bright
    /// yellow) and closes it with a band of the text colour, which carries
    /// the contrast.
    struct Focus:
        Sendable,
        Hashable,
        Codable
    {
        public var width: Double
        public var offset: Double
        public var style: FocusStyle

        public init(
            width: Double = 2,
            offset: Double = 2,
            style: FocusStyle = .ring
        ) {
            self.width = width
            self.offset = offset
            self.style = style
        }
    }

    enum FocusStyle:
        String,
        Sendable,
        Hashable,
        Codable,
        CaseIterable
    {
        case ring
        case twoTone
    }

    struct Selection:
        Sendable,
        Hashable,
        Codable
    {
        public var width: Double
        public var opacity: Double

        public init(
            width: Double = 4,
            opacity: Double = 0.14
        ) {
            self.width = width
            self.opacity = opacity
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
        /// The text colour's gradient over photographs that carry text.
        public var photo: Photo

        public init(
            glass: Glass = .init(),
            scrim: Double = 0.5,
            photo: Photo = .init()
        ) {
            self.glass = glass
            self.scrim = scrim
            self.photo = photo
        }
    }

    /// Opacity at the top edge and at 42% height; clear from 62% down.
    struct Photo:
        Sendable,
        Hashable,
        Codable
    {
        public var top: Double
        public var middle: Double

        public init(
            top: Double = 0.6,
            middle: Double = 0.18
        ) {
            self.top = top
            self.middle = middle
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

public extension Theme.Language.Palette {
    /// Languages written before `data` or `glow` existed decode with their
    /// defaults.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let defaults = Self()
        self.init(
            neutral: try container.decodeIfPresent(Theme.Language.Neutral.self, forKey: .neutral) ?? defaults.neutral,
            brand: try container.decodeIfPresent(ThemeColor.self, forKey: .brand) ?? defaults.brand,
            accent: try container.decodeIfPresent(ThemeColor.self, forKey: .accent) ?? defaults.accent,
            focus: try container.decodeIfPresent(ThemeColor.self, forKey: .focus) ?? defaults.focus,
            status: try container.decodeIfPresent(Theme.Language.Status.self, forKey: .status) ?? defaults.status,
            data: try container.decodeIfPresent(Theme.Language.DataColors.self, forKey: .data) ?? defaults.data,
            ink: try container.decodeIfPresent(ThemeColor.self, forKey: .ink) ?? defaults.ink,
            text: try container.decodeIfPresent(Theme.Language.TextSource.self, forKey: .text) ?? defaults.text,
            action: try container.decodeIfPresent(Theme.Language.Action.self, forKey: .action) ?? defaults.action,
            tint: try container.decodeIfPresent(Double.self, forKey: .tint) ?? defaults.tint,
            glow: try container.decodeIfPresent(Theme.Language.Glow.self, forKey: .glow) ?? defaults.glow
        )
    }
}

public extension Theme.Language.Label {
    /// Languages written before `family` existed decode with the body's.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            size: try container.decode(Theme.Language.LabelSize.self, forKey: .size),
            textCase: try container.decode(Theme.Language.TextCase.self, forKey: .textCase),
            family: try container.decodeIfPresent(Theme.Language.LabelFamily.self, forKey: .family) ?? .body
        )
    }
}
