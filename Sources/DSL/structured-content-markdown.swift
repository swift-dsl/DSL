/// StructuredContent lowered to Markdown, for llms.txt, per-page `.md`,
/// reports, notes, issues and mail. Links and images go through the shared
/// capability rules and a resolver (route table, asset catalog); citations
/// and footnotes are expected to be enumerated first
/// (`StructuredContentEnumerations.resolve`), and fall back to their plain
/// forms otherwise. Roles carry no Markdown form: a group renders its title
/// and content.
public struct StructuredContentMarkdown:
    Sendable
{
    public let resolver: any StructuredContentURLResolving
    public let capabilities: RenderCapabilities
    /// Prefixed to root-relative URLs (`/aanbod/` →
    /// `https://example.org/aanbod/`), for text read away from its site
    /// (llms-full); nil keeps them root-relative.
    public let base: String?

    public init(
        resolver: any StructuredContentURLResolving = StructuredContentURLTable(),
        capabilities: RenderCapabilities = .markdown,
        base: String? = nil
    ) {
        self.resolver = resolver
        self.capabilities = capabilities
        self.base = base.map { $0.hasSuffix("/") ? String($0.dropLast()) : $0 }
    }

    /// `url` made absolute on `base` when it is root-relative.
    public func absolute(
        _ url: String
    ) -> String {
        guard let base, url.hasPrefix("/"), !url.hasPrefix("//") else { return url }
        return base + url
    }

    /// Blocks are separated by one blank line; every line of a block starts
    /// with `indent`.
    public func markdown(
        _ content: StructuredContent,
        indent: String = ""
    ) -> String {
        switch content {
        case .collection(let items):
            return items
                .map { markdown($0, indent: indent) }
                .joined(separator: "\n\n")

        case .paragraph(let inlines):
            return indent + Self.blockStart(inline(inlines))

        case .code(let language, let source):
            return "```\(language ?? "")\n\(source)\n```"

        case .quote(let inner, let attribution):
            let source = attribution.map { "\n\n— " + inline($0) } ?? ""
            return Self.quoted(markdown(inner) + source)

        case .list(let style, let items):
            return items.enumerated().map { index, item in
                let marker = style == .ordered ? "\(index + 1). " : "- "
                let body = listItem(item).split(
                    separator: "\n",
                    omittingEmptySubsequences: false
                )
                return indent + marker + body.enumerated().map { line, text in
                    line == 0 ? String(text) : indent + "  " + text
                }.joined(separator: "\n")
            }.joined(separator: "\n")

        case .group(_, let title, let inner):
            let heading = title.map { "**" + inline($0) + "**\n\n" } ?? ""
            return heading + markdown(inner, indent: indent)

        case .table(let header, let rows):
            let head = "| " + header.map { Self.cell(markdown($0)) }.joined(separator: " | ") + " |"
            let rule = "|" + header.map { _ in " --- " }.joined(separator: "|") + "|"
            let body = rows.map { row in
                "| " + row.map { Self.cell(markdown($0)) }.joined(separator: " | ") + " |"
            }
            return ([head, rule] + body).joined(separator: "\n")

        case .heading(let level, _, let content):
            let marks = String(
                repeating: "#",
                count: StructuredContentFallback.headingLevel(level)
            )
            return marks + " " + inline(content)

        case .image(let source, let alt):
            return indent + image(source, alt: alt)

        case .figure(_, let content, let caption):
            let body = markdown(content, indent: indent)
            return caption.map { body + "\n\n" + indent + "*" + inline($0) + "*" } ?? body

        case .verse(let lines):
            return lines
                .map { indent + verseLine($0) }
                .joined(separator: "  \n")

        case .rule:
            return "* * *"

        case .definitions(let definitions):
            return definitions.map { definition in
                indent + "**" + inline(definition.term) + "**\n"
                    + markdown(definition.description, indent: indent + "  ")
            }.joined(separator: "\n\n")

        case .listing:
            // an unresolved listing has nothing to show yet
            return ""

        case .notes(let notes):
            return notes.map { note in
                let uses = note.uses.isEmpty
                    ? ""
                    : " (" + note.uses.map(\.rendered).joined(separator: "; ") + ")"
                return indent + note.label + " " + markdown(note.content) + uses
            }.joined(separator: "\n\n")

        case .native(_, _, let fallback):
            return markdown(fallback, indent: indent)
        }
    }

    public func inline(
        _ values: [StructuredContent.Inline]
    ) -> String {
        values.map(inline).joined()
    }

    public func inline(
        _ value: StructuredContent.Inline
    ) -> String {
        switch value {
        case .text(let text):
            return Self.escaped(Self.text(text))

        case .code(let code):
            return Self.codeSpan(code)

        case .emphasis(let inner):
            return "*" + inline(inner) + "*"

        case .strong(let inner):
            return "**" + inline(inner) + "**"

        case .link(let target, let inner):
            let text = inline(inner)
            switch capabilities.link(target, content: inner, resolver: resolver) {
            case .hyperlink(let url): return "[\(text)](\(Self.destination(absolute(url))))"
            case .textWithURL(let url): return "\(text) (\(absolute(url)))"
            case .text: return text
            }

        case .citation(let key, let locators):
            return StructuredContentFallback.citation(key: key, locators: locators)

        case .footnote(let content):
            return " (" + Self.text(content.plainText) + ")"

        case .noteReference(let number, _):
            return "[\(number)]"
        }
    }

    /// Running text on one line: a line break would end the block.
    public static func text(
        _ text: String
    ) -> String {
        String(text.map { $0 == "\n" ? " " : $0 })
    }

    /// Text that reads as itself, not as Markdown: `\`, `` ` ``, `*`, `_`,
    /// `[`, `]` and `<` are escaped. Line starts are `blockStart`'s.
    public static func escaped(
        _ text: String
    ) -> String {
        var result = ""
        result.reserveCapacity(text.count)
        for character in text {
            switch character {
            case "\\", "`", "*", "_", "[", "]", "<":
                result.append("\\")
            default:
                break
            }
            result.append(character)
        }
        return result
    }

    /// A paragraph that would start a heading, quote, list or thematic
    /// break (`# `, `> `, `- `, `+ `, `1. `, `===`) gets its marker
    /// escaped.
    static func blockStart(
        _ text: String
    ) -> String {
        guard let first = text.first else { return text }
        switch first {
        case "#", ">", "=":
            return "\\" + text
        case "-", "+":
            let rest = text.dropFirst()
            return rest.isEmpty || rest.first == " " || rest.allSatisfy({ $0 == first }) ? "\\" + text : text
        default:
            let digits = text.prefix { $0.isASCII && $0.isNumber }
            let after = text.dropFirst(digits.count)
            guard !digits.isEmpty, digits.count <= 9,
                  let marker = after.first, marker == "." || marker == ")",
                  after.dropFirst().isEmpty || after.dropFirst().first == " "
            else {
                return text
            }
            return digits + "\\" + after
        }
    }

    /// A code span that holds its backticks: fenced with one more backtick
    /// than its longest run, padded when it starts or ends with one.
    static func codeSpan(
        _ code: String
    ) -> String {
        var longest = 0
        var run = 0
        for character in code {
            run = character == "`" ? run + 1 : 0
            longest = max(longest, run)
        }
        guard longest > 0 else { return "`" + code + "`" }
        let fence = String(repeating: "`", count: longest + 1)
        return fence + " " + code + " " + fence
    }

    /// A link destination: in `<…>` when it holds spaces or parentheses.
    static func destination(
        _ url: String
    ) -> String {
        url.contains(where: { $0 == " " || $0 == "(" || $0 == ")" }) ? "<" + url + ">" : url
    }

    /// A table cell: pipes are escaped, line breaks (several entries)
    /// become `<br>`.
    public static func cell(
        _ text: String
    ) -> String {
        text.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line in line.map { $0 == "|" ? "\\|" : String($0) }.joined() }
            .joined(separator: "<br>")
    }

    /// Every line prefixed with `> `; empty lines keep the quote open.
    public static func quoted(
        _ text: String
    ) -> String {
        text.split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.isEmpty ? ">" : "> " + $0 }
            .joined(separator: "\n")
    }

    /// A sub-list follows its item's text directly (a tight list).
    private func listItem(
        _ item: StructuredContent
    ) -> String {
        guard case .collection(let children) = item else {
            return markdown(item)
        }

        var result = ""
        for (index, child) in children.enumerated() {
            if index > 0 {
                if case .list = child { result += "\n" } else { result += "\n\n" }
            }
            result += markdown(child)
        }
        return result
    }

    private func image(
        _ source: StructuredContent.ImageSource,
        alt: String
    ) -> String {
        switch capabilities.image(source, resolver: resolver) {
        case .image(let url): return "![\(Self.escaped(Self.text(alt)))](\(Self.destination(absolute(url))))"
        case .link(let url): return "[\(Self.escaped(Self.text(alt)))](\(Self.destination(absolute(url))))"
        case .alt: return "*" + Self.escaped(Self.text(alt)) + "*"
        }
    }

    /// Leading spaces survive as no-break spaces; Markdown drops plain ones.
    private func verseLine(
        _ line: [StructuredContent.Inline]
    ) -> String {
        let text = inline(line)
        let lead = text.prefix { $0 == " " }
        return String(repeating: "\u{00A0}", count: lead.count) + text.dropFirst(lead.count)
    }
}
