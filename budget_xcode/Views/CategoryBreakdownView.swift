import SwiftUI
import SwiftData

struct CategoryBreakdownView: View {
    @Query(filter: #Predicate<Category> { $0.isActive }, sort: \Category.sortOrder)
    private var categories: [Category]

    @Query(sort: \Transaction.date, order: .reverse)
    private var allTransactions: [Transaction]

    @State private var selectedCategory: Category?

    private var currentMonthTransactions: [Transaction] {
        let start = DateHelpers.startOfCurrentMonth()
        return allTransactions.filter { $0.date >= start }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(categories) { category in
                    CategoryCard(
                        category: category,
                        spentCents: spentCents(for: category)
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color(.systemGroupedBackground))
        .sheet(item: $selectedCategory) { category in
            NavigationStack {
                CategoryDetailView(
                    category: category,
                    transactions: transactionsFor(category)
                )
            }
        }
    }

    private func spentCents(for category: Category) -> Int {
        currentMonthTransactions
            .filter { $0.category?.id == category.id }
            .reduce(0) { $0 + $1.amountCents }
    }

    private func transactionsFor(_ category: Category) -> [Transaction] {
        currentMonthTransactions
            .filter { $0.category?.id == category.id }
    }
}

struct CategoryCard: View {
    let category: Category
    let spentCents: Int
    let action: () -> Void

    private var fraction: Double {
        guard category.monthlyBudgetCents > 0 else { return 0 }
        return min(Double(spentCents) / Double(category.monthlyBudgetCents), 1.0)
    }

    private var statusColor: Color {
        switch fraction {
        case ..<0.7: return .green
        case 0.7..<0.9: return .yellow
        default: return .red
        }
    }

    private var remainingCents: Int {
        category.monthlyBudgetCents - spentCents
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(category.emoji)
                        .font(.title2)
                    Text(category.name)
                        .font(.headline)
                    Spacer()
                    Text("\(Int(fraction * 100))%")
                        .font(.subheadline.monospacedDigit())
                        .fontWeight(.semibold)
                        .foregroundStyle(statusColor)
                }

                ProgressView(value: fraction)
                    .tint(statusColor)
                    .animation(.spring(), value: fraction)

                HStack {
                    Text("\(CurrencyFormatter.shared.format(cents: spentCents)) spent")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(CurrencyFormatter.shared.format(cents: remainingCents)) left of \(category.monthlyBudgetFormatted)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .cardStyle()
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(category.name), \(Int(fraction * 100)) percent used, \(CurrencyFormatter.shared.format(cents: remainingCents)) remaining")
    }
}

struct CategoryDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let category: Category
    let transactions: [Transaction]

    var body: some View {
        List {
            if transactions.isEmpty {
                ContentUnavailableView(
                    "No Transactions",
                    systemImage: "tray",
                    description: Text("No spending in \(category.name) this month.")
                )
            } else {
                ForEach(transactions) { transaction in
                    TransactionRow(transaction: transaction)
                }
            }
        }
        .navigationTitle("\(category.emoji) \(category.name)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }
}

#Preview {
    NavigationStack {
        CategoryBreakdownView()
            .navigationTitle("Categories")
    }
    .modelContainer(PreviewContainer.shared)
}
