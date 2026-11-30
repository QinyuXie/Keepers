import Foundation
import KeepersCore
import Testing

private func photo(_ id: String, at seconds: TimeInterval) -> Photo {
    Photo(id: PhotoID(rawValue: id), captureDate: Date(timeIntervalSince1970: seconds), isLivePhoto: false)
}

@Test func emptyCollectionsAreRejected() {
    #expect(PhotoGroup(id: GroupID(rawValue: "g"), photos: []) == nil)
    #expect(Moment(id: MomentID(rawValue: "m"), title: "旅行", groups: []) == nil)
}

@Test func groupSortsByCaptureDateThenID() throws {
    let first = photo("a", at: 1)
    let second = photo("b", at: 1)
    let third = photo("c", at: 3)
    let group = try #require(PhotoGroup(id: GroupID(rawValue: "g"), photos: [third, second, first]))
    #expect(group.photos == [first, second, third])
}

@Test func momentSummarizesAllGroups() throws {
    let early = photo("a", at: 1)
    let late = photo("d", at: 4)
    let laterGroup = try #require(PhotoGroup(id: GroupID(rawValue: "g1"), photos: [late, photo("b", at: 2)]))
    let earlierGroup = try #require(PhotoGroup(id: GroupID(rawValue: "g2"), photos: [photo("c", at: 3), early]))
    let moment = try #require(Moment(id: MomentID(rawValue: "m"), title: "旅行", groups: [laterGroup, earlierGroup]))
    #expect(moment.groupCount == 2)
    #expect(moment.photoCount == 4)
    #expect(moment.startDate == early.captureDate)
    #expect(moment.endDate == late.captureDate)
}

@Test func singlePhotoDefinesBothDates() throws {
    let only = photo("a", at: 1)
    let group = try #require(PhotoGroup(id: GroupID(rawValue: "g"), photos: [only]))
    let moment = try #require(Moment(id: MomentID(rawValue: "m"), title: "午饭", groups: [group]))
    #expect(moment.groupCount == 1)
    #expect(moment.photoCount == 1)
    #expect(moment.startDate == only.captureDate)
    #expect(moment.endDate == only.captureDate)
}
