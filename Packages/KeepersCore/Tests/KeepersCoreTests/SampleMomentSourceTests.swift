import Foundation
import KeepersCore
import Testing

private func date(_ text: String) throws -> Date {
    try Date.ISO8601FormatStyle().parse(text)
}

@Test func sampleContents() async throws {
    let source: any MomentSource = SampleMomentSource(referenceDate: try date("2026-12-01T10:00:00Z"))
    let moments = try await source.recentMoments()
    #expect(moments.map(\.title) == ["健身后和日落", "午饭", "东京旅行"])
    #expect(moments.map(\.photoCount) == [36, 11, 842])
    #expect(moments.map(\.groupCount) == [2, 1, 36])

    let tripSizes = Array(repeating: 24, count: 14) + Array(repeating: 23, count: 22)
    #expect(moments.map { $0.groups.map { $0.photos.count } } == [[8, 28], [11], tripSizes])
    let groups = moments.flatMap(\.groups)
    #expect(Set(groups.map(\.id)).count == groups.count)
    let ids = groups.flatMap(\.photos).map(\.id.rawValue)
    let expected = [("gym", 8), ("sunset", 28), ("lunch", 11), ("tokyo", 842)].flatMap { scene, count in
        (0..<count).map { "\(scene)-\($0)" }
    }
    #expect(ids == expected)
    #expect(Set(ids).count == ids.count)
}

@Test(arguments: [
    ("2026-12-01", "2026-11-30", "2026"),
    ("2026-01-01", "2025-12-31", "2025"),
    ("2026-11-10", "2026-11-09", "2025"),
    ("2026-11-11", "2026-11-10", "2026")
])
func sampleDates(today: String, yesterday: String, tripYear: String) async throws {
    let reference = try date("\(today)T12:34:56Z")
    let moments = try await SampleMomentSource(referenceDate: reference).recentMoments()
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    let starts = try [today, yesterday, "\(tripYear)-11-03"].map { try date("\($0)T00:00:00Z") }
    let ends = try [today, yesterday, "\(tripYear)-11-09"].map { try date("\($0)T00:00:00Z") }
    #expect(moments.map { calendar.startOfDay(for: $0.startDate) } == starts)
    #expect(moments.map { calendar.startOfDay(for: $0.endDate) } == ends)
}
