public extension Theme.Language {
    /// One measured rule: `value` must reach `target`.
    struct Check:
        Sendable,
        Hashable,
        Codable
    {
        public enum Topic:
            String,
            Sendable,
            Hashable,
            Codable,
            CaseIterable
        {
            case palette
            case typography
            case transparency
            case motion
        }

        public var topic: Topic
        public var name: String
        /// Nil for checks that hold for both schemes.
        public var scheme: Theme.Scheme?
        public var value: Double
        public var target: Double

        public init(
            topic: Topic,
            name: String,
            scheme: Theme.Scheme? = nil,
            value: Double,
            target: Double
        ) {
            self.topic = topic
            self.name = name
            self.scheme = scheme
            self.value = value
            self.target = target
        }

        public var passed: Bool {
            value >= target
        }
    }

    /// Every check on the computed tokens: contrast of each text and
    /// mark pair in both schemes, on the page and inside every tone, text on glass over the lightest and
    /// darkest backdrop, a type scale that grows with the viewport and
    /// ascends, durations in order.
    func checks() -> [Check] {
        let tokens = tokens()
        var checks: [Check] = []

        // a two-tone ring reads by its text-coloured band, not by the ring's own colour
        let focusPairs: [(String, Theme.Tokens.Color, Theme.Tokens.Color, Double)] = states.focus.style == .twoTone
            ? [("focus band on surface", .text, .surface, contrast.ui), ("focus band on raised", .text, .surface_raised, contrast.ui)]
            : [("focus on surface", .focus, .surface, contrast.ui), ("focus on raised", .focus, .surface_raised, contrast.ui)]
        let pairs: [(String, Theme.Tokens.Color, Theme.Tokens.Color, Double)] = [
            ("text on surface", .text, .surface, contrast.text),
            ("text on soft", .text, .surface_soft, contrast.text),
            ("muted on surface", .text_muted, .surface, contrast.text),
            ("muted on soft", .text_muted, .surface_soft, contrast.text),
            ("muted on overlay", .text_muted, .surface_overlay, contrast.text),
            ("link on surface", .link, .surface, contrast.text),
            ("link on soft", .link, .surface_soft, contrast.text),
            ("text on accent", .accent_contrast, .accent, contrast.text),
            ("text on brand", .brand_contrast, .brand, contrast.text),
            ("brand on surface", .brand, .surface, contrast.text),
            ("text on brand soft", .text, .brand_soft, contrast.text),
            ("text on action", .action_contrast, .action, contrast.text),
            ("text on action hover", .action_contrast, .action_hover, contrast.text),
            ("accent mark on surface", .accent_mark, .surface, contrast.ui),
        ] + focusPairs + [
            ("success on surface", .success, .surface, contrast.text),
            ("warning on surface", .warning, .surface, contrast.text),
            ("danger on surface", .danger, .surface, contrast.text),
            ("text on danger", .danger_contrast, .danger, contrast.text),
            ("info on surface", .info, .surface, contrast.text),
        ]

        // the panel is one ground in both schemes; its warm corner may sit under the heading
        let glow = palette.glow
        let glowInk = self.glowInk(tokens.colors)
        for (name, ground) in [
            ("text on glow panel", glow.deep),
            ("text on glow panel's warm corner", glow.ember.over(glow.deep, opacity: Self.glowCorner * min(1, max(0, glow.strength)))),
        ] {
            checks.append(.init(topic: .palette, name: name, value: glowInk.contrast(with: ground), target: contrast.text))
        }

        for scheme in Theme.Scheme.allCases {
            for (name, foreground, background, target) in pairs {
                guard let a = tokens.color(foreground, scheme: scheme),
                      let b = tokens.color(background, scheme: scheme)
                else {
                    continue
                }

                checks.append(
                    .init(
                        topic: .palette,
                        name: name,
                        scheme: scheme,
                        value: a.contrast(with: b),
                        target: target
                    )
                )
            }

            if glow.strength > 0, let surface = tokens.color(.surface, scheme: scheme) {
                let colors = scheme == .light ? tokens.colors : tokens.darkColors
                checks.append(.init(topic: .palette, name: "figure's warm end on surface", scheme: scheme, value: figureEnd(colors).contrast(with: surface), target: contrast.ui))
            }

            // every pair again inside each tone: a band or a panel reads as the page does
            for tone in Theme.Tokens.Tone.allCases where tone != .base {
                guard let roles = tokens.tones[tone]?.colors(scheme) else {
                    continue
                }
                for (name, foreground, background, target) in pairs {
                    guard let a = roles[foreground], let b = roles[background] else {
                        continue
                    }
                    checks.append(
                        .init(
                            topic: .palette,
                            name: "\(tone.rawValue) tone: \(name)",
                            scheme: scheme,
                            value: a.contrast(with: b),
                            target: target
                        )
                    )
                }
            }

            if let raised = tokens.color(.surface_raised, scheme: scheme),
               let text = tokens.color(.text, scheme: scheme)
            {
                for (backdrop, color) in [("white", ThemeColor(hex: 0xFFFFFF)), ("black", ThemeColor(hex: 0x000000))] {
                    let glass = raised.over(color, opacity: transparency.glass.opacity)
                    checks.append(
                        .init(
                            topic: .transparency,
                            name: "text on glass over \(backdrop)",
                            scheme: scheme,
                            value: text.contrast(with: glass),
                            target: contrast.text
                        )
                    )
                }
            }
        }

        if states.focus.style == .twoTone {
            checks.append(
                .init(
                    topic: .palette,
                    name: "two-tone focus band at least 1px (offset)",
                    value: states.focus.offset,
                    target: 1
                )
            )
        }

        var previous: Theme.Tokens.Fluid?
        for (size, _) in Self.steps {
            let fluid = tokens.sizes[size] ?? 0
            checks.append(
                .init(
                    topic: .typography,
                    name: "\(size.rawValue) grows with the viewport (max − min, rem)",
                    value: Self.rounded(fluid.maximum - fluid.minimum),
                    target: 0
                )
            )

            if let previous {
                checks.append(
                    .init(
                        topic: .typography,
                        name: "\(size.rawValue) larger than the step below at the narrow end (rem)",
                        value: Self.rounded(fluid.minimum - previous.minimum),
                        target: 0.001
                    )
                )
            }
            previous = fluid
        }

        // the roles step down, loudest first, at both ends; the quietest still reads
        for ladder in Self.roleLadders {
            for (louder, quieter) in zip(ladder, ladder.dropFirst()) {
                let a = typography.roles[louder], b = typography.roles[quieter]
                checks.append(
                    .init(
                        topic: .typography,
                        name: "\(louder.rawValue) at least \(quieter.rawValue) (px, narrow and wide)",
                        value: Swift.min(a.min - b.min, a.max - b.max),
                        target: 0
                    )
                )
            }
        }
        for role in Theme.Tokens.Role.allCases {
            let spec = typography.roles[role]
            checks.append(
                .init(
                    topic: .typography,
                    name: "\(role.rawValue) grows with the viewport (max − min, px)",
                    value: spec.max - spec.min,
                    target: 0
                )
            )
        }
        checks.append(
            .init(
                topic: .typography,
                name: "caption at least 12px",
                value: typography.roles.caption.min,
                target: 12
            )
        )
        checks.append(
            .init(
                topic: .typography,
                name: "lead at least body (px, wide)",
                value: typography.roles.lead.max - typography.base.max,
                target: 0
            )
        )
        let sections = tokens.sections
        checks.append(
            .init(
                topic: .typography,
                name: "section gap at least the header gap (rem, wide)",
                value: Self.rounded(sections.gap.maximum - sections.header.maximum),
                target: 0
            )
        )

        checks.append(
            .init(
                topic: .motion,
                name: "normal no faster than fast (ms)",
                value: Double(motion.normal - motion.fast),
                target: 0
            )
        )
        checks.append(
            .init(
                topic: .motion,
                name: "slow no faster than normal (ms)",
                value: Double(motion.slow - motion.normal),
                target: 0
            )
        )

        return checks
    }
}
