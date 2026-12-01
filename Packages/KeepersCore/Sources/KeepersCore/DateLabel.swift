import Foundation

public func dateLabel(for moment: Moment, referenceDate: Date, calendar: Calendar) -> String {
    let start = moment.startDate
    let end = moment.endDate
    let startLabel = "\(calendar.component(.month, from: start))月\(calendar.component(.day, from: start))日"

    if calendar.isDate(start, inSameDayAs: end) {
        if calendar.isDate(start, inSameDayAs: referenceDate) { return "今天" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: referenceDate)),
           calendar.isDate(start, inSameDayAs: yesterday) { return "昨天" }
        return startLabel
    }

    let endDay = "\(calendar.component(.day, from: end))日"
    if calendar.isDate(start, equalTo: end, toGranularity: .month) {
        return "\(startLabel)–\(endDay)"
    }
    let endLabel = "\(calendar.component(.month, from: end))月\(endDay)"
    if calendar.isDate(start, equalTo: end, toGranularity: .year) {
        return "\(startLabel)–\(endLabel)"
    }
    return "\(calendar.component(.year, from: start))年\(startLabel)–\(calendar.component(.year, from: end))年\(endLabel)"
}
