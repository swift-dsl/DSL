/// `Theme.Language` → `Theme.Tokens`. The design page (design.lan) runs the
/// same rules in its script to preview edits live, and checks on load that
/// its colours match these for every built-in candidate: change a rule here
/// and there together.
public extension Theme.Language {
    /// Every interface token, computed.
    func tokens() -> Theme.Tokens {
        let k = palette.neutral.chroma
        let h = palette.neutral.hue
        let strength = max(0, layering.shadow)
        let tint = Self.number(k * 2)

        func alpha(_ value: Double) -> String {
            Self.number(min(1, value * strength))
        }

        return Theme.Tokens(
            colors: colors(.light),
            darkColors: colors(.dark),
            fonts: [
                .body: Self.stack(typography.families.body, mono: false),
                .heading: Self.stack(typography.families.heading, mono: false),
                .mono: Self.stack(typography.families.mono, mono: true),
            ],
            sizes: Dictionary(
                uniqueKeysWithValues: Self.steps.map { size, step in
                    (size, fluid(step))
                }
            ),
            lineHeight: typography.lineHeight.body,
            lineHeights: Dictionary(
                uniqueKeysWithValues: Self.steps.map { size, step in
                    (size, lineHeight(step))
                }
            ),
            viewport: .init(
                minimum: typography.viewport.min,
                maximum: typography.viewport.max
            ),
            radii: [
                .s: Self.rem((shape.radius * 0.5).rounded()),
                .m: Self.rem(shape.radius),
                .l: Self.rem((shape.radius * 1.6).rounded()),
                .pill: 999,
            ],
            radiusNesting: shape.nesting == .concentric ? 1 : 0,
            spaces: Dictionary(
                uniqueKeysWithValues: Self.spaceSteps.map { space, multiple in
                    (space, Self.rem(spacing.unit * spacing.density * multiple))
                }
            ),
            shadows: [
                .low: "0 1px 2px oklch(0.25 \(tint) \(Self.number(h)) / \(alpha(0.08)))",
                .medium: "0 4px 12px oklch(0.25 \(tint) \(Self.number(h)) / \(alpha(0.1)))",
                .high: "0 16px 40px oklch(0.2 \(tint) \(Self.number(h)) / \(alpha(0.16)))",
            ],
            darkShadows: [
                .low: "0 1px 2px oklch(0 0 0 / \(alpha(0.4)))",
                .medium: "0 4px 14px oklch(0 0 0 / \(alpha(0.45))), inset 0 1px 0 oklch(1 0 0 / 0.04)",
                .high: "0 18px 48px oklch(0 0 0 / \(alpha(0.55))), inset 0 1px 0 oklch(1 0 0 / 0.05)",
            ],
            durations: [
                .fast: motion.fast,
                .normal: motion.normal,
                .slow: motion.slow,
            ],
            easing: "cubic-bezier("
                + [motion.easing.x1, motion.easing.y1, motion.easing.x2, motion.easing.y2]
                .map(Self.number)
                .joined(separator: ", ")
                + ")",
            states: [
                .hover: states.hover,
                .pressed: states.pressed,
                .disabled: states.disabled,
            ],
            focusRing: .init(
                width: states.focus.width,
                offset: states.focus.offset
            ),
            layers: Theme.Tokens.standard.layers,
            glass: .init(
                opacity: transparency.glass.opacity,
                blur: transparency.glass.blur
            ),
            scrim: transparency.scrim
        )
    }

    /// The colour roles in `scheme`.
    func colors(
        _ scheme: Theme.Scheme
    ) -> [Theme.Tokens.Color: ThemeColor] {
        let k = palette.neutral.chroma
        let h = palette.neutral.hue
        let page = layering.page[scheme]
        let step = layering.step[scheme]
        let target = contrast.text
        let ui = contrast.ui
        let white = ThemeColor(hex: 0xFFFFFF)

        func neutral(_ lightness: Double, _ factor: Double) -> ThemeColor {
            ThemeColor(
                OKLCH(
                    lightness: min(1, max(0, lightness)),
                    chroma: k * factor,
                    hue: h
                )
            )
        }

        func status(_ hue: Double) -> OKLCH {
            OKLCH(lightness: 0.64, chroma: palette.status.chroma, hue: hue)
        }

        var colors: [Theme.Tokens.Color: ThemeColor] = [:]

        switch scheme {
        case .light:
            let surface = neutral(page, 1)
            let soft = neutral(page - step, 1.25)
            let raised = neutral(min(0.998, page + step), 0.35)
            let text = neutral(0.205, 2.4)
            let grounds = [surface, soft, raised]
            let accent = Self.solve(palette.accent, against: grounds + [white], target: target, direction: -1)

            colors = [
                .surface: surface,
                .surface_soft: soft,
                .surface_raised: raised,
                .surface_overlay: neutral(min(1, page + 1.25 * step), 0.25),
                .surface_strong: neutral(page - 3 * step, 1.6),
                .border: neutral(page - 5 * step, 1.6),
                .border_subtle: neutral(page - 2.5 * step, 1.3),
                .text: text,
                .text_muted: Self.solve(neutral(0.66, 2.2), against: grounds, target: target, direction: -1),
                .brand: palette.brand,
                .brand_contrast: Self.readable(on: palette.brand, choices: [white, text]),
                .accent: accent,
                .accent_contrast: Self.readable(on: accent, choices: [white, text]),
                .accent_mark: Self.solve(palette.accent, against: [surface], target: ui, direction: -1),
                .link: accent,
                .focus: Self.solve(palette.focus, against: grounds, target: ui, direction: -1),
                .success: Self.solve(status(palette.status.success), against: grounds, target: target, direction: -1),
                .warning: Self.solve(status(palette.status.warning), against: grounds, target: target, direction: -1),
                .danger: Self.solve(status(palette.status.danger), against: grounds, target: target, direction: -1),
                .info: Self.solve(status(palette.status.info), against: grounds, target: target, direction: -1),
            ]

        case .dark:
            let surface = neutral(page, 1.4)
            let soft = neutral(page - 0.65 * step, 1.4)
            let raised = neutral(page + step, 1.4)
            let overlay = neutral(page + 2 * step, 1.4)
            let grounds = [surface, soft, raised, overlay]
            let accent = Self.solve(palette.accent, against: grounds, target: target, direction: 1)
            let brand = Self.solve(palette.brand, against: [surface, raised], target: target, direction: 1)

            colors = [
                .surface: surface,
                .surface_soft: soft,
                .surface_raised: raised,
                .surface_overlay: overlay,
                .surface_strong: neutral(page + 4 * step, 1.5),
                .border: neutral(page + 5 * step, 1.5),
                .border_subtle: neutral(page + 2.75 * step, 1.4),
                .text: neutral(0.955, 0.8),
                .text_muted: Self.solve(neutral(0.6, 1.8), against: grounds, target: target, direction: 1),
                .brand: brand,
                .brand_contrast: Self.readable(on: brand, choices: [white, soft]),
                .accent: accent,
                .accent_contrast: Self.readable(on: accent, choices: [white, soft]),
                .accent_mark: accent,
                .link: accent,
                .focus: Self.solve(palette.accent, against: [surface, raised, overlay], target: ui, direction: 1),
                .success: Self.solve(status(palette.status.success), against: grounds, target: target, direction: 1),
                .warning: Self.solve(status(palette.status.warning), against: grounds, target: target, direction: 1),
                .danger: Self.solve(status(palette.status.danger), against: grounds, target: target, direction: 1),
                .info: Self.solve(status(palette.status.info), against: grounds, target: target, direction: 1),
            ]
        }

        return colors
    }

    /// The type step's size: px from base and ratio, at both viewport ends.
    /// Steps below body use the wide ratio at both ends, so small text
    /// grows with the base and never shrinks as the screen widens.
    func fluid(
        _ step: Int
    ) -> Theme.Tokens.Fluid {
        let narrow = step < 0 ? typography.ratio.max : typography.ratio.min

        return .init(
            minimum: Self.rem(typography.base.min * Self.power(narrow, step)),
            maximum: Self.rem(typography.base.max * Self.power(typography.ratio.max, step))
        )
    }

    func lineHeight(
        _ step: Int
    ) -> Double {
        let rule = typography.lineHeight
        guard step > 0 else {
            return rule.body
        }
        return Self.rounded(max(rule.minimum, rule.body - rule.tightening * (Double(step) + 0.5)))
    }
}

extension Theme.Language {
    /// Size → step from body (`m` = 0).
    static let steps: [(Theme.Tokens.Size, Int)] = [
        (.xs, -2), (.s, -1), (.m, 0), (.l, 1), (.xl, 2), (.xxl, 3), (.display, 4),
    ]

    /// Space → multiple of the unit.
    static let spaceSteps: [(Theme.Tokens.Space, Double)] = [
        (.xs, 1), (.s, 2), (.m, 4), (.l, 6), (.xl, 8), (.xxl, 12), (.section, 16),
    ]

    /// Move lightness (`direction` −1 darker, +1 lighter) in 0.004 steps,
    /// keeping hue and the starting chroma, until the colour reaches
    /// `target` against every colour in `against`. The start itself is
    /// tried first, so a colour that already reads is kept exactly.
    static func solve(
        _ start: ThemeColor,
        against: [ThemeColor],
        target: Double,
        direction: Double
    ) -> ThemeColor {
        solve(start, from: start.oklch, against: against, target: target, direction: direction)
    }

    static func solve(
        _ start: OKLCH,
        against: [ThemeColor],
        target: Double,
        direction: Double
    ) -> ThemeColor {
        solve(ThemeColor(start), from: start, against: against, target: target, direction: direction)
    }

    private static func solve(
        _ first: ThemeColor,
        from start: OKLCH,
        against: [ThemeColor],
        target: Double,
        direction: Double
    ) -> ThemeColor {
        var color = first
        var lightness = start.lightness

        for _ in 0..<250 {
            if against.allSatisfy({ color.contrast(with: $0) >= target }) {
                return color
            }

            lightness += direction * 0.004
            guard lightness >= 0, lightness <= 1 else {
                return color
            }

            color = ThemeColor(OKLCH(lightness: lightness, chroma: start.chroma, hue: start.hue))
        }

        return color
    }

    /// The choice with the highest contrast on `fill` (the first on a tie).
    static func readable(
        on fill: ThemeColor,
        choices: [ThemeColor]
    ) -> ThemeColor {
        var best = choices[0]
        for choice in choices.dropFirst() where choice.contrast(with: fill) > best.contrast(with: fill) {
            best = choice
        }
        return best
    }

    static func stack(
        _ family: String,
        mono: Bool
    ) -> String {
        let sans = "-apple-system, BlinkMacSystemFont, \"Segoe UI\", sans-serif"
        let monospace = "ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"

        switch family {
        case "system-ui":
            return "system-ui, " + sans
        case "ui-monospace":
            return monospace
        case "ui-serif":
            return "ui-serif, Georgia, \"Times New Roman\", serif"
        case "serif", "sans-serif", "monospace", "ui-sans-serif", "ui-rounded":
            return family
        default:
            return "\"\(family)\", " + (mono ? monospace : sans)
        }
    }

    static func power(
        _ base: Double,
        _ exponent: Int
    ) -> Double {
        var result = 1.0
        for _ in 0..<abs(exponent) {
            result *= base
        }
        return exponent < 0 ? 1 / result : result
    }

    /// px → rem, to four decimals.
    static func rem(
        _ px: Double
    ) -> Double {
        (px / 16 * 10_000).rounded() / 10_000
    }

    static func rounded(
        _ value: Double
    ) -> Double {
        (value * 1_000).rounded() / 1_000
    }

    /// Three decimals at most, no trailing zeros: `0.024`, `1`, `0.1`.
    static func number(
        _ value: Double
    ) -> String {
        let rounded = rounded(value)
        if rounded == rounded.rounded() {
            return String(Int(rounded))
        }

        var text = String(rounded)
        while text.hasSuffix("0") {
            text.removeLast()
        }
        return text
    }
}
