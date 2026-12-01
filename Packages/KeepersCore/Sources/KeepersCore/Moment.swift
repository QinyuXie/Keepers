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

    public init?(id: MomentID, title: String, groups: [PhotoGroup]) {
        guard !groups.isEmpty else { return nil }
        self.id = id
        self.title = title
        self.groups = groups
    }

    public var photoCount: Int { groups.reduce(0) { $0 + $1.photos.count } }
    public var groupCount: Int { groups.count }

    // Both initializers enforce nonempty arrays, and each group's photos are sorted.
    public var startDate: Date { groups.lazy.map { $0.photos.first!.captureDate }.min()! }
    public var endDate: Date { groups.lazy.map { $0.photos.last!.captureDate }.max()! }
}
