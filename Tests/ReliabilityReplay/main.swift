import Foundation

// Compile with either revision's Core sources. No system reads or writes are linked.
let start = Date(timeIntervalSince1970: 946_684_800)
var passed = 0
var total = 0

func record(_ name: String, passed ok: Bool, detail: String) {
    total += 1
    if ok { passed += 1 }
    print("\(ok ? "PASS" : "FAIL") \(name) | \(detail)")
}

let durations: [(input: String, seconds: TimeInterval?)] = [
    ("90", 5400), ("  45m  ", 2700), ("1h30m", 5400), ("1 小时 30 分钟", 5400),
    ("1H, 30M", 5400), ("1时，30分", 5400), (".5h", 1800), ("1.5h", 5400),
    ("1", 60), ("24h", 86400), ("0.5", nil), ("24h1m", nil), ("1h30", nil),
    ("1,5h", nil), ("1，5小时", nil), ("1 5", nil), ("1\t5m", nil),
    (",30m", nil), ("30m，", nil), ("1h,,30m", nil),
    ("1e2", nil), ("0x1p4", nil), ("1hX30m", nil),
]

func describe(_ seconds: TimeInterval?) -> String {
    seconds.map { String(format: "%.2fs", $0) } ?? "rejected"
}

for item in durations {
    let actual = DurationFormat.parse(item.input)
    var ok = actual == item.seconds
    if let seconds = actual, let expected = item.seconds {
        let session = KeepAwakeSession(startedAt: start, deadline: start.addingTimeInterval(seconds))
        let deadline = start.addingTimeInterval(expected)
        let before = SessionEngine.plan(session: session, now: deadline.addingTimeInterval(-1), forceSleepOnExpiry: true)
        let atExpiry = SessionEngine.plan(session: session, now: deadline, forceSleepOnExpiry: true)
        ok = ok && before.desiredSleepDisabled && !before.endsSession && atExpiry.reason == .timerExpired
            && atExpiry.forceSleep && !atExpiry.desiredSleepDisabled
    }
    record("duration \(item.input.debugDescription)", passed: ok,
           detail: "expected=\(describe(item.seconds)) actual=\(describe(actual))")
}

let valid = LidEpisode(closedAt: start, endedAt: start.addingTimeInterval(120), endKind: .slept)
let reversed = LidEpisode(closedAt: start, endedAt: start.addingTimeInterval(-30), endKind: .slept)
let open = LidEpisode(closedAt: start)
let sameInstant = LidEpisode(closedAt: start, endedAt: start, endKind: .slept)
let summary = StatsMath.summarize([valid, reversed, open], now: start.addingTimeInterval(45))

record("clock rollback while closed", passed: open.duration(now: start.addingTimeInterval(-15)) == 0,
       detail: "expected=0s actual=\(open.duration(now: start.addingTimeInterval(-15)))s")
record("record with reversed timestamps", passed: reversed.duration() == 0,
       detail: "expected=0s actual=\(reversed.duration())s")
record("aggregate observed duration", passed: summary.totalLidSeconds == 165,
       detail: "expected=165s actual=\(summary.totalLidSeconds)s")
record("valid sleep latency only", passed: summary.avgCloseToSleepSeconds == 120,
       detail: "expected=120s actual=\(describe(summary.avgCloseToSleepSeconds))")
record("preserve episode count including open record", passed: summary.episodeCount == 3,
       detail: "expected=3 actual=\(summary.episodeCount)")
let immediate = StatsMath.summarize([sameInstant, valid])
record("genuine zero-duration event contributes", passed: immediate.avgCloseToSleepSeconds == 60,
       detail: "expected=60s actual=\(describe(immediate.avgCloseToSleepSeconds))")

print("RESULT \(passed)/\(total) passed")
exit(passed == total ? 0 : 1)
