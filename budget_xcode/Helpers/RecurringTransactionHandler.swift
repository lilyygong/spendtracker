import Foundation
import SwiftData

enum RecurringTransactionHandler {
    static func processRecurring(context: ModelContext, previousMonthKey: String) {
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate<Transaction> { $0.isRecurring }
        )

        guard let allRecurring = try? context.fetch(descriptor) else { return }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"

        let previousMonthTransactions = allRecurring.filter {
            formatter.string(from: $0.date) == previousMonthKey
        }

        for transaction in previousMonthTransactions {
            let copy = Transaction(
                amountCents: transaction.amountCents,
                note: transaction.note,
                date: .now,
                isRecurring: true,
                category: transaction.category
            )
            context.insert(copy)
        }

        if !previousMonthTransactions.isEmpty {
            try? context.save()
            NotificationCenter.default.post(
                name: .recurringTransactionsAdded,
                object: previousMonthTransactions.count
            )
        }
    }
}

extension Notification.Name {
    static let recurringTransactionsAdded = Notification.Name("recurringTransactionsAdded")
}
