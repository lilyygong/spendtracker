import SwiftUI

struct MonthlyOverviewCard: View {
    let categories: [Category]
    let transactions: [Transaction]

    private var totalBudgetCents: Int {
        categories.reduce(0) { $0 + $1.monthlyBudgetCents }
    }

    private var totalSpentCents: Int {
        transactions.reduce(0) { $0 + $1.amountCents }
    }

    private var remainingCents: Int {
        totalBudgetCents - totalSpentCents
    }

    private var spentFraction: Double {
        guard totalBudgetCents > 0 else { return 0 }
        return min(Double(totalSpentCents) / Double(totalBudgetCents), 1.0)
    }

    private var statusColor: Color {
        switch spentFraction {
        case ..<0.7: return .green
        case 0.7..<0.9: return .yellow
        default: return .red
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(DateHelpers.currentMonthYearString())
                    .font(.headline)
                Spacer()
                Text("Monthly Overview")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .firstTextBaseline) {
                Text(CurrencyFormatter.shared.format(cents: remainingCents))
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .foregroundStyle(statusColor)
                Text("remaining")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: spentFraction)
                .tint(statusColor)
                .animation(.spring(), value: spentFraction)

            HStack {
                Label(CurrencyFormatter.shared.format(cents: totalSpentCents), systemImage: "arrow.up.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Label(CurrencyFormatter.shared.format(cents: totalBudgetCents), systemImage: "target")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .cardStyle()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Monthly overview. \(CurrencyFormatter.shared.format(cents: remainingCents)) remaining of \(CurrencyFormatter.shared.format(cents: totalBudgetCents)) budget.")
    }
}

#Preview {
    MonthlyOverviewCard(
        categories: [],
        transactions: []
    )
    .padding()
}
