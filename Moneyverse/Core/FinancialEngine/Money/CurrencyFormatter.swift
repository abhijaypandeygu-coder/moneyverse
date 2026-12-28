import Foundation

/// Locale-aware Indian Rupee formatter using `en_IN` numbering conventions (e.g., ₹1,00,000.00).
public enum CurrencyFormatter {
    public static func format(
        _ money: Money,
        showSign: Bool = false,
        alwaysShowPaise: Bool = false
    ) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = money.currencyCode
        formatter.locale = money.currencyCode == "INR" ? Locale(identifier: "en_IN") : Locale.current

        let hasFraction = abs(money.minorUnits % 100) != 0
        let fractionDigits = (alwaysShowPaise || hasFraction) ? 2 : 0
        formatter.minimumFractionDigits = fractionDigits
        formatter.maximumFractionDigits = fractionDigits

        let absoluteDecimal = Decimal(abs(money.minorUnits)) / 100
        let formattedAbs = formatter.string(from: absoluteDecimal as NSDecimalNumber)
            ?? "\(money.currencyCode) \(abs(money.minorUnits) / 100)"

        if money.minorUnits < 0 {
            return "-\(formattedAbs)"
        }
        if showSign && money.minorUnits > 0 {
            return "+\(formattedAbs)"
        }
        return formattedAbs
    }
}
