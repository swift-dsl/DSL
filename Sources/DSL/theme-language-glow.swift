/// The language's light: soft bands of colour blurred across a ground,
/// with film grain, and the gradient large figures are filled with. A
/// page draws it from three effects (`glow` under a hero, `glow_panel` as
/// a closing panel's whole ground, `grain` over either) and one for type
/// (`figure`).
public extension Theme.Language {
    struct Glow:
        Sendable,
        Hashable,
        Codable
    {
        /// How present the light is, 0 (none: `glow` is `none`, the panel
        /// its flat `deep`, figures the flat brand) – 1.
        public var strength: Double
        /// The grain's opacity, 0 (none) – 1.
        public var grain: Double
        /// The panel's ground, and the foot of the light.
        public var deep: ThemeColor
        /// The light's cool edge.
        public var shade: ThemeColor
        /// Its brightest band.
        public var light: ThemeColor
        /// Its warm edge, and the warm end of `figure`.
        public var ember: ThemeColor

        public init(
            strength: Double = 0,
            grain: Double = 0,
            deep: ThemeColor = .init(hex: 0x1F2328),
            shade: ThemeColor = .init(hex: 0x57606A),
            light: ThemeColor = .init(hex: 0xD0D7DE),
            ember: ThemeColor = .init(hex: 0x8C959F)
        ) {
            self.strength = strength
            self.grain = grain
            self.deep = deep
            self.shade = shade
            self.light = light
            self.ember = ember
        }
    }
}

extension Theme.Language {
    /// The warm corner's opacity on the panel: text may sit on it, so a
    /// check holds the panel's text to the ground it makes.
    static let glowCorner = 0.5

    /// The light over the page: nothing where it doesn't reach, so the
    /// page's own ground shows. For under a hero's pictures and cards,
    /// not under running text (its bands pass through every lightness).
    var glowImage: String {
        let glow = palette.glow
        guard glow.strength > 0 else {
            return "none"
        }
        return Self.svg(
            Self.blur("b", 34)
                + "<g filter='url(#b)' fill='none' opacity='\(Self.number(min(1, glow.strength)))'>"
                + Self.band("M-120 800C420 740 900 650 1560 440", glow.shade, width: 120, opacity: 0.5)
                + Self.band("M-120 850C420 810 900 710 1560 520", glow.light, width: 80, opacity: 0.95)
                + Self.band("M440 806C850 770 1150 680 1560 550", glow.ember, width: 26, opacity: 0.75)
                + Self.band("M300 900C620 880 980 800 1420 640", glow.deep, width: 80, opacity: 0.85)
                + "</g>"
        )
    }

    /// The light on its own dark ground: the warm corner top left, the
    /// band low across, both clear of the middle where the text sits.
    var glowPanel: String {
        let glow = palette.glow
        guard glow.strength > 0 else {
            return "linear-gradient(\(glow.deep.hex), \(glow.deep.hex))"
        }
        return Self.svg(
            Self.blur("b", 26)
                + Self.blur("c", 90)
                + "<rect width='1440' height='800' fill='\(glow.deep.hex)'/>"
                + "<g opacity='\(Self.number(min(1, glow.strength)))'>"
                + "<g filter='url(#c)'>"
                + "<ellipse cx='260' cy='90' rx='190' ry='200' fill='\(glow.ember.hex)' opacity='\(Self.number(Self.glowCorner))'/>"
                + "<ellipse cx='1400' cy='260' rx='300' ry='380' fill='\(glow.light.hex)' opacity='0.3'/>"
                + "</g>"
                + "<g filter='url(#b)' fill='none'>"
                + Self.band("M-60 800C480 770 900 720 1420 560", glow.shade, width: 110, opacity: 0.9)
                + Self.band("M60 770C520 745 920 690 1380 545", glow.light, width: 44, opacity: 0.85)
                + Self.band("M300 740C620 715 960 650 1390 510", glow.ember, width: 18, opacity: 0.7)
                + "</g></g>"
        )
    }

    /// Text on the panel: the page's own ground where it reads on `deep`
    /// (cream on a cream page), else white.
    func glowInk(
        _ colors: [Theme.Tokens.Color: ThemeColor]
    ) -> ThemeColor {
        let page = colors[.surface] ?? ThemeColor(hex: 0xFFFFFF)
        return page.contrast(with: palette.glow.deep) >= contrast.text ? page : ThemeColor(hex: 0xFFFFFF)
    }

    /// A tile of film grain, grey, to blend over the light
    /// (`background-blend-mode: soft-light`).
    var grainImage: String {
        let grain = palette.glow.grain
        guard grain > 0 else {
            return "none"
        }
        return Self.encoded(
            "<svg xmlns='http://www.w3.org/2000/svg' width='180' height='180'>"
                + "<filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/><feColorMatrix type='saturate' values='0'/></filter>"
                + "<rect width='180' height='180' filter='url(#n)' opacity='\(Self.number(min(1, grain)))'/></svg>"
        )
    }

    /// Large figures' fill on `colors`' ground (`background-clip: text`):
    /// from the brand to the ember, both ends solved to read as marks; the
    /// flat brand without a glow.
    func figure(
        _ colors: [Theme.Tokens.Color: ThemeColor]
    ) -> String {
        let brand = colors[.brand] ?? palette.brand
        guard palette.glow.strength > 0 else {
            return "linear-gradient(\(brand.hex), \(brand.hex))"
        }
        return "linear-gradient(100deg, \(brand.hex) 10%, \(figureEnd(colors).hex) 90%)"
    }

    /// The figure gradient's warm end: the ember, solved on the ground.
    func figureEnd(
        _ colors: [Theme.Tokens.Color: ThemeColor]
    ) -> ThemeColor {
        let grounds = [Theme.Tokens.Color.surface, .surface_soft, .surface_raised].compactMap { colors[$0] }
        let dark = grounds.first.map(Self.isDark) ?? false
        return Self.solve(palette.glow.ember, against: grounds, target: contrast.ui, direction: dark ? 1 : -1)
    }

    private static func blur(
        _ id: String,
        _ deviation: Int
    ) -> String {
        "<filter id='\(id)' filterUnits='userSpaceOnUse' x='-400' y='-400' width='2240' height='1600'><feGaussianBlur stdDeviation='\(deviation)'/></filter>"
    }

    private static func band(
        _ path: String,
        _ color: ThemeColor,
        width: Int,
        opacity: Double
    ) -> String {
        "<path d='\(path)' stroke='\(color.hex)' stroke-width='\(width)' opacity='\(number(opacity))'/>"
    }

    /// Drawn on 1440 × 800 and stretched to its box.
    private static func svg(
        _ content: String
    ) -> String {
        encoded("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1440 800' preserveAspectRatio='none'>" + content + "</svg>")
    }

    /// `url("data:image/svg+xml,…")`, with what a URL may not hold escaped.
    private static func encoded(
        _ svg: String
    ) -> String {
        var text = ""
        for character in svg {
            switch character {
            case "%": text += "%25"
            case "<": text += "%3C"
            case ">": text += "%3E"
            case "#": text += "%23"
            default: text.append(character)
            }
        }
        return "url(\"data:image/svg+xml,\(text)\")"
    }
}
