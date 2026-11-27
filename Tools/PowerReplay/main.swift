import Foundation

// 固定的合成输入。在两个版本上编译相同的驱动，只替换待测生产源码。
let settings: [(String, String, SleepState)] = [
    ("tab-on", "SleepDisabled\t\t1", .on),
    ("space-off", "  SleepDisabled 0", .off),
    ("missing", "displaysleep 5\nsleep 10", .unknown),
    ("unsupported-value", "SleepDisabled 2", .unknown),
    ("prefix-before-field", "PreviousSleepDisabled 0\n SleepDisabled 1", .on),
    ("name-in-message", "query returned SleepDisabled 1", .unknown),
    ("message-before-field", "message includes SleepDisabled 1\nSleepDisabled 0", .off),
    ("conflicting-fields", "SleepDisabled 0\nSleepDisabled 1", .unknown),
    ("matching-fields", "SleepDisabled 1\nSleepDisabled 1", .on),
    ("malformed-duplicate", "SleepDisabled 1\nSleepDisabled invalid", .unknown),
    ("crlf", "Active settings:\r\n SleepDisabled\t0\r\n", .off),
]

let battery: [(String, String, String?)] = [
    ("discharging", "42%; discharging; 1:20 remaining", "discharging"),
    ("not-charging", "100%; not charging; 0:00 remaining", "not charging"),
    ("finishing", "96%; finishing charge; 0:20 remaining", "finishing charge"),
    ("missing-state", "42%; 2:46 remaining", nil),
    ("word-prefix", "42%; precharged; 0:20 remaining", nil),
    ("word-suffix", "42%; chargingStatus unavailable", nil),
]

var failed = 0
func check(_ name: String, actual: String, expected: String) {
    let passed = actual == expected
    if !passed { failed += 1 }
    print("\(passed ? "PASS" : "FAIL")\t\(name)\texpected=\(expected)\tactual=\(actual)")
}
for (name, input, expected) in settings {
    check(name, actual: String(describing: PowerParsing.parseSleepDisabled(input)),
          expected: String(describing: expected))
}
for (name, input, expected) in battery {
    check(name, actual: PowerParsing.chargingState(in: input) ?? "nil", expected: expected ?? "nil")
}
let total = settings.count + battery.count
print("passed=\(total - failed) failed=\(failed) total=\(total)")
exit(failed == 0 ? 0 : 1)
