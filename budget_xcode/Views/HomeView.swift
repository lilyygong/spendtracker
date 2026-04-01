import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(filter: #Predicate<Category> { $0.isActive }, sort: \Category.sortOrder)
    private var categories: [Category]

    @Query(sort: \Transaction.date, order: .reverse)
    private var allTransactions: [Transaction]

    @State private var showingAddTransaction = false

    private var currentMonthTransactions: [Transaction] {
        let start = DateHelpers.startOfCurrentMonth()
        return allTransactions.filter { $0.date >= start }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                MonthlyOverviewCard(
                    categories: categories,
                    transactions: currentMonthTransactions
                )

                TransactionInputCard(categories: categories)

                TransactionListCard(
                    transactions: currentMonthTransactions
                )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .navigationTitle("Budget")
    }
    .modelContainer(PreviewContainer.shared)
}
