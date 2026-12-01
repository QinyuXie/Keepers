import Foundation

/// Calculates sample dates using the supplied calendar and reference date.
/// The scene-index photo ID format (for example, tokyo-120) is for sample data only.
public struct SampleMomentSource: MomentSource {
    private let referenceDate: Date

    private let calendar: Calendar

    public init(referenceDate: Date, calendar: Calendar) {
        self.calendar = calendar
        self.referenceDate = referenceDate
    }

    public func recentMoments() async throws -> [Moment] {
        let today = calendar.startOfDay(for: referenceDate)
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
              let tripEnd = calendar.nextDate(
                after: yesterday,
                matching: DateComponents(month: 11, day: 9, hour: 0, minute: 0, second: 0),
                matchingPolicy: .strict,
                direction: .backward
              ),
              let tripStart = calendar.date(byAdding: .day, value: -6, to: tripEnd)
        else { throw SampleError.invalidDate }

        // Reserve one interval per photo before the cutoff. Near midnight the
        // intervals shrink so the whole burst still fits within the local day.
        let interval = min(1, referenceDate.timeIntervalSince(today) / 36)
        let sunsetStart = min(try time(18, on: today), referenceDate.addingTimeInterval(-28 * interval))
        let gymStart = min(try time(15, on: today), sunsetStart.addingTimeInterval(-8 * interval))
        let gym = try group(scene: "gym", groupIndex: 0, indices: 0..<8, start: max(today, gymStart), interval: interval)
        let sunset = try group(scene: "sunset", groupIndex: 0, indices: 0..<28, start: sunsetStart, interval: interval)
        let lunch = try group(scene: "lunch", groupIndex: 0, indices: 0..<11, start: time(12, on: yesterday))

        var tokyo: [PhotoGroup] = []
        var offset = 0
        for index in 0..<36 {
            let count = index < 14 ? 24 : 23
            // Five groups per day, with the final six on November 9.
            let day = min(index / 5, 6)
            let hour = 9 + index - day * 5
            guard let tripDay = calendar.date(byAdding: .day, value: day, to: tripStart)
            else { throw SampleError.invalidDate }
            let start = try time(hour, on: tripDay)
            tokyo.append(try group(scene: "tokyo", groupIndex: index, indices: offset..<(offset + count), start: start))
            offset += count
        }

        guard let workout = Moment(id: MomentID(rawValue: "workout-sunset"), title: "健身后和日落", groups: [gym, sunset]),
              let meal = Moment(id: MomentID(rawValue: "lunch"), title: "午饭", groups: [lunch]),
              let trip = Moment(id: MomentID(rawValue: "tokyo"), title: "东京旅行", groups: tokyo)
        else { throw SampleError.emptyCollection }
        return [workout, meal, trip]
    }

    private func time(_ hour: Int, on day: Date) throws -> Date {
        guard let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day)
        else { throw SampleError.invalidDate }
        return date
    }

    private func group(scene: String, groupIndex: Int, indices: Range<Int>, start: Date, interval: TimeInterval = 1) throws -> PhotoGroup {
        let photos = indices.map { index in
            Photo(id: PhotoID(rawValue: "\(scene)-\(index)"),
                  captureDate: start.addingTimeInterval(TimeInterval(index - indices.lowerBound) * interval),
                  isLivePhoto: false)
        }
        guard let group = PhotoGroup(id: GroupID(rawValue: "\(scene)-group-\(groupIndex)"), photos: photos)
        else { throw SampleError.emptyCollection }
        return group
    }

    private enum SampleError: Error {
        case invalidDate
        case emptyCollection
    }
}
