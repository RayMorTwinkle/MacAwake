import Foundation

/// 合盖休眠状态（对应系统设置 SleepDisabled）
public enum SleepState: Equatable {
    case on      // 合盖不休眠（SleepDisabled = 1）
    case off     // 合盖休眠（默认，SleepDisabled = 0）
    case unknown
}

/// 纯解析函数：把 pmset 文本输出转成结构化数据。
/// 与进程/IOKit 隔离，便于用单元测试锁定当前解析行为。
public enum PowerParsing {

    /// 解析 `pmset -g` 输出中的 SleepDisabled 值（可能用多个空格/制表符分隔）。
    /// 例: "SleepDisabled\t\t1" 或 "SleepDisabled 0"
    public static func parseSleepDisabled(_ output: String) -> SleepState {
        var observed: SleepState?
        for line in output.split(whereSeparator: \.isNewline) {
            let fields = line.split(whereSeparator: \.isWhitespace)
            guard fields.first == "SleepDisabled" else { continue }
            let state: SleepState
            switch fields.dropFirst().first {
            case "1": state = .on
            case "0": state = .off
            default: return .unknown
            }
            // 不同来源的字段互相矛盾时，不能据其中一行确认写入成功。
            if let observed, observed != state { return .unknown }
            observed = state
        }
        return observed ?? .unknown
    }

    private static let chargingPattern = try! NSRegularExpression(
        pattern: #"\b(not charging|charging|discharging|charged|finishing charge)\b"#
    )

    /// 从电池行文本提取充放电状态关键词；无匹配返回 nil。
    /// 注意 "not charging"（插电但未充电）必须先于 "charging" 匹配，
    /// 否则会被子串匹配误判成"充电中"。
    public static func chargingState(in raw: String) -> String? {
        let ns = raw as NSString
        guard let m = chargingPattern.firstMatch(in: raw, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return ns.substring(with: m.range(at: 1))
    }
}
