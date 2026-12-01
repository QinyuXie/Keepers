public protocol MomentSource: Sendable {
    func recentMoments() async throws -> [Moment]
}
