/// The books in reading order. The index is used for ordering and for the free tier.
public enum Books {
    public static let all = [
        "1 Nephi", "2 Nephi", "Jacob", "Enos", "Jarom", "Omni", "Words of Mormon",
        "Mosiah", "Alma", "Helaman", "3 Nephi", "4 Nephi", "Mormon", "Ether", "Moroni"
    ]

    public static func index(of name: String) -> Int? { all.firstIndex(of: name) }
}
