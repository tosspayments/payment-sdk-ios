import Foundation

enum JavaScriptLiteral {
    static func string(_ value: String) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: [value]),
              let array = String(data: data, encoding: .utf8) else { return "\"\"" }
        return escapingLineSeparators(String(array.dropFirst().dropLast()))
    }

    static func object(_ value: [String: Any]) -> String? {
        guard JSONSerialization.isValidJSONObject(value),
              let data = try? JSONSerialization.data(withJSONObject: value),
              let object = String(data: data, encoding: .utf8) else { return nil }
        return escapingLineSeparators(object)
    }

    private static func escapingLineSeparators(_ json: String) -> String {
        return json
            .replacingOccurrences(of: "\u{2028}", with: "\\u2028")
            .replacingOccurrences(of: "\u{2029}", with: "\\u2029")
    }
}
