import Foundation
import SwiftData
import SwiftUI

@Model
class Category {
    var id: UUID
    var name: String
    var emoji: String
    var colorHex: String
    var monthlyBudgetCents: Int
    var isActive: Bool
    var sortOrder: Int

    @Relationship(deleteRule: .cascade, inverse: \Transaction.category)
    var transactions: [Transaction] = []

    init(
        id: UUID = UUID(),
        name: String,
        emoji: String,
        colorHex: String,
        monthlyBudgetCents: Int = 0,
        isActive: Bool = true,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.colorHex = colorHex
        self.monthlyBudgetCents = monthlyBudgetCents
        self.isActive = isActive
        self.sortOrder = sortOrder
    }

    var color: Color {
        Color(hex: colorHex)
    }

    var monthlyBudgetFormatted: String {
        CurrencyFormatter.shared.format(cents: monthlyBudgetCents)
    }

    func spentCents(in transactions: [Transaction]) -> Int {
        transactions
            .filter { $0.category?.id == self.id }
            .reduce(0) { $0 + $1.amountCents }
    }

    struct Predefined: Identifiable {
        var id: String { name }
        let name: String
        let emoji: String
        let colorHex: String
    }

    static let predefined: [Predefined] = [
        Predefined(name: "Housing", emoji: "🏠", colorHex: "5B7FFF"),
        Predefined(name: "Transport", emoji: "🚗", colorHex: "FF6B6B"),
        Predefined(name: "Food & Dining", emoji: "🍔", colorHex: "FFA94D"),
        Predefined(name: "Groceries", emoji: "🛒", colorHex: "51CF66"),
        Predefined(name: "Health", emoji: "💊", colorHex: "FF6B9D"),
        Predefined(name: "Entertainment", emoji: "🎬", colorHex: "845EF7"),
        Predefined(name: "Clothing", emoji: "👗", colorHex: "F06595"),
        Predefined(name: "Subscriptions", emoji: "📱", colorHex: "339AF0"),
        Predefined(name: "Pets", emoji: "🐾", colorHex: "B07A4B"),
        Predefined(name: "Education", emoji: "🎓", colorHex: "20C997"),
        Predefined(name: "Travel", emoji: "✈️", colorHex: "4DABF7"),
        Predefined(name: "Savings", emoji: "💰", colorHex: "FFD43B"),
        Predefined(name: "Utilities", emoji: "🔧", colorHex: "868E96"),
        Predefined(name: "Gifts", emoji: "🎁", colorHex: "E64980"),
        Predefined(name: "Work", emoji: "💼", colorHex: "495057"),
        Predefined(name: "Wellness", emoji: "🧘", colorHex: "94D82D"),
        Predefined(name: "Going Out", emoji: "🍺", colorHex: "F76707"),
        Predefined(name: "Other", emoji: "📦", colorHex: "ADB5BD"),
    ]
}
