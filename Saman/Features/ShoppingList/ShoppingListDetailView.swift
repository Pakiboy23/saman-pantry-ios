import SwiftUI
import SwiftData

struct ShoppingListDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.appEnv) private var appEnv
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Item.name) private var allItems: [Item]
    @Bindable var list: ShoppingList
    @State private var showAddItem = false
    @State private var showDeleteConfirm = false
    @State private var restockNote: String?
    @State private var boughtCount = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var pending: [ShoppingListItem] { list.items.filter { !$0.isPurchased }.sorted { ($0.product?.name ?? "") < ($1.product?.name ?? "") } }
    private var purchased: [ShoppingListItem] { list.items.filter { $0.isPurchased }.sorted { ($0.product?.name ?? "") < ($1.product?.name ?? "") } }

    var body: some View {
        List {
            if !pending.isEmpty {
                Section("To Buy (\(pending.count))") {
                    ForEach(pending) { item in ShoppingItemRow(item: item, onToggle: { toggle(item) }) }
                        .onDelete { delete(from: pending, at: $0) }
                }
            }
            if !purchased.isEmpty {
                Section("In Cart (\(purchased.count))") {
                    ForEach(purchased) { item in ShoppingItemRow(item: item, onToggle: { toggle(item) }) }
                        .onDelete { delete(from: purchased, at: $0) }
                }
            }
        }
        .navigationTitle(list.name)
        .heycatchScreen("Shopping List")
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("screenshot.shoppingList")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add Item", systemImage: "plus") { showAddItem = true }
            }
            ToolbarItem(placement: .destructiveAction) {
                Button("Delete List", systemImage: "trash", role: .destructive) {
                    showDeleteConfirm = true
                }
            }
            ToolbarItem(placement: .secondaryAction) {
                Button(list.isCompleted ? "Reopen" : "Mark Complete") {
                    list.isCompleted.toggle()
                    list.markDirty()
                    try? context.save()
                    appEnv.syncNow()
                }
            }
        }
        .sheet(isPresented: $showAddItem) { AddShoppingListItemView(list: list) }
        .confirmationDialog(
            "Delete \(list.name)?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                appEnv.deleteRecord(list, table: "shopping_lists", id: list.id)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        }
        .overlay {
            if list.items.isEmpty {
                ContentUnavailableView("Empty List", systemImage: "cart",
                    description: Text("Tap + to add items."))
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let restockNote {
                RestockConfirmation(text: restockNote)
                    .padding(.horizontal, Samaan.Space.md)
                    .padding(.bottom, Samaan.Space.sm)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
        }
        .sensoryFeedback(.success, trigger: boughtCount)
    }

    /// Shows the restock that "mark bought" just made, so the loop's payoff is
    /// visible. VoiceOver hears it too. Hides itself after a few seconds.
    private func confirmRestock(of pantryItem: Item) {
        let note = "\(pantryItem.name) restocked: \(pantryItem.quantity) \(pantryItem.unit)"
        withAnimation(.easeOut(duration: 0.2)) { restockNote = note }
        AccessibilityNotification.Announcement(note).post()
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            guard restockNote == note else { return }
            withAnimation(.easeIn(duration: 0.2)) { restockNote = nil }
        }
    }

    private func toggle(_ item: ShoppingListItem) {
        let wasPurchased = item.isPurchased
        item.isPurchased.toggle()
        item.markDirty()
        // Close the core loop: buying an item restocks the matching pantry item;
        // un-checking reverses it so the count can't drift.
        if !wasPurchased && item.isPurchased {
            Analytics.track(.listItemBought)
            boughtCount += 1
            let pantryMatch = PantryRestock.matchingItem(in: allItems, for: item)
            if pantryMatch != nil {
                Analytics.track(.pantryRestocked)
            }
            PantryRestock.apply(items: allItems, for: item, by: item.quantity)
            if let pantryMatch { confirmRestock(of: pantryMatch) }
        } else if wasPurchased && !item.isPurchased {
            PantryRestock.apply(items: allItems, for: item, by: -item.quantity)
        }
        // Auto-complete list when all items are purchased
        if list.items.allSatisfy(\.isPurchased) { list.isCompleted = true; list.markDirty() }
        try? context.save()
        appEnv.syncNow()
    }

    private func delete(from items: [ShoppingListItem], at offsets: IndexSet) {
        for i in offsets {
            appEnv.deleteRecord(items[i], table: "shopping_list_items", id: items[i].id)
        }
    }
}

// MARK: - Row

private struct ShoppingItemRow: View {
    let item: ShoppingListItem
    let onToggle: () -> Void

    private var name: String { item.product?.name ?? "Unknown" }

    var body: some View {
        // The whole row is the control: a bigger target, and VoiceOver hears the
        // item and its state as one element instead of a bare "circle, button".
        Button(action: onToggle) {
            HStack(spacing: 12) {
                Image(systemName: item.isPurchased ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isPurchased ? Color.brandSaag : Color.inkKohlSoft)
                    .font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .strikethrough(item.isPurchased)
                        .foregroundStyle(item.isPurchased ? Color.inkKohlSoft : Color.inkKohl)
                    HStack {
                        Text("\(item.quantity) \(item.unit)").font(.caption)
                        if let price = item.estimatedPrice {
                            Text("·").font(.caption)
                            Text(price, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                                .font(.caption)
                        }
                    }
                    .foregroundStyle(Color.inkKohlSoft)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name), \(item.quantity) \(item.unit)")
        .accessibilityValue(item.isPurchased ? "In cart" : "To buy")
        .accessibilityHint(item.isPurchased ? "Moves it back to To Buy" : "Marks it bought")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Restock confirmation

private struct RestockConfirmation: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "checkmark.circle.fill")
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Color.inkKohl)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.surfaceMalai, in: RoundedRectangle(cornerRadius: Samaan.Radius.md))
            .overlay(RoundedRectangle(cornerRadius: Samaan.Radius.md).stroke(Color.brandSaag.opacity(0.4), lineWidth: 1))
            .accessibilityHidden(true) // announced once via AccessibilityNotification
    }
}
