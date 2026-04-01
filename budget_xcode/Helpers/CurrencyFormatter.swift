import Foundation

struct CurrencyFormatter {
    static let shared = CurrencyFormatter()

    private let formatter: NumberFormatter

    init() {
        formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
    }

    func format(cents: Int) -> String {
        let dollars = Double(cents) / 100.0
        return formatter.string(from: NSNumber(value: dollars)) ?? "$0.00"
    }

    func parseToCents(_ string: String) -> Int? {
        let cleaned = string.replacingOccurrences(of: formatter.currencySymbol ?? "$", with: "")
            .replacingOccurrences(of: formatter.groupingSeparator ?? ",", with: "")
            .trimmingCharacters(in: .whitespaces)
        guard let value = Double(cleaned) else { return nil }
        return Int(round(value * 100))
    }
}
