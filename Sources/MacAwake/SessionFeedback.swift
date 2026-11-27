import Foundation
import MacAwakeCore

/// A failed write leaves the session available to retry or cancel. Only an
/// observed on-state warrants showing the filled moon or claiming success.
extension SessionController {
    var awaitingConfirmation: Bool { session != nil && systemState != .on }
    var canTurnOff: Bool { session != nil || systemState == .on }

    var statusSymbol: String {
        if awaitingConfirmation { return "clock" }
        switch systemState {
        case .on: return "moon.fill"
        case .off: return "moon"
        case .unknown: return "moon.zzz"
        }
    }

    var feedbackTitle: String {
        if awaitingConfirmation { return String(localized: "尚未确认开启", table: "SessionUI") }
        switch systemState {
        case .on: return String(localized: "合盖不休眠", table: "SessionUI")
        case .off: return String(localized: "合盖正常休眠", table: "SessionUI")
        case .unknown: return String(localized: "系统状态未知", table: "SessionUI")
        }
    }
}
