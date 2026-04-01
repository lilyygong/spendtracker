import SwiftData
import Foundation

@MainActor
enum PreviewContainer {
    static var shared: ModelContainer {
        let schema = Schema([Category.self, Transaction.self, UserProfile.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])

        let groceries = Category(
            name: "Groceries", emoji: "🛒", colorHex: "51CF66",
            monthlyBudgetCents: 50000, sortOrder: 0
        )
        let dining = Category(
            name: "Food & Dining", emoji: "🍔", colorHex: "FFA94D",
            monthlyBudgetCents: 30000, sortOrder: 1
        )
        let entertainment = Category(
            name: "Entertainment", emoji: "🎬", colorHex: "845EF7",
            monthlyBudgetCents: 15000, sortOrder: 2
        )
        let transport = Category(
            name: "Transport", emoji: "🚗", colorHex: "FF6B6B",
            monthlyBudgetCents: 20000, sortOrder: 3
        )

        let context = container.mainContext
        [groceries, dining, entertainment, transport].forEach { context.insert($0) }

        let transactions: [Transaction] = [
            Transaction(amountCents: 4532, note: "Trader Joe's", date: .now, category: groceries),
            Transaction(amountCents: 2100, note: "Coffee shop", date: .now, category: dining),
            Transaction(amountCents: 1599, note: "Netflix", date: .now, isRecurring: true, category: entertainment),
            Transaction(
                amountCents: 8750, note: "Weekly groceries",
                date: Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now,
                category: groceries
            ),
            Transaction(
                amountCents: 3500, note: "Uber",
                date: Calendar.current.date(byAdding: .day, value: -2, to: .now) ?? .now,
                category: transport
            ),
        ]
        transactions.forEach { context.insert($0) }

        return container
    }
}
