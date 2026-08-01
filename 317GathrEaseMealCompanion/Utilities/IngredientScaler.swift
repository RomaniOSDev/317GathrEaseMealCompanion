import Foundation

enum IngredientScaler {
    static func scale(_ ingredient: String, from baseServings: Int, to targetServings: Int) -> String {
        let base = max(baseServings, 1)
        let target = max(targetServings, 1)
        guard base != target else { return ingredient }

        let ratio = Double(target) / Double(base)
        let pattern = #"(\d+\s*/\s*\d+|\d+[.,]\d+|\d+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return ingredient }

        let ns = ingredient as NSString
        let matches = regex.matches(in: ingredient, range: NSRange(location: 0, length: ns.length))
        guard let match = matches.first else {
            return "\(ingredient) · ×\(formatRatio(ratio))"
        }

        let raw = ns.substring(with: match.range)
        guard let value = parseNumber(raw) else { return ingredient }
        let scaled = value * ratio
        let replacement = formatNumber(scaled)
        return ns.replacingCharacters(in: match.range, with: replacement)
    }

    private static func parseNumber(_ raw: String) -> Double? {
        let cleaned = raw.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: ".")
        if cleaned.contains("/") {
            let parts = cleaned.split(separator: "/")
            guard parts.count == 2,
                  let a = Double(parts[0]),
                  let b = Double(parts[1]),
                  b != 0 else { return nil }
            return a / b
        }
        return Double(cleaned)
    }

    private static func formatNumber(_ value: Double) -> String {
        if abs(value.rounded() - value) < 0.05 {
            return String(Int(value.rounded()))
        }
        let tenths = (value * 10).rounded() / 10
        if abs(tenths - value) < 0.05 {
            return String(format: "%g", tenths)
        }
        return String(format: "%.2f", value)
    }

    private static func formatRatio(_ ratio: Double) -> String {
        if abs(ratio.rounded() - ratio) < 0.05 {
            return String(Int(ratio.rounded()))
        }
        return String(format: "%.1f", ratio)
    }
}
