import Foundation

enum Slug {
    static func make(title: String, existing: Set<String>) -> String {
        let base = slugify(title)
        if !existing.contains(base) { return base }
        var index = 2
        while existing.contains("\(base)-\(index)") {
            index += 1
        }
        return "\(base)-\(index)"
    }

    static func slugify(_ title: String) -> String {
        let folded = title.folding(options: .diacriticInsensitive, locale: Locale(identifier: "es_AR"))
        var output = ""
        var dash = false
        for character in folded.lowercased() {
            if character.isLetter || character.isNumber {
                output.append(character)
                dash = false
            } else if !dash && !output.isEmpty {
                output.append("-")
                dash = true
            }
        }
        while output.hasSuffix("-") {
            output.removeLast()
        }
        return output.isEmpty ? "porko" : output
    }
}
