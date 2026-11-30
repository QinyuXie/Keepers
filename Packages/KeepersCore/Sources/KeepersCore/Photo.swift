import Foundation

public struct PhotoID: Sendable, Hashable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct Coordinate: Sendable, Hashable {
    public let latitude: Double
    public let longitude: Double

    public init?(latitude: Double, longitude: Double) {
        guard (-90.0...90.0).contains(latitude),
              (-180.0...180.0).contains(longitude) else { return nil }
        self.latitude = latitude
        self.longitude = longitude
    }
}

public struct Photo: Sendable, Hashable {
    public let id: PhotoID
    public let captureDate: Date
    public let location: Coordinate?
    public let isLivePhoto: Bool

    public init(id: PhotoID, captureDate: Date, location: Coordinate? = nil, isLivePhoto: Bool) {
        self.id = id
        self.captureDate = captureDate
        self.location = location
        self.isLivePhoto = isLivePhoto
    }
}
