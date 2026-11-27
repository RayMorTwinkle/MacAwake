import AppKit
import MacAwakeCore

// Only the real controller, AppDelegate and NSMenu participate in this replay.
// Nothing here starts a process, registers observers, sends notifications or opens a window.
@MainActor final class PowerStateReader {
    static var observed = SleepState.off
    var isFast: Bool { true }
    func read() -> SleepState { Self.observed }
    static func bootTime() -> Double { 0 }
}
@MainActor final class PowerManager {
    static var allowWrite = true
    static let isDevBuild = true
    var batteryRaw: String { "" }
    var batteryInfo: String { "" }
    func setSleepDisabled(_ enabled: Bool) -> Result<Void, Error> {
        guard Self.allowWrite else { return .failure(CocoaError(.fileWriteNoPermission)) }
        PowerStateReader.observed = enabled ? .on : .off
        return .success(())
    }
    func forceSleepNow() -> Result<Void, Error> { .failure(CocoaError(.fileWriteNoPermission)) }
}
@MainActor final class UserDefaults {
    static let standard = UserDefaults()
    private var values: [String: Any] = [:]
    func bool(forKey key: String) -> Bool { values[key] as? Bool ?? false }
    func object(forKey key: String) -> Any? { values[key] }
    func set(_ value: Any, forKey key: String) { values[key] = value }
    func removeObject(forKey key: String) { values.removeValue(forKey: key) }
}
enum Logger {
    static func info(_ message: String) {}
    static func error(_ message: String) {}
}
@MainActor enum Notifier {
    static var body = ""
    static func post(title: String, body: String) { Self.body = body }
}
enum SMAppServiceUtil {
    static let isEnabled = false
    static func toggle() throws {}
}
struct ProcessScanner {}
struct TaskPolicyService {}
struct EfficiencyEngine {
    init(scanner: ProcessScanner, taskPolicy: TaskPolicyService) {}
    func start() {}
    func stop() {}
}
struct AutomationEngine {
    init(scanner: ProcessScanner, taskPolicy: TaskPolicyService, power: PowerManager, controller: SessionController) {}
    func start() {}
    func stop() {}
}
struct StatsRecorder {
    func start() {}
    func stop() {}
}
struct AppPickerStore {
    init(scanner: ProcessScanner, taskPolicy: TaskPolicyService, engine: EfficiencyEngine) {}
}
struct AppModel {
    init(controller: SessionController, efficiency: EfficiencyEngine, automation: AutomationEngine, stats: StatsRecorder, appPicker: AppPickerStore) {}
    func startHeartbeat() {}
    func stopHeartbeat() {}
}
struct MainWindowController { func show(model: AppModel) {} }
