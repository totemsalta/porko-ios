import UIKit

@MainActor
enum WhatsApp {
    static func open(_ message: String) {
        let encoded = encode(message)
        if let appURL = URL(string: "whatsapp://send?text=\(encoded)"),
           UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
            return
        }
        guard let webURL = URL(string: "https://wa.me/?text=\(encoded)") else { return }
        UIApplication.shared.open(webURL)
    }

    static func encode(_ message: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return message.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
    }
}
