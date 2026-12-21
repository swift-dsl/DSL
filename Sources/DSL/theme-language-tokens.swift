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
        let light = colors(.light)
        let dark = colors(.dark)
        // light shadows: the neutral's hue at a fixed darkness, or the text colour itself
        let shade: String
        switch layering.shadowTint {
        case .neutral:
            shade = "0.25 \(Self.number(k * 2)) \(Self.number(h))"
        case .text:
            let text = (light[.text] ?? ThemeColor(hex: 0x000000)).oklch
            shade = "\(Self.number(text.lightness)) \(Self.number(text.chroma)) \(Self.number(text.hue))"
        }
        let deep = layering.shadowTint == .neutral ? "0.2 \(Self.number(k * 2)) \(Self.number(h))" : shade

        func alpha(_ value: Double) -> String {
            Self.number(min(1, value * strength))
        }

        let spaces = Dictionary(
            uniqueKeysWithValues: Self.spaceSteps.map { space, multiple in
                let px = spacing.unit * spacing.density * multiple
                return (space, Theme.Tokens.Fluid(minimum: Self.rem(px * spacing.fluid.min), maximum: Self.rem(px * spacing.fluid.max)))
            }
        )

        return Theme.Tokens(
            colors: light,
            darkColors: dark,
            fonts: [
                .body: Self.stack(typography.families.body, mono: false),
                .heading: Self.stack(typography.families.heading, mono: false),
                .mono: Self.stack(typography.families.mono, mono: true),
            ],
            sizes: Dictionary(
                uniqueKeysWithValues: Self.steps.map { size, step in
                    (size, size == .display && typography.hasDisplay
                        ? .init(minimum: Self.rem(typography.display.min), maximum: Self.rem(typography.display.max))
                        : fluid(step))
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
            weights: [
                .body: typography.weights.body,
                .strong: typography.weights.strong,
                .heading: typography.weights.heading,
                .label: typography.weights.label,
            ],
            tracking: Dictionary(
                uniqueKeysWithValues: Self.steps.map { size, step in
                    (size, tracking(step))
                }
            ),
            label: .init(
                size: Theme.Tokens.Size(rawValue: typography.label.size.rawValue) ?? .xs,
                uppercase: typography.label.textCase == .uppercase,
                weight: typography.weights.label,
                tracking: typography.tracking.label,
                font: Theme.Tokens.Font(rawValue: typography.label.family.rawValue) ?? .body
            ),
            headingStyle: typography.headingStyle.rawValue,
            measure: typography.measure,
            radii: [
                .s: Self.rem((shape.radius * 0.5).rounded()),
                .m: Self.rem(shape.radius),
                .l: Self.rem((shape.radius * 1.6).rounded()),
                .pill: shape.controls == .pill ? 999 : Self.rem(shape.radius),
            ],
            radiusNesting: shape.nesting == .concentric ? 1 : 0,
            spaces: spaces,
            shadows: [
                .low: "0 1px 2px oklch(\(shade) / \(alpha(0.08)))",
                .medium: "0 4px 12px oklch(\(shade) / \(alpha(0.1)))",
                .high: "0 16px 40px oklch(\(deep) / \(alpha(0.16)))",
            ],
            darkShadows: [
                .low: "0 1px 2px oklch(0 0 0 / \(alpha(0.4)))",
                .medium: "0 4px 14px oklch(0 0 0 / \(alpha(0.45))), inset 0 1px 0 oklch(1 0 0 / 0.04)",
                .high: "0 18px 48px oklch(0 0 0 / \(alpha(0.55))), inset 0 1px 0 oklch(1 0 0 / 0.05)",
            ],
            effects: effects(light, scheme: .light),
            darkEffects: effects(dark, scheme: .dark),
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
            scrim: transparency.scrim,
            tones: tones(light: light, dark: dark),
            layout: .init(
                width: layout.width,
                gutterMin: layout.gutter.min,
                gutterViewport: layout.gutter.viewport,
                gutterMax: layout.gutter.max
            ),
            roles: Dictionary(uniqueKeysWithValues: Theme.Tokens.Role.allCases.map { ($0, role($0)) }),
            sections: sectionTokens(spaces: spaces)
        )
    }

    /// Every tone in both schemes. `base` is the scheme's own roles; the
    /// others are derived from a ground and an ink by `tone(ground:ink:)`:
    /// `soft` and `raised` on those surfaces with the text, `inverse` on
    /// the text with the surface as ink (navy on a cream page becomes
    /// cream on navy), `brand` on the brand with whichever of white and
    /// the light text reads on it.
    func tones(
        light: [Theme.Tokens.Color: ThemeColor],
        dark: [Theme.Tokens.Color: ThemeColor]
    ) -> [Theme.Tokens.Tone: Theme.Tokens.ToneRoles] {
        let white = ThemeColor(hex: 0xFFFFFF)
        let black = ThemeColor(hex: 0x000000)

        func roles(_ scheme: Theme.Scheme, _ tone: Theme.Tokens.Tone) -> [Theme.Tokens.Color: ThemeColor] {
            let own = scheme == .light ? light : dark
            switch tone {
            case .base:
                return own
            case .soft:
                return self.tone(ground: own[.surface_soft] ?? white, ink: own[.text] ?? black)
            case .raised:
                return self.tone(ground: own[.surface_raised] ?? white, ink: own[.text] ?? black)
            case .inverse:
                return self.tone(ground: own[.text] ?? black, ink: own[.surface] ?? white)
            case .brand:
                return self.tone(ground: palette.brand, ink: Self.readable(on: palette.brand, choices: [white, light[.text] ?? black]))
            }
        }

        func drawn(_ colors: [Theme.Tokens.Color: ThemeColor], _ scheme: Theme.Scheme, _ tone: Theme.Tokens.Tone) -> [Theme.Tokens.Effect: String] {
            // a tone draws its rings as its own ground asks: the dark scheme's opacity on a dark ground
            let ground = tone == .base ? scheme : (Self.isDark(colors[.surface] ?? white) ? .dark : .light)
            return effects(colors, scheme: ground).filter { !$0.key.isPageOnly }
        }

        return Dictionary(
            uniqueKeysWithValues: Theme.Tokens.Tone.allCases.map { tone in
                let lightRoles = roles(.light, tone)
                let darkRoles = roles(.dark, tone)
                return (
                    tone,
                    .init(
                        colors: lightRoles,
                        darkColors: darkRoles,
                        effects: drawn(lightRoles, .light, tone),
                        darkEffects: drawn(darkRoles, .dark, tone)
                    )
                )
            }
        )
    }

    /// Every colour role on `ground`, with `ink` as the text: the surfaces
    /// step from the ground as the page's do (away from it into the light
    /// on a dark ground), and every readable role is solved against the
    /// tone's own surfaces, as the page's roles are against the page.
    func tone(
        ground: ThemeColor,
        ink: ThemeColor
    ) -> [Theme.Tokens.Color: ThemeColor] {
        let g = ground.oklch
        let dark = Self.isDark(ground)
        let d: Double = dark ? 1 : -1
        let step = layering.step[dark ? .dark : .light]
        let target = contrast.text
        let ui = contrast.ui
        let white = ThemeColor(hex: 0xFFFFFF)

        func at(_ by: Double, cap: Double = 1) -> ThemeColor {
            ThemeColor(OKLCH(lightness: min(cap, max(0, g.lightness + by)), chroma: g.chroma, hue: g.hue))
        }

        func status(_ hue: Double) -> OKLCH {
            OKLCH(lightness: 0.64, chroma: palette.status.chroma, hue: hue)
        }

        let surface = ground
        let soft = at(dark ? -0.65 * step : -step)
        // a white ground has no lighter raised: it stays the ground, its border sets it apart
        let raised = dark ? at(step) : at(step, cap: max(0.998, g.lightness))
        let overlay = at(dark ? 2 * step : 1.25 * step)
        let grounds = [surface, soft, raised, overlay]
        let text = Self.solve(ink, against: grounds, target: target, direction: d)
        let t = text.oklch
        // muted starts a third of the way from the ground to the text: the quietest grey that still reads
        let muted = Self.solve(
            OKLCH(lightness: g.lightness + 0.35 * (t.lightness - g.lightness), chroma: t.chroma * 0.5, hue: t.hue),
            against: grounds,
            target: target,
            direction: d
        )
        let brand = Self.solve(palette.brand, against: [surface, raised], target: target, direction: d)
        let deep = dark ? surface : text
        let b = palette.brand.oklch
        let accent = Self.solve(palette.accent, against: dark ? grounds : grounds + [white], target: target, direction: d)
        let a = accent.oklch

        var colors: [Theme.Tokens.Color: ThemeColor] = [
            .surface: surface,
            .surface_soft: soft,
            .surface_raised: raised,
            .surface_overlay: overlay,
            .surface_strong: at(dark ? 4 * step : -3 * step),
            .border: at(dark ? 5 * step : -5 * step),
            .border_subtle: at(dark ? 2.75 * step : -2.5 * step),
            .text: text,
            .text_muted: muted,
            .brand: brand,
            .brand_contrast: Self.readable(on: brand, choices: [white, deep]),
            .brand_soft: ThemeColor(
                OKLCH(
                    lightness: min(1, max(0, dark ? g.lightness + 1.5 * step : g.lightness - step)),
                    chroma: b.chroma * palette.tint * (dark ? 1.5 : 1),
                    hue: b.hue
                )
            ),
            .accent: accent,
            .accent_contrast: Self.readable(on: accent, choices: [white, deep]),
            .accent_mark: Self.solve(palette.accent, against: [surface], target: ui, direction: d),
            .link: accent,
            .focus: states.focus.style == .twoTone ? palette.focus : Self.solve(palette.focus, against: grounds, target: ui, direction: d),
            .success: Self.solve(status(palette.status.success), against: grounds, target: target, direction: d),
            .warning: Self.solve(status(palette.status.warning), against: grounds, target: target, direction: d),
            .danger: Self.solve(status(palette.status.danger), against: grounds, target: target, direction: d),
            .info: Self.solve(status(palette.status.info), against: grounds, target: target, direction: d),
        ]
        colors.merge(Self.dataColors(palette, against: grounds, target: target, direction: d)) { current, _ in current }
        if let danger = colors[.danger] {
            colors[.danger_contrast] = Self.readable(on: danger, choices: [white, deep])
        }
        switch palette.action {
        case .accent:
            colors[.action] = accent
            colors[.action_contrast] = colors[.accent_contrast]
            colors[.action_hover] = ThemeColor(OKLCH(lightness: min(1, max(0, a.lightness + d * 0.06)), chroma: a.chroma, hue: a.hue))
        case .brand:
            colors[.action] = brand
            colors[.action_contrast] = colors[.brand_contrast]
            colors[.action_hover] = text
        case .ink:
            colors[.action] = text
            colors[.action_contrast] = Self.readable(on: text, choices: [white, surface])
            colors[.action_hover] = brand
        }
        return colors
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

        // text in the neutral's family, or in the ink's own hue
        let ink = palette.ink.oklch
        let inked = palette.text == .ink
        let brandIn = palette.brand.oklch

        func lightened(_ color: ThemeColor, _ by: Double) -> ThemeColor {
            let c = color.oklch
            return ThemeColor(OKLCH(lightness: min(1, max(0, c.lightness + by)), chroma: c.chroma, hue: c.hue))
        }

        var colors: [Theme.Tokens.Color: ThemeColor] = [:]

        switch scheme {
        case .light:
            let surface = neutral(page, 1)
            let soft = neutral(page - step, 1.25)
            let raised = neutral(min(0.998, page + step), 0.35)
            let grounds = [surface, soft, raised]
            let text = inked ? Self.solve(palette.ink, against: grounds, target: target, direction: -1) : neutral(0.205, 2.4)
            let muted = inked ? ThemeColor(OKLCH(lightness: 0.66, chroma: ink.chroma * 0.5, hue: ink.hue)) : neutral(0.66, 2.2)
            let accent = Self.solve(palette.accent, against: grounds + [white], target: target, direction: -1)
            let tinted = ThemeColor(OKLCH(lightness: max(0, page - step), chroma: brandIn.chroma * palette.tint, hue: brandIn.hue))

            colors = [
                .surface: surface,
                .surface_soft: soft,
                .surface_raised: raised,
                .surface_overlay: neutral(min(1, page + 1.25 * step), 0.25),
                .surface_strong: neutral(page - 3 * step, 1.6),
                .border: neutral(page - 5 * step, 1.6),
                .border_subtle: neutral(page - 2.5 * step, 1.3),
                .text: text,
                .text_muted: Self.solve(muted, against: grounds, target: target, direction: -1),
                .brand: palette.brand,
                .brand_contrast: Self.readable(on: palette.brand, choices: [white, text]),
                .brand_soft: tinted,
                .accent: accent,
                .accent_contrast: Self.readable(on: accent, choices: [white, text]),
                .accent_mark: Self.solve(palette.accent, against: [surface], target: ui, direction: -1),
                .link: accent,
                .focus: states.focus.style == .twoTone ? palette.focus : Self.solve(palette.focus, against: grounds, target: ui, direction: -1),
                .success: Self.solve(status(palette.status.success), against: grounds, target: target, direction: -1),
                .warning: Self.solve(status(palette.status.warning), against: grounds, target: target, direction: -1),
                .danger: Self.solve(status(palette.status.danger), against: grounds, target: target, direction: -1),
                .info: Self.solve(status(palette.status.info), against: grounds, target: target, direction: -1),
            ]
            colors.merge(Self.dataColors(palette, against: grounds, target: target, direction: -1)) { current, _ in current }
            if let danger = colors[.danger] {
                colors[.danger_contrast] = Self.readable(on: danger, choices: [white, text])
            }
            switch palette.action {
            case .accent:
                colors[.action] = accent
                colors[.action_contrast] = colors[.accent_contrast]
                colors[.action_hover] = lightened(accent, -0.06)
            case .brand:
                colors[.action] = palette.brand
                colors[.action_contrast] = colors[.brand_contrast]
                colors[.action_hover] = text
            case .ink:
                colors[.action] = text
                colors[.action_contrast] = Self.readable(on: text, choices: [white, surface])
                colors[.action_hover] = palette.brand
            }

        case .dark:
            let surface = neutral(page, 1.4)
            let soft = neutral(page - 0.65 * step, 1.4)
            let raised = neutral(page + step, 1.4)
            let overlay = neutral(page + 2 * step, 1.4)
            let grounds = [surface, soft, raised, overlay]
            let accent = Self.solve(palette.accent, against: grounds, target: target, direction: 1)
            let brand = Self.solve(palette.brand, against: [surface, raised], target: target, direction: 1)
            let text = inked ? ThemeColor(OKLCH(lightness: 0.955, chroma: ink.chroma * 0.15, hue: ink.hue)) : neutral(0.955, 0.8)
            let muted = inked ? ThemeColor(OKLCH(lightness: 0.6, chroma: ink.chroma * 0.4, hue: ink.hue)) : neutral(0.6, 1.8)
            let tinted = ThemeColor(OKLCH(lightness: min(1, page + 1.5 * step), chroma: brandIn.chroma * palette.tint * 1.5, hue: brandIn.hue))

            colors = [
                .surface: surface,
                .surface_soft: soft,
                .surface_raised: raised,
                .surface_overlay: overlay,
                .surface_strong: neutral(page + 4 * step, 1.5),
                .border: neutral(page + 5 * step, 1.5),
                .border_subtle: neutral(page + 2.75 * step, 1.4),
                .text: text,
                .text_muted: Self.solve(muted, against: grounds, target: target, direction: 1),
                .brand: brand,
                .brand_contrast: Self.readable(on: brand, choices: [white, soft]),
                .brand_soft: tinted,
                .accent: accent,
                .accent_contrast: Self.readable(on: accent, choices: [white, soft]),
                .accent_mark: accent,
                .link: accent,
                .focus: states.focus.style == .twoTone ? palette.focus : Self.solve(palette.accent, against: [surface, raised, overlay], target: ui, direction: 1),
                .success: Self.solve(status(palette.status.success), against: grounds, target: target, direction: 1),
                .warning: Self.solve(status(palette.status.warning), against: grounds, target: target, direction: 1),
                .danger: Self.solve(status(palette.status.danger), against: grounds, target: target, direction: 1),
                .info: Self.solve(status(palette.status.info), against: grounds, target: target, direction: 1),
            ]
            colors.merge(Self.dataColors(palette, against: grounds, target: target, direction: 1)) { current, _ in current }
            if let danger = colors[.danger] {
                colors[.danger_contrast] = Self.readable(on: danger, choices: [white, soft])
            }
            switch palette.action {
            case .accent:
                colors[.action] = accent
                colors[.action_contrast] = colors[.accent_contrast]
                colors[.action_hover] = lightened(accent, 0.06)
            case .brand:
                colors[.action] = brand
                colors[.action_contrast] = colors[.brand_contrast]
                colors[.action_hover] = text
            case .ink:
                colors[.action] = text
                colors[.action_contrast] = Self.readable(on: text, choices: [white, soft])
                colors[.action_hover] = brand
            }
        }

        return colors
    }

    /// The selection ring (brand at the selection opacity), the focus
    /// halo (two-tone: a text-coloured band between the control and the
    /// ring), the shadow colour (as `high` draws it), the figures' fill,
    /// and what brings its own ground and is the same in both schemes: the
    /// photo overlay (the light scheme's text colour: photos stay dark
    /// under their captions) and the glow.
    func effects(
        _ colors: [Theme.Tokens.Color: ThemeColor],
        scheme: Theme.Scheme
    ) -> [Theme.Tokens.Effect: String] {
        func rgb(_ color: ThemeColor?, _ alpha: Double) -> String {
            let c = color ?? ThemeColor(hex: 0x000000)
            return "rgb(\(c.red) \(c.green) \(c.blue) / \(Self.number(alpha)))"
        }

        let opacity = scheme == .light ? states.selection.opacity : min(1, states.selection.opacity * 1.6)
        var effects: [Theme.Tokens.Effect: String] = [
            .selection: "0 0 0 \(Self.number(states.selection.width))px \(rgb(colors[.brand], opacity))",
            .focus_halo: states.focus.style == .twoTone
                ? "0 0 0 \(Self.number(states.focus.offset))px \(colors[.text]?.hex ?? "#000000")"
                : "none",
            .figure: figure(colors),
        ]
        // the high shadow's colour and strength: the light tint, black on a dark ground
        let strength = max(0, layering.shadow)
        switch scheme {
        case .light:
            let tint: String
            switch layering.shadowTint {
            case .neutral:
                tint = "0.2 \(Self.number(palette.neutral.chroma * 2)) \(Self.number(palette.neutral.hue))"
            case .text:
                let text = (colors[.text] ?? ThemeColor(hex: 0x000000)).oklch
                tint = "\(Self.number(text.lightness)) \(Self.number(text.chroma)) \(Self.number(text.hue))"
            }
            effects[.shadow] = "oklch(\(tint) / \(Self.number(min(1, 0.16 * strength))))"
        case .dark:
            effects[.shadow] = "oklch(0 0 0 / \(Self.number(min(1, 0.55 * strength))))"
        }
        if scheme == .light {
            let ink = colors[.text]
            effects[.photo] = "linear-gradient(180deg, \(rgb(ink, transparency.photo.top)) 0, \(rgb(ink, transparency.photo.middle)) 42%, \(rgb(ink, 0)) 62%)"
            effects[.photo_ink] = Self.readable(on: ink ?? ThemeColor(hex: 0x000000), choices: [ThemeColor(hex: 0xFFFFFF), colors[.surface] ?? ThemeColor(hex: 0xFFFFFF)]).hex
            effects[.glow] = glowImage
            effects[.glow_panel] = glowPanel
            effects[.glow_ink] = glowInk(colors).hex
            effects[.grain] = grainImage
        }
        return effects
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

    /// Body and below: 0. Heading steps run from `tracking.heading` (the
    /// step above body) to `tracking.display` (the display step).
    func tracking(
        _ step: Int
    ) -> Double {
        guard step > 0 else {
            return 0
        }
        let share = Double(step - 1) / 3
        return Self.rounded(typography.tracking.heading + (typography.tracking.display - typography.tracking.heading) * share)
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
    /// The figures' colours (`palette.data`) solved to read on `grounds`.
    static func dataColors(
        _ palette: Palette,
        against grounds: [ThemeColor],
        target: Double,
        direction: Double
    ) -> [Theme.Tokens.Color: ThemeColor] {
        let data = palette.data
        func hue(_ hue: Double) -> ThemeColor {
            solve(OKLCH(lightness: 0.62, chroma: data.chroma, hue: hue), against: grounds, target: target, direction: direction)
        }
        var colors: [Theme.Tokens.Color: ThemeColor] = [
            .data_positive: hue(data.positive),
            .data_negative: hue(data.negative),
            // between the pair: no hue of its own
            .data_neutral: solve(OKLCH(lightness: 0.62, chroma: 0.01, hue: (data.positive + data.negative) / 2), against: grounds, target: target, direction: direction),
        ]
        let series: [Theme.Tokens.Color] = [.data_1, .data_2, .data_3, .data_4, .data_5]
        for (role, value) in zip(series, data.series) {
            colors[role] = hue(value)
        }
        return colors
    }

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

    /// A ground under OKLCH lightness 0.6 is dark: what sits on it steps
    /// into the light.
    static func isDark(
        _ color: ThemeColor
    ) -> Bool {
        color.oklch.lightness < 0.6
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
        case _ where family.contains(","):
            // a stack of its own (`EB Garamond, Georgia, serif`): kept, names with spaces quoted
            let names = family.split(separator: ",").map { part in
                String(String(part.drop { $0 == " " }.reversed()).drop { $0 == " " }.reversed())
            }
            return names.map { name in
                name.contains(" ") && !name.hasPrefix("\"") ? "\"\(name)\"" : name
            }.joined(separator: ", ")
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
