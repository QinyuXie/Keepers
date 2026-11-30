public struct GroupID: Sendable, Hashable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct PhotoGroup: Sendable, Hashable {
    public let id: GroupID
    public let photos: [Photo]

    public init?(id: GroupID, photos: [Photo]) {
        guard !photos.isEmpty else { return nil }
        self.id = id
        self.photos = photos.sorted {
            ($0.captureDate, $0.id.rawValue) < ($1.captureDate, $1.id.rawValue)
        }
    }
}
