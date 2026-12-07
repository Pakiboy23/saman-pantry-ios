import SwiftUI
import SwiftData

struct InventoryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.appEnv) private var appEnv
    @Query(sort: \Item.name) private var items: [Item]
    @State private var showAdd = false
    @State private var showSettings = false
    @State private var pendingDeleteItem: Item?
    @State private var openSwipeID: UUID?

    // MARK: - Derived

    private var lowItems:     [Item] { items.filter { $0.stockStatus.isAttention } }
    private var stockedItems: [Item] { items.filter { !$0.stockStatus.isAttention } }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: []) {
                    if !lowItems.isEmpty {
                        SamaanSectionHeader(title: "Running low", color: .accentAnaar)
                        ForEach(lowItems) { item in
                            SamaanSwipeToDelete(id: item.id, openID: $openSwipeID) {
                                pendingDeleteItem = item
                            } content: {
                                NavigationLink(destination: ItemDetailView(item: item)) {
                                    ItemCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, Samaan.Space.md)
                            .padding(.top, 8)
                            .contextMenu {
                                Button(role: .destructive) { pendingDeleteItem = item } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }

                    if !stockedItems.isEmpty {
                        SamaanSectionHeader(title: "Well stocked", color: .brandSaag)
                        ForEach(stockedItems) { item in
                            SamaanSwipeToDelete(id: item.id, openID: $openSwipeID) {
                                pendingDeleteItem = item
                            } content: {
                                NavigationLink(destination: ItemDetailView(item: item)) {
                                    ItemCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, Samaan.Space.md)
                            .padding(.top, 8)
                            .contextMenu {
                                Button(role: .destructive) { pendingDeleteItem = item } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }

                    if items.isEmpty {
                        VStack(spacing: 16) {
                            SamaanEmptyState(
                                emoji: "🛒",
                                title: "Nothing here yet",
                                message: "Tap + to add your first item."
                            )
                            Button("Add desi staples") {
                                DesiStaples.seed(into: context) { appEnv.syncNow() }
                            }
                            .buttonStyle(SamaanSecondaryButtonStyle())
                            .padding(.horizontal, Samaan.Space.md)
                        }
                    }

                    Spacer(minLength: 32)
                }
            }
            .background(Color.surfaceDoodh)
            .scrollContentBackground(.hidden)
            .accessibilityIdentifier("screenshot.pantry")
            .heycatchScreen("Pantry")
            .navigationTitle("Pantry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Settings", systemImage: "gearshape") { showSettings = true }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Add item", systemImage: "plus") { showAdd = true }
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                if !lowItems.isEmpty {
                    LowStockBanner(count: lowItems.count)
                        .padding(.top, 8)
                        .padding(.bottom, 4)
                        .background(Color.surfaceDoodh)
                }
            }
            .sheet(isPresented: $showAdd) { AddItemView() }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .confirmationDialog(
                "Delete \(pendingDeleteItem?.name ?? "item")?",
                isPresented: Binding(
                    get: { pendingDeleteItem != nil },
                    set: { if !$0 { pendingDeleteItem = nil } }
                ),
                titleVisibility: .visible,
                presenting: pendingDeleteItem
            ) { item in
                Button("Delete", role: .destructive) {
                    appEnv.deleteRecord(item, table: "items", id: item.id)
                    pendingDeleteItem = nil
                }
                Button("Cancel", role: .cancel) { pendingDeleteItem = nil }
            }
        }
    }
}

#Preview { InventoryView().modelContainer(.preview) }
