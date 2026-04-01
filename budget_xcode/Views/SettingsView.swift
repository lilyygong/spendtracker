import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Category.sortOrder)
    private var categories: [Category]

    @Query(sort: \Transaction.date, order: .reverse)
    private var allTransactions: [Transaction]

    @State private var showingResetConfirmation = false
    @State private var showingAddCategory = false
    @State private var editingCategory: Category?
    @State private var showingExportSheet = false
    @State private var csvURL: URL?

    var body: some View {
        List {
            // MARK: - Categories
            Section("Categories") {
                ForEach(categories) { category in
                    Button {
                        editingCategory = category
                    } label: {
                        HStack(spacing: 10) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(category.color)
                                .frame(width: 4, height: 28)
                            Text(category.emoji)
                            VStack(alignment: .leading) {
                                Text(category.name)
                                    .foregroundStyle(.primary)
                                Text(category.monthlyBudgetFormatted)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if !category.isActive {
                                Text("Inactive")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Capsule().fill(Color(.tertiarySystemGroupedBackground)))
                            }
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.quaternary)
                        }
                    }
                }

                Button {
                    showingAddCategory = true
                } label: {
                    Label("Add Category", systemImage: "plus.circle.fill")
                }
            }

            // MARK: - Data
            Section("Data") {
                Button {
                    exportCSV()
                } label: {
                    Label("Export Transactions as CSV", systemImage: "square.and.arrow.up")
                }

                Button(role: .destructive) {
                    showingResetConfirmation = true
                } label: {
                    Label("Reset Current Month", systemImage: "arrow.counterclockwise")
                }
            }

            // MARK: - About
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .confirmationDialog(
            "Reset Current Month",
            isPresented: $showingResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete All Transactions This Month", role: .destructive) {
                resetMonth()
            }
        } message: {
            Text("This will delete all transactions from this month. Categories and budgets will be kept. This cannot be undone.")
        }
        .sheet(item: $editingCategory) { category in
            EditCategoryView(category: category)
        }
        .sheet(isPresented: $showingAddCategory) {
            AddCategoryView()
        }
        .sheet(isPresented: $showingExportSheet) {
            if let url = csvURL {
                ShareSheet(url: url)
            }
        }
    }

    private func resetMonth() {
        let start = DateHelpers.startOfCurrentMonth()
        let monthTransactions = allTransactions.filter { $0.date >= start }
        for transaction in monthTransactions {
            modelContext.delete(transaction)
        }
    }

    private func exportCSV() {
        var csv = "Date,Category,Note,Amount,Recurring\n"
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short

        for transaction in allTransactions {
            let date = dateFormatter.string(from: transaction.date)
            let category = transaction.category?.name ?? "Unknown"
            let note = transaction.note.replacingOccurrences(of: ",", with: ";")
            let amount = String(format: "%.2f", Double(transaction.amountCents) / 100.0)
            let recurring = transaction.isRecurring ? "Yes" : "No"
            csv += "\(date),\(category),\(note),\(amount),\(recurring)\n"
        }

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("budget_export.csv")
        try? csv.write(to: tempURL, atomically: true, encoding: .utf8)
        csvURL = tempURL
        showingExportSheet = true
    }
}

// MARK: - Edit Category

struct EditCategoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var category: Category

    @State private var budgetText: String = ""
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text(category.emoji)
                            .font(.largeTitle)
                        Text(category.name)
                            .font(.title2)
                            .fontWeight(.semibold)
                    }
                }

                Section("Monthly Budget") {
                    HStack {
                        Text("$")
                        TextField("0", text: $budgetText)
                            .keyboardType(.decimalPad)
                    }
                }

                Section {
                    Toggle("Active", isOn: $category.isActive)
                }

                Section {
                    Button("Delete Category", role: .destructive) {
                        showDeleteConfirmation = true
                    }
                }
            }
            .navigationTitle("Edit Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        if let cents = CurrencyFormatter.shared.parseToCents(budgetText) {
                            category.monthlyBudgetCents = cents
                        }
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                budgetText = String(format: "%.2f", Double(category.monthlyBudgetCents) / 100.0)
            }
            .confirmationDialog("Delete Category", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    modelContext.delete(category)
                    dismiss()
                }
            } message: {
                Text("This will also delete all transactions in this category.")
            }
        }
    }
}

// MARK: - Add Category

struct AddCategoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Category.sortOrder)
    private var existingCategories: [Category]

    @State private var name = ""
    @State private var emoji = "📦"
    @State private var colorHex = "ADB5BD"
    @State private var budgetText = ""

    private var unusedPredefined: [Category.Predefined] {
        let existingNames = Set(existingCategories.map(\.name))
        return Category.predefined.filter { !existingNames.contains($0.name) }
    }

    var body: some View {
        NavigationStack {
            Form {
                if !unusedPredefined.isEmpty {
                    Section("Quick Add") {
                        ForEach(unusedPredefined) { (item: Category.Predefined) in
                            Button {
                                name = item.name
                                emoji = item.emoji
                                colorHex = item.colorHex
                            } label: {
                                HStack {
                                    Text(item.emoji)
                                    Text(item.name)
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    if name == item.name {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(Color.accentColor)
                                    }
                                }
                            }
                        }
                    }
                }

                Section("Custom") {
                    TextField("Name", text: $name)
                    TextField("Emoji", text: $emoji)
                }

                Section("Monthly Budget") {
                    HStack {
                        Text("$")
                        TextField("0", text: $budgetText)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("Add Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        let cents = CurrencyFormatter.shared.parseToCents(budgetText) ?? 0
                        let category = Category(
                            name: name,
                            emoji: emoji,
                            colorHex: colorHex,
                            monthlyBudgetCents: cents,
                            sortOrder: existingCategories.count
                        )
                        modelContext.insert(category)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    NavigationStack {
        SettingsView()
            .navigationTitle("Settings")
    }
    .modelContainer(PreviewContainer.shared)
}
