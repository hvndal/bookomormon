import Foundation

/// Decides when to show the quiet "leave a review" card.
public struct ReviewReminder: Codable, Equatable, Sendable {
    public var firstOpen: Date?
    public var activeDays: Set<String> = []
    public var dismissals = 0
    public var hiddenUntil: Date?
    public var openedReviewPage = false

    public static let minimumActiveDays = 3
    public static let maximumDismissals = 2
    public static let snooze: TimeInterval = 30 * 24 * 60 * 60

    public init() {}

    public mutating func recordOpen(at date: Date, calendar: Calendar = .current) {
        if firstOpen == nil { firstOpen = date }
        guard activeDays.count < Self.minimumActiveDays else { return }
        let d = calendar.dateComponents([.year, .month, .day], from: date)
        activeDays.insert("\(d.year ?? 0)-\(d.month ?? 0)-\(d.day ?? 0)")
    }

    public func shouldShow(at date: Date) -> Bool {
        if openedReviewPage || dismissals >= Self.maximumDismissals { return false }
        if let hiddenUntil, date < hiddenUntil { return false }
        return activeDays.count >= Self.minimumActiveDays
    }

    public mutating func dismiss(at date: Date) {
        dismissals += 1
        hiddenUntil = date.addingTimeInterval(Self.snooze)
    }
}
