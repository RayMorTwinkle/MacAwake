
// Appended to a TEMPORARY copy so the probe can inspect the real menu and event handler.
extension AppDelegate {
    func replay() -> Int {
        statusMenu = NSMenu()
        controller.onEvent = { [weak self] in self?.handle($0) }
        var failures = 0
        var checks = 0
        func expect(_ name: String, _ actual: String, _ expected: String) {
            checks += 1
            if actual != expected { failures += 1 }
            print("\(actual == expected ? "PASS" : "FAIL")\t\(name)\texpected=\(expected)\tactual=\(actual)")
        }
        func statusTitle() -> String {
            rebuildMenu()
            return statusMenu.items.first { $0.title.hasPrefix("状态：") }?.title ?? "(missing)"
        }
        PowerManager.allowWrite = false
        controller.turnOn(duration: nil)
        expect("rejected-write", statusTitle(), "状态：尚未确认开启")
        PowerStateReader.observed = .unknown
        controller.reconcileNow()
        expect("unreadable-active", statusTitle(), "状态：尚未确认开启")
        togglePower()
        PowerStateReader.observed = .off
        controller.reconcileNow()
        expect("cancel-pending", statusTitle(), "状态：合盖休眠（默认）")

        PowerManager.allowWrite = true
        togglePower()
        expect("confirmed", statusTitle(), "状态：合盖不休眠（不限时）")
        PowerStateReader.observed = .off
        controller.reconcileNow()
        expect("external-change-repaired", "\(controller.driftRepairCount)/\(controller.systemState)", "1/on")
        PowerManager.allowWrite = false
        controller.turnOn(duration: -1)
        expect("expired-release-denied", Notifier.body, "定时已到，尚未确认恢复合盖休眠")
        PowerManager.allowWrite = true
        controller.turnOn(duration: -1)
        expect("forced-sleep-request", Notifier.body, "已恢复合盖休眠，并已请求立即睡眠")
        controller.forceSleepOnExpiry = false
        controller.turnOn(duration: -1)
        expect("ordinary-expiry", Notifier.body, "定时到点：已恢复合盖休眠")
        controller.stop()
        print("passed=\(checks - failures) failed=\(failures) total=\(checks)")
        return failures
    }
}
