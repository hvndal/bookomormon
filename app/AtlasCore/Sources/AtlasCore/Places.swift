public struct Place: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let summary: String
    /// Position on the relative map, 0...1. Not a real-world location.
    public let x: Double
    public let y: Double
    /// First book in which the place matters, used for the free tier.
    public let firstBook: String

    public static let all: [Place] = [
        .init(id: "northward", name: "Land Northward", summary: "The land beyond the narrow neck.", x: 0.45, y: 0.08, firstBook: "Mosiah"),
        .init(id: "neck", name: "Narrow Neck", summary: "The thin strip joining the two lands.", x: 0.52, y: 0.22, firstBook: "Alma"),
        .init(id: "desolation", name: "Desolation", summary: "The land just north of Bountiful.", x: 0.38, y: 0.29, firstBook: "Alma"),
        .init(id: "bountiful", name: "Bountiful", summary: "Where the people gather at the temple.", x: 0.60, y: 0.33, firstBook: "Alma"),
        .init(id: "zarahemla", name: "Zarahemla", summary: "The central Nephite land, on the River Sidon.", x: 0.48, y: 0.50, firstBook: "Omni"),
        .init(id: "manti", name: "Manti", summary: "Near the head of the Sidon, in the south.", x: 0.57, y: 0.67, firstBook: "Alma"),
        .init(id: "nephi", name: "City of Nephi", summary: "The first settlement, in the southern highlands.", x: 0.40, y: 0.87, firstBook: "2 Nephi")
    ]
}
