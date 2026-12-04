#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// A colour in OKLCH: perceptual lightness (0–1), chroma (0 – about 0.37)
/// and hue (degrees). Lightness steps in OKLCH look even, so neutral ramps
/// and contrast searches move along it.
public struct OKLCH:
    Sendable,
    Hashable,
    Codable
{
    public var lightness: Double
    public var chroma: Double
    public var hue: Double

    public init(
        lightness: Double,
        chroma: Double,
        hue: Double
    ) {
        self.lightness = lightness
        self.chroma = chroma
        self.hue = hue
    }
}

public extension ThemeColor {
    /// The colour at `oklch`, its chroma reduced (lightness and hue kept)
    /// until it fits sRGB.
    init(
        _ oklch: OKLCH
    ) {
        let channels = ColorSpace.mapped(oklch)
        self.init(
            red: ColorSpace.byte(channels.0),
            green: ColorSpace.byte(channels.1),
            blue: ColorSpace.byte(channels.2)
        )
    }

    var oklch: OKLCH {
        ColorSpace.oklch(
            red: Double(red) / 255,
            green: Double(green) / 255,
            blue: Double(blue) / 255
        )
    }

    /// WCAG 2 relative luminance.
    var luminance: Double {
        let r = ColorSpace.linear(Double(red) / 255)
        let g = ColorSpace.linear(Double(green) / 255)
        let b = ColorSpace.linear(Double(blue) / 255)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    /// WCAG 2 contrast ratio, 1–21.
    func contrast(
        with other: ThemeColor
    ) -> Double {
        let a = luminance
        let b = other.luminance
        return (Swift.max(a, b) + 0.05) / (Swift.min(a, b) + 0.05)
    }

    /// `self` drawn at `opacity` over `ground`, per sRGB channel (how a
    /// browser composites).
    func over(
        _ ground: ThemeColor,
        opacity: Double
    ) -> ThemeColor {
        func mix(_ top: UInt8, _ bottom: UInt8) -> UInt8 {
            ColorSpace.byte((Double(top) * opacity + Double(bottom) * (1 - opacity)) / 255)
        }

        return .init(
            red: mix(red, ground.red),
            green: mix(green, ground.green),
            blue: mix(blue, ground.blue)
        )
    }
}

/// OKLab ↔ sRGB (Björn Ottosson's matrices). The design page runs the same
/// arithmetic in its script; keep the two in step.
enum ColorSpace {
    static func linear(
        _ value: Double
    ) -> Double {
        value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }

    static func gamma(
        _ value: Double
    ) -> Double {
        value <= 0.0031308 ? 12.92 * value : 1.055 * pow(value, 1 / 2.4) - 0.055
    }

    static func byte(
        _ value: Double
    ) -> UInt8 {
        UInt8((Swift.min(1, Swift.max(0, value)) * 255).rounded())
    }

    /// Plain multiplication, so the page's script gets the same bits.
    static func cube(
        _ value: Double
    ) -> Double {
        value * value * value
    }

    /// Gamma-encoded sRGB, unclamped.
    static func rgb(
        _ color: OKLCH
    ) -> (Double, Double, Double) {
        let angle = color.hue * .pi / 180
        let a = color.chroma * cos(angle)
        let b = color.chroma * sin(angle)
        let L = color.lightness

        let l = cube(L + 0.3963377774 * a + 0.2158037573 * b)
        let m = cube(L - 0.1055613458 * a - 0.0638541728 * b)
        let s = cube(L - 0.0894841775 * a - 1.2914855480 * b)

        return (
            gamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
            gamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
            gamma(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)
        )
    }

    static func inGamut(
        _ channels: (Double, Double, Double)
    ) -> Bool {
        [channels.0, channels.1, channels.2].allSatisfy { $0 >= -1e-4 && $0 <= 1 + 1e-4 }
    }

    /// `rgb(color)`, with chroma bisected down until it fits.
    static func mapped(
        _ color: OKLCH
    ) -> (Double, Double, Double) {
        let direct = rgb(color)
        guard !inGamut(direct) else {
            return direct
        }

        var low = 0.0
        var high = color.chroma
        for _ in 0..<24 {
            let middle = (low + high) / 2
            if inGamut(rgb(.init(lightness: color.lightness, chroma: middle, hue: color.hue))) {
                low = middle
            } else {
                high = middle
            }
        }

        return rgb(.init(lightness: color.lightness, chroma: low, hue: color.hue))
    }

    static func oklch(
        red: Double,
        green: Double,
        blue: Double
    ) -> OKLCH {
        let r = linear(red)
        let g = linear(green)
        let b = linear(blue)

        let l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
        let m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
        let s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)

        let L = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
        let A = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
        let B = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s

        let hue = (atan2(B, A) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)

        return .init(
            lightness: L,
            chroma: (A * A + B * B).squareRoot(),
            hue: hue
        )
    }
}
