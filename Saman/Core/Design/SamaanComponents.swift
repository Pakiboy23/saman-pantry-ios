import SwiftUI

// MARK: - Low Stock Alert Banner

struct LowStockBanner: View {
    let count: Int

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Color.accentAnaar)
                .font(.subheadline)
            Text("\(count) item\(count == 1 ? "" : "s") \(count == 1 ? "needs" : "need") restocking.")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Color.accentAnaar)
                .multilineTextAlignment(.leading)
            Spacer()
        }
        .padding(12)
        .background(Color.accentAnaar.opacity(0.08), in: RoundedRectangle(cornerRadius: Samaan.Radius.md))
        .overlay(RoundedRectangle(cornerRadius: Samaan.Radius.md).stroke(Color.accentAnaar.opacity(0.25), lineWidth: 1))
        .padding(.horizontal, Samaan.Space.md)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Section Header (Running low / Well stocked)

struct SamaanSectionHeader: View {
    let title: String
    let color: Color

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 8) {
            Text(title.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundStyle(color)
                .kerning(dynamicTypeSize.isAccessibilitySize ? 0 : 0.8)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
                .fixedSize(horizontal: !dynamicTypeSize.isAccessibilitySize, vertical: true)
                // Read "Running low", not spelled-out caps, and show up in the headings rotor.
                .accessibilityLabel(title)
                .accessibilityAddTraits(.isHeader)
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(color.opacity(0.2))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Samaan.Space.md)
        .padding(.top, 12)
        .padding(.bottom, 4)
    }
}

// MARK: - Item Card

struct ItemCard: View {
    let item: Item

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title2) private var iconTile: CGFloat = 46

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 12) {
                    emojiTile
                    nameBlock
                    quantityBlock
                }
            } else {
                HStack(spacing: 12) {
                    emojiTile
                    nameBlock
                    Spacer(minLength: 8)
                    quantityBlock
                }
            }
        }
        .padding(12)
        .samaanCard()
    }

    private var emojiTile: some View {
        Text(item.emoji)
            .font(.title2)
            .frame(width: iconTile, height: iconTile)
            .background(Color.surfaceAtta, in: RoundedRectangle(cornerRadius: 10))
            .accessibilityHidden(true)
    }

    private var nameBlock: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(item.name)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.inkKohl)
                .samaanNameLineLimit()
            if item.isExpired {
                Text("Expired")
                    .font(.caption)
                    .foregroundStyle(Color.accentAnaar)
            } else if item.isExpiringSoon {
                Text("Expiring soon")
                    .font(.caption)
                    .foregroundStyle(Color.accentMasala)
            }
        }
    }

    private var quantityBlock: some View {
        VStack(alignment: dynamicTypeSize.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
            HStack(spacing: 4) {
                Text(item.stockStatus.dot)
                    .font(.caption2)
                    .foregroundStyle(item.stockStatus.color)
                    .accessibilityLabel(item.stockStatus.accessibilityLabel)
                Text("\(item.quantity)")
                    .font(.samaanMono(18).weight(.semibold))
                    .foregroundStyle(item.stockStatus.color)
            }
            Text(item.unit)
                .font(.caption2)
                .foregroundStyle(Color.inkKohlSoft)
        }
    }
}

// MARK: - Scanner Corner Brackets

struct ScannerCornerBrackets: View {
    var color: Color = .brandSaag
    var bracketSize: CGFloat = 28
    var strokeWidth: CGFloat = 3
    var inset: CGFloat = 72

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let s = bracketSize

            ZStack {
                // Top-left
                cornerPath(from: CGPoint(x: inset, y: inset + s),
                           corner: CGPoint(x: inset, y: inset),
                           to: CGPoint(x: inset + s, y: inset))
                // Top-right
                cornerPath(from: CGPoint(x: w - inset - s, y: inset),
                           corner: CGPoint(x: w - inset, y: inset),
                           to: CGPoint(x: w - inset, y: inset + s))
                // Bottom-left
                cornerPath(from: CGPoint(x: inset, y: h - inset - s),
                           corner: CGPoint(x: inset, y: h - inset),
                           to: CGPoint(x: inset + s, y: h - inset))
                // Bottom-right
                cornerPath(from: CGPoint(x: w - inset - s, y: h - inset),
                           corner: CGPoint(x: w - inset, y: h - inset),
                           to: CGPoint(x: w - inset, y: h - inset - s))
            }
        }
    }

    private func cornerPath(from: CGPoint, corner: CGPoint, to: CGPoint) -> some View {
        Path { p in
            p.move(to: from)
            p.addLine(to: corner)
            p.addLine(to: to)
        }
        .stroke(color, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round))
    }
}

// MARK: - Swipe to delete (ScrollView cards)

/// Reveals a trailing delete control on a custom card row. `List.swipeActions`
/// is unavailable on the pantry / lists / recipes `ScrollView` surfaces, and
/// long-press context menus are not discoverable enough for P3-07.
struct SamaanSwipeToDelete<Content: View>: View {
    let id: UUID
    @Binding var openID: UUID?
    let onDelete: () -> Void
    let content: Content

    @State private var offset: CGFloat = 0
    @ScaledMetric(relativeTo: .body) private var revealWidth: CGFloat = 76

    init(
        id: UUID,
        openID: Binding<UUID?>,
        onDelete: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.id = id
        self._openID = openID
        self.onDelete = onDelete
        self.content = content()
    }

    var body: some View {
        ZStack(alignment: .trailing) {
            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color.surfaceDoodh)
                    .frame(width: revealWidth)
                    .frame(maxHeight: .infinity)
                    .background(Color.accentAnaar, in: RoundedRectangle(cornerRadius: Samaan.Radius.md))
                    .accessibilityLabel("Delete")
            }
            .buttonStyle(.plain)
            .accessibilityHidden(offset > -revealWidth / 2)

            content
                .offset(x: offset)
                .simultaneousGesture(swipeGesture)
        }
        .clipped()
        .onChange(of: openID) { _, newValue in
            guard newValue != id else { return }
            withAnimation(.spring(response: 0.28)) { offset = 0 }
        }
        .accessibilityAction(named: "Delete", onDelete)
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 24, coordinateSpace: .local)
            .onChanged { value in
                let dx = value.translation.width
                let dy = value.translation.height
                guard abs(dx) > abs(dy) else { return }
                let base: CGFloat = openID == id ? -revealWidth : 0
                offset = min(0, max(-revealWidth, base + dx))
            }
            .onEnded { value in
                let dx = value.predictedEndTranslation.width
                let shouldOpen = dx < -revealWidth * 0.45 || offset < -revealWidth * 0.5
                withAnimation(.spring(response: 0.28)) {
                    if shouldOpen {
                        offset = -revealWidth
                        openID = id
                    } else {
                        offset = 0
                        if openID == id { openID = nil }
                    }
                }
            }
    }
}

// MARK: - Empty State

struct SamaanEmptyState: View {
    let emoji: String
    let title: String
    let message: String

    @ScaledMetric(relativeTo: .largeTitle) private var emojiSize: CGFloat = 48

    var body: some View {
        VStack(spacing: 12) {
            Text(emoji).font(.system(size: emojiSize))
            Text(title)
                .font(.pantrySectionHead)
                .foregroundStyle(Color.inkKohl)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.inkKohlSoft)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
        .padding(.horizontal, 32)
    }
}

// MARK: - Legal links (Auth, Settings, paywall)

/// Privacy, Terms, and Support using `Config` URLs. Shown without login on
/// `AuthView` and on the paywall so Review can open the EULA in-binary.
struct SamaanLegalLinks: View {
    var includeSupport: Bool = true

    var body: some View {
        HStack(spacing: 6) {
            legalLink("Privacy Policy", Config.privacyPolicyURL)
            separator
            legalLink("Terms of Use", Config.termsOfUseURL)
            if includeSupport {
                separator
                legalLink("Support", Config.supportURL)
            }
        }
        .font(.caption)
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .contain)
    }

    private var separator: some View {
        Text("·").foregroundStyle(Color.inkKohlSoft)
    }

    @ViewBuilder
    private func legalLink(_ title: String, _ urlString: String) -> some View {
        if let url = URL(string: urlString) {
            Link(title, destination: url)
                .foregroundStyle(Color.brandSaag)
                .tint(Color.brandSaag)
                .accessibilityLabel(title)
        }
    }
}
