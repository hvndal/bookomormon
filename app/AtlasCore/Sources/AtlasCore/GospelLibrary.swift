import Foundation

/// Links to the official study pages, so people can read a chapter in their own language.
/// Nothing from those pages is copied into the app.
public enum GospelLibrary {
    private static let slugs = [
        "1 Nephi": "1-ne", "2 Nephi": "2-ne", "Jacob": "jacob", "Enos": "enos", "Jarom": "jarom",
        "Omni": "omni", "Words of Mormon": "w-of-m", "Mosiah": "mosiah", "Alma": "alma",
        "Helaman": "hel", "3 Nephi": "3-ne", "4 Nephi": "4-ne", "Mormon": "morm", "Ether": "ether",
        "Moroni": "moro"
    ]

    /// The site's language code for an app localisation such as "pt-BR" or "zh-Hant".
    public static func language(for localization: String) -> String {
        if localization.hasPrefix("zh-Hans") { return "zhs" }
        let codes = ["es": "spa", "pt": "por", "ja": "jpn", "ko": "kor", "zh": "zho", "fr": "fra",
                     "de": "deu", "it": "ita", "sv": "swe", "da": "dan", "nb": "nor", "no": "nor",
                     "nl": "nld", "fi": "fin", "pl": "pol", "cs": "ces", "sk": "slk", "sl": "slv",
                     "hr": "hrv", "hu": "hun", "ro": "ron", "el": "ell", "ru": "rus", "uk": "ukr",
                     "tr": "tur", "ar": "ara", "hi": "hin", "id": "ind", "ms": "msa", "th": "tha", "vi": "vie"]
        return codes[String(localization.prefix(2))] ?? "eng"
    }

    public static func chapterURL(book: String, chapter: Int, localization: String) -> URL? {
        guard let slug = slugs[book] else { return nil }
        return URL(string: "https://www.churchofjesuschrist.org/study/scriptures/bofm/\(slug)/\(chapter)?lang=\(language(for: localization))")
    }
}
