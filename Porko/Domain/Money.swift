import Foundation

/// Pesos argentinos sin centavos: `$12.500`.
enum Money {
    static func format(_ pesos: Int) -> String {
        let digits = String(abs(pesos))
        var groups: [String] = []
        var rest = digits
        while rest.count > 3 {
            let split = rest.index(rest.endIndex, offsetBy: -3)
            groups.append(String(rest[split...]))
            rest = String(rest[..<split])
        }
        groups.append(rest)
        let body = groups.reversed().joined(separator: ".")
        return (pesos < 0 ? "-$" : "$") + body
    }
}
