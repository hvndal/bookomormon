/// What is free: all reading and search, plus timeline and atlas from 1 Nephi through Enos.
public enum Access {
    public static let lastFreeBook = "Enos"

    public static func isFree(book: String) -> Bool {
        guard let index = Books.index(of: book), let last = Books.index(of: lastFreeBook) else { return false }
        return index <= last
    }

    public static func canOpen(book: String, unlocked: Bool) -> Bool {
        unlocked || isFree(book: book)
    }
}

public enum ProductID {
    public static let unlock = "unlock.full"
    public static let casserole = "tip.casserole"
    public static let ward = "supporter.ward"
    public static let stake = "supporter.stake"
    public static let all = [unlock, casserole, ward, stake]

    /// Supporter tiers include the full unlock.
    public static func grantsUnlock(_ id: String) -> Bool { [unlock, ward, stake].contains(id) }
}
