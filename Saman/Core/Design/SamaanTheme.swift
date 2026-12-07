import SwiftUI

extension Color {
    /// Low-stock status color (brass / masala). Maps to accentMasala asset.
    static let samaanBrass = Color.accentMasala
}

// MARK: - Typography

extension Font {
    /// Monospaced quantities and numbers. The point size picks the nearest text style
    /// so the glyphs scale with Dynamic Type. At the default size, 12 and 13 match
    /// caption and footnote; 14 and 18 land on subheadline (15pt) and body (17pt).
    static func samaanMono(_ size: CGFloat) -> Font {
        .system(samaanTextStyle(matching: size), design: .monospaced)
    }
}

// MARK: - Spacing & Radii

enum Samaan {
    enum Space {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }
    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let pill: CGFloat = 100
    }
}

// MARK: - Button Styles

struct SamaanPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PrimaryBody(configuration: configuration)
    }

    private struct PrimaryBody: View {
        let configuration: SamaanPrimaryButtonStyle.Configuration
        @ScaledMetric(relativeTo: .subheadline) private var verticalPadding: CGFloat = 15

        var body: some View {
            configuration.label
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.surfaceDoodh)
                .frame(maxWidth: .infinity)
                .padding(.vertical, verticalPadding)
                .background(
                    configuration.isPressed ? Color.brandSaagDeep : Color.brandSaag,
                    in: RoundedRectangle(cornerRadius: Samaan.Radius.md)
                )
        }
    }
}

struct SamaanSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        SecondaryBody(configuration: configuration)
    }

    private struct SecondaryBody: View {
        let configuration: SamaanSecondaryButtonStyle.Configuration
        @ScaledMetric(relativeTo: .subheadline) private var verticalPadding: CGFloat = 15

        var body: some View {
            configuration.label
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.brandSaag)
                .frame(maxWidth: .infinity)
                .padding(.vertical, verticalPadding)
                .background(Color.brandSaagSoft.opacity(0.2), in: RoundedRectangle(cornerRadius: Samaan.Radius.md))
                .overlay(
                    RoundedRectangle(cornerRadius: Samaan.Radius.md)
                        .stroke(Color.brandSaag.opacity(0.4), lineWidth: 1)
                )
        }
    }
}

// MARK: - View Modifiers

extension View {
    /// Standard warm card background
    func samaanCard(radius: CGFloat = Samaan.Radius.md) -> some View {
        self
            .background(Color.surfaceMalai, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).stroke(Color.borderAkhrotSoft.opacity(0.5), lineWidth: 1))
    }

    /// One line at the default size. Accessibility sizes wrap the full name.
    func samaanNameLineLimit() -> some View {
        modifier(SamaanNameLineLimit())
    }
}

private struct SamaanNameLineLimit: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @ViewBuilder
    func body(content: Content) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            content
        } else {
            content.lineLimit(1)
        }
    }
}
