import Foundation
import KeepersCore
import Testing

private func moment(from start: String, to end: String) throws -> Moment {
    let photos = try [start, end].enumerated().map { index, timestamp in
        Photo(id: PhotoID(rawValue: String(index)),
              captureDate: try Date.ISO8601FormatStyle().parse(timestamp),
              isLivePhoto: false)
    }
    let group = try #require(PhotoGroup(id: GroupID(rawValue: "group"), photos: photos))
    return try #require(Moment(id: MomentID(rawValue: "moment"), title: "", groups: [group]))
}

@Test(arguments: [
    ("2026-11-10", "2026-11-10", "今天"),
    ("2026-11-09", "2026-11-09", "昨天"),
    ("2026-11-03", "2026-11-03", "11月3日"),
    ("2026-11-03", "2026-11-09", "11月3日–9日"),
    ("2026-10-30", "2026-11-02", "10月30日–11月2日"),
    ("2025-12-30", "2026-01-02", "2025年12月30日–2026年1月2日")
])
func formatsMomentDateRange(start: String, end: String, expected: String) throws {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    let reference = try Date.ISO8601FormatStyle().parse("2026-11-10T12:00:00Z")
    let sample = try moment(from: "\(start)T08:00:00Z", to: "\(end)T23:00:00Z")
    #expect(dateLabel(for: sample, referenceDate: reference, calendar: calendar) == expected)
}

@Test func lateEveningInLosAngelesCountsAsToday() throws {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try #require(TimeZone(identifier: "America/Los_Angeles"))
    let reference = try Date.ISO8601FormatStyle().parse("2026-11-03T12:00:00-08:00")
    let sample = try moment(from: "2026-11-03T23:00:00-08:00", to: "2026-11-03T23:10:00-08:00")
    #expect(dateLabel(for: sample, referenceDate: reference, calendar: calendar) == "今天")
}
