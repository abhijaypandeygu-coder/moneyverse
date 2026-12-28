import Foundation

/// Explicit rounding policy used when monetary scaling produces fractional paise.
public enum MoneyRoundingPolicy: String, Codable, Equatable, Sendable {
    case halfUp
    case halfEven
    case floor
    case ceiling

    public func round(_ value: Decimal) -> Int64 {
        let mode: NSDecimalNumber.RoundingMode
        switch self {
        case .halfUp: mode = .plain
        case .halfEven: mode = .bankers
        case .floor: mode = .down
        case .ceiling: mode = .up
        }
        var input = value
        var result = Decimal()
        NSDecimalRound(&result, &input, 0, mode)
        return NSDecimalNumber(decimal: result).int64Value
    }
}
