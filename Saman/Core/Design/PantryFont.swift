import SwiftUI

extension Font {
    /// Cormorant Garamond at `size` when Dynamic Type is at the default size.
    /// It scales with `relativeTo`, or with the text style nearest to `size`.
    /// Available weights: .semibold, .bold (others fall back to .bold)
    static func cormorant(
        size: CGFloat,
        weight: Font.Weight = .bold,
        relativeTo textStyle: Font.TextStyle? = nil
    ) -> Font {
        let name: String
        switch weight {
        case .semibold:
            name = "CormorantGaramond-SemiBold"
        case .bold, .heavy, .black:
            name = "CormorantGaramond-Bold"
        default:
            // Fall back to Bold for weights we don't have
            name = "CormorantGaramond-Bold"
        }
        return .custom(name, size: size, relativeTo: textStyle ?? samaanTextStyle(matching: size))
    }

    /// Text style whose default point size is closest to `size`.
    /// 11 → caption2, 12 → caption, 13 → footnote, 14–15 → subheadline, then the nearest larger style.
    static func samaanTextStyle(matching size: CGFloat) -> Font.TextStyle {
        switch size {
        case ..<11.5: return .caption2
        case ..<12.5: return .caption
        case ..<13.5: return .footnote
        case ..<15.5: return .subheadline
        case ..<16.5: return .callout
        case ..<19.5: return .body
        case ..<21.5: return .title3
        case ..<25: return .title2
        case ..<31: return .title
        default: return .largeTitle
        }
    }

    // MARK: - Presets

    /// Brand wordmark — "Samaan Pantry" display (34pt Bold, scales with largeTitle)
    static let pantryWordmark = Font.cormorant(size: 34, weight: .bold, relativeTo: .largeTitle)

    /// Large display headings (28pt Bold, scales with title)
    static let pantryDisplay = Font.cormorant(size: 28, weight: .bold, relativeTo: .title)

    /// Section headers (22pt SemiBold, scales with title2)
    static let pantrySectionHead = Font.cormorant(size: 22, weight: .semibold, relativeTo: .title2)
}
