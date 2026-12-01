import Foundation

/// Uses UTC calendar days relative to the supplied reference date.
/// The scene-index photo ID format (for example, tokyo-120) is for sample data only.
public struct SampleMomentSource: MomentSource {
    private let referenceDate: Date

    public init(referenceDate: Date) {
        self.referenceDate = referenceDate
    }

    public func recentMoments() async throws -> [Moment] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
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

        let gym = try group(scene: "gym", groupIndex: 0, indices: 0..<8, start: today.addingTimeInterval(15 * 3600))
        let sunset = try group(scene: "sunset", groupIndex: 0, indices: 0..<28, start: today.addingTimeInterval(18 * 3600))
        let lunch = try group(scene: "lunch", groupIndex: 0, indices: 0..<11, start: yesterday.addingTimeInterval(12 * 3600))

        var tokyo: [PhotoGroup] = []
        var offset = 0
        for index in 0..<36 {
            let count = index < 14 ? 24 : 23
            // Five groups per day, with the final six on November 9.
            let day = min(index / 5, 6)
            let hour = 9 + index - day * 5
            let start = tripStart.addingTimeInterval(TimeInterval((day * 24 + hour) * 3600))
            tokyo.append(try group(scene: "tokyo", groupIndex: index, indices: offset..<(offset + count), start: start))
            offset += count
        }

        guard let workout = Moment(id: MomentID(rawValue: "workout-sunset"), title: "健身后和日落", groups: [gym, sunset]),
              let meal = Moment(id: MomentID(rawValue: "lunch"), title: "午饭", groups: [lunch]),
              let trip = Moment(id: MomentID(rawValue: "tokyo"), title: "东京旅行", groups: tokyo)
        else { throw SampleError.emptyCollection }
        return [workout, meal, trip]
    }

    private func group(scene: String, groupIndex: Int, indices: Range<Int>, start: Date) throws -> PhotoGroup {
        let photos = indices.map { index in
            Photo(id: PhotoID(rawValue: "\(scene)-\(index)"),
                  captureDate: start.addingTimeInterval(TimeInterval(index - indices.lowerBound)),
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
