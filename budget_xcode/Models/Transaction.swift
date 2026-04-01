import Foundation
import SwiftData

@Model
class Transaction {
    var id: UUID
    var amountCents: Int
    var note: String
    var date: Date
    var isRecurring: Bool
    var category: Category?

    init(
        id: UUID = UUID(),
        amountCents: Int,
        note: String = "",
        date: Date = .now,
        isRecurring: Bool = false,
        category: Category? = nil
    ) {
        self.id = id
        self.amountCents = amountCents
        self.note = note
        self.date = date
        self.isRecurring = isRecurring
        self.category = category
    }

    var amountFormatted: String {
        CurrencyFormatter.shared.format(cents: amountCents)
    }
}
