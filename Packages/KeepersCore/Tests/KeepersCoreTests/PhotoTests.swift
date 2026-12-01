import Foundation
import KeepersCore
import Testing

@Test(arguments: [-90.0, 90.0], [-180.0, 180.0])
func acceptsCoordinateBoundaries(latitude: Double, longitude: Double) throws {
    let coordinate = try #require(Coordinate(latitude: latitude, longitude: longitude))
    #expect(coordinate.latitude == latitude)
    #expect(coordinate.longitude == longitude)
}

@Test(arguments: [(-90.0).nextDown, 90.0.nextUp])
func rejectsLatitudeOutsideRange(_ latitude: Double) {
    #expect(Coordinate(latitude: latitude, longitude: 0) == nil)
}

@Test(arguments: [(-180.0).nextDown, 180.0.nextUp])
func rejectsLongitudeOutsideRange(_ longitude: Double) {
    #expect(Coordinate(latitude: 0, longitude: longitude) == nil)
}

@Test func photoCanHaveNoLocation() {
    let photo = Photo(id: PhotoID(rawValue: "a"), captureDate: .distantPast, isLivePhoto: false)
    #expect(photo.location == nil)
}

@Test func photoEquality() throws {
    let date = Date(timeIntervalSince1970: 1234)
    let location = try #require(Coordinate(latitude: 35, longitude: 139))
    func photo(_ id: String) -> Photo {
        Photo(id: PhotoID(rawValue: id), captureDate: date, location: location, isLivePhoto: true)
    }
    #expect(photo("a") == photo("a"))
    #expect(photo("a") != photo("b"))
}

@Test func coordinateRejectsNaN() {
    #expect(Coordinate(latitude: .nan, longitude: 0) == nil)
    #expect(Coordinate(latitude: 0, longitude: .nan) == nil)
}
