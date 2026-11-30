import Foundation
import KeepersCore
import Testing

@Test func placeholderPreservesID() {
    let id = UUID()
    #expect(Placeholder(id: id).id == id)
}
