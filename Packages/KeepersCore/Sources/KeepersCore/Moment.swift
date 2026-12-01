import Foundation

public struct MomentID: Sendable, Hashable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct Moment: Sendable, Hashable {
    public let id: MomentID
    public let title: String
    public let groups: [PhotoGroup]

    public let startDate: Date
    public let endDate: Date

    public init?(id: MomentID, title: String, groups: [PhotoGroup]) {
        // Each group stores its photos in capture order.
        guard let startDate = groups.lazy.compactMap({ $0.photos.first?.captureDate }).min(),
              let endDate = groups.lazy.compactMap({ $0.photos.last?.captureDate }).max() else { return nil }
        self.startDate = startDate
        self.endDate = endDate
        self.id = id
        self.title = title
        self.groups = groups
    }

    public var photoCount: Int { groups.reduce(0) { $0 + $1.photos.count } }
    public var groupCount: Int { groups.count }
}
