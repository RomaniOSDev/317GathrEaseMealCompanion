import SwiftUI

struct ChecklistView: View {
    @EnvironmentObject private var store: AppDataStore
    @ObservedObject var viewModel: KitchenViewModel

    var body: some View {
        VStack(spacing: 0) {
            if !store.groceryItems.isEmpty {
                HStack(spacing: 10) {
                    Button {
                        store.mergeDuplicateGroceryItems()
                    } label: {
                        Label("Merge duplicates", systemImage: "arrow.triangle.merge")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color("AppSurface")))
                    }
                    Spacer()
                    Text("\(store.groceryItems.filter(\.buyToday).count) buy today")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Color("AppAccent"))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 6)
            }

            if store.groceryItems.isEmpty {
                Spacer()
                EmptyStateView(
                    symbol: "cart.fill",
                    message: "Start your list by adding grocery items!"
                )
                Spacer()
            } else {
                List {
                    let buyToday = store.groceryItems.filter { $0.buyToday && !$0.completed }
                    if !buyToday.isEmpty {
                        Section {
                            ForEach(buyToday) { item in
                                itemRow(item)
                            }
                        } header: {
                            Text("Buy Today")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(Color("AppPrimary"))
                                .textCase(nil)
                        }
                    }

                    ForEach(orderedCategories, id: \.self) { category in
                        let items = store.groceryItems.filter {
                            $0.category == category && !($0.buyToday && !$0.completed)
                        }
                        if !items.isEmpty {
                            Section {
                                ForEach(items) { item in
                                    itemRow(item)
                                }
                            } header: {
                                Text(category)
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color("AppAccent"))
                                    .textCase(nil)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.insetGrouped)
                .scrollDismissesKeyboard(.interactively)
            }

            HStack(spacing: 10) {
                Button {
                    viewModel.resetItemForm()
                    viewModel.showAddItem = true
                } label: {
                    Label("Add Item", systemImage: "plus.circle.fill")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color("AppPrimary")))
                }

                Button {
                    viewModel.newCategoryName = ""
                    viewModel.showAddCategory = true
                } label: {
                    Label("Category", systemImage: "folder.badge.plus")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color("AppSurface")))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color("AppAccent").opacity(0.5), lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .dismissKeyboardOnTap()
        .sheet(isPresented: $viewModel.showAddItem) {
            addItemSheet
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $viewModel.showAddCategory) {
            addCategorySheet
                .preferredColorScheme(.dark)
        }
    }

    private func itemRow(_ item: GroceryItem) -> some View {
        HStack(spacing: 12) {
            Button {
                store.toggleGroceryItem(item.id)
            } label: {
                Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(item.completed ? Color("AppPrimary") : Color("AppTextSecondary"))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 16, design: .rounded))
                    .foregroundStyle(item.completed ? Color("AppTextSecondary") : Color("AppTextPrimary"))
                    .strikethrough(item.completed, color: Color("AppTextSecondary"))
                if item.buyToday {
                    Text("Buy today")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color("AppPrimary"))
                }
            }
            Spacer()
        }
        .listRowBackground(Color("AppSurface").opacity(0.92))
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                store.deleteGroceryItem(item.id)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading) {
            Button {
                store.toggleBuyToday(item.id)
            } label: {
                Label(item.buyToday ? "Unset today" : "Buy today", systemImage: "cart.fill")
            }
            .tint(Color("AppPrimary"))
        }
    }

    private var orderedCategories: [String] {
        let defaults = GroceryCategory.allCases.map(\.rawValue)
        let extras = store.categories.filter { !defaults.contains($0) }
        return defaults + extras
    }

    private var addItemSheet: some View {
        NavigationStack {
            Form {
                Section("Item") {
                    TextField("Ingredient name", text: $viewModel.newItemName)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .tint(Color("AppPrimary"))
                    Toggle("Buy today", isOn: $viewModel.newItemBuyToday)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .tint(Color("AppPrimary"))
                }
                Section("Category") {
                    Picker("Category", selection: $viewModel.selectedCategory) {
                        ForEach(orderedCategories, id: \.self) { category in
                            Text(category)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .tag(category)
                        }
                    }
                    .pickerStyle(.inline)
                    .tint(Color("AppPrimary"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Add Grocery")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        KeyboardDismiss.hide()
                        viewModel.showAddItem = false
                    }
                    .foregroundStyle(Color("AppAccent"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        KeyboardDismiss.hide()
                        store.addGroceryItem(
                            name: viewModel.newItemName,
                            categoryRaw: viewModel.selectedCategory,
                            buyToday: viewModel.newItemBuyToday
                        )
                        viewModel.showAddItem = false
                    }
                    .foregroundStyle(Color("AppPrimary"))
                    .disabled(viewModel.newItemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .presentationDetents([.medium])
        }
    }

    private var addCategorySheet: some View {
        NavigationStack {
            Form {
                Section("New Category") {
                    TextField("Category name", text: $viewModel.newCategoryName)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .tint(Color("AppPrimary"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Add Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        KeyboardDismiss.hide()
                        viewModel.showAddCategory = false
                    }
                    .foregroundStyle(Color("AppAccent"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        KeyboardDismiss.hide()
                        store.addCategory(viewModel.newCategoryName)
                        viewModel.showAddCategory = false
                    }
                    .foregroundStyle(Color("AppPrimary"))
                    .disabled(viewModel.newCategoryName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .presentationDetents([.medium])
        }
    }
}
