import Foundation

/// 时长解析与拆解。
/// 放在 Core 里是为了可单测：解析规则（尤其是"什么算非法输入"）必须有测试锁住。
public enum DurationFormat {

    /// 允许的最短时长：1 分钟
    public static let minimum: TimeInterval = 60

    /// 允许的最长时长：24 小时（再长就用"不限时"）
    public static let maximum: TimeInterval = 24 * 60 * 60

    // 长单位排在短单位前面，保证「分钟」作为完整单位消费。
    private static let units: [(text: String, seconds: TimeInterval)] = [
        ("小时", 3600), ("时", 3600), ("h", 3600),
        ("分钟", 60), ("分", 60), ("m", 60),
    ]

    /// 支持十进制分钟数，或一个以上带单位的分量，例如 90、1.5h、1 小时 30 分钟。
    /// 空格与单个逗号可分隔完整分量。数字中间的分隔符不推测其含义。
    public static func parse(_ text: String) -> TimeInterval? {
        let input = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        var rest = input[...]
        var total: TimeInterval = 0
        var hasUnit = false

        while !rest.isEmpty {
            let number = rest.prefix { $0.isASCII && ($0.isNumber || $0 == ".") }
            guard let value = Double(number) else { return nil }
            rest = rest.dropFirst(number.count).drop(while: \.isWhitespace)
            if rest.isEmpty {
                // 裸数字只有单独出现时才代表分钟。「1h30」缺少第二个单位。
                return hasUnit ? nil : clamp(value * 60)
            }

            guard number.last != ".", let unit = units.first(where: { rest.hasPrefix($0.text) }) else {
                return nil
            }
            total += value * unit.seconds
            hasUnit = true
            rest = rest.dropFirst(unit.text.count).drop(while: \.isWhitespace)
            if rest.first == "," || rest.first == "，" {
                rest = rest.dropFirst().drop(while: \.isWhitespace)
                guard !rest.isEmpty else { return nil }
            }
        }
        return clamp(total)
    }

    /// 把秒数拆成 小时 + 分钟（向下取整，用于"设定时长"的描述，如 5400 → 1 小时 30 分）
    public static func decompose(_ seconds: TimeInterval) -> (hours: Int, minutes: Int) {
        let total = max(0, Int(seconds.rounded()))
        return (total / 3600, (total % 3600) / 60)
    }

    /// 剩余时间的拆解：向上取整到分钟，避免出现"剩余 0 分钟"。
    public static func decomposeRemaining(_ seconds: TimeInterval) -> (hours: Int, minutes: Int) {
        let totalMinutes = max(1, Int(ceil(max(0, seconds) / 60)))
        return (totalMinutes / 60, totalMinutes % 60)
    }

    private static func clamp(_ seconds: TimeInterval) -> TimeInterval? {
        guard seconds.isFinite, seconds >= minimum, seconds <= maximum else { return nil }
        return seconds
    }
}
