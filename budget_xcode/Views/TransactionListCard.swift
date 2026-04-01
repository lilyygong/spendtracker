import SwiftUI
import SwiftData

struct TransactionListCard: View {
    @Environment(\.modelContext) private var modelContext
    let transactions: [Transaction]

    @State private var editingTransaction: Transaction?

    private var groupedTransactions: [(String, [Transaction])] {
        let grouped = Dictionary(grouping: transactions) { transaction in
            DateHelpers.sectionDateString(from: transaction.date)
        }
        return grouped.sorted { lhs, rhs in
            guard let lDate = lhs.value.first?.date,
                  let rDate = rhs.value.first?.date else { return false }
            return lDate > rDate
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Transactions")
                    .font(.headline)
                Spacer()
                Text("\(transactions.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Color(.tertiarySystemGroupedBackground)))
            }

            if transactions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "tray")
                        .font(.largeTitle)
                        .foregroundStyle(.quaternary)
                    Text("No transactions yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                ForEach(groupedTransactions, id: \.0) { section, sectionTransactions in
                    Text(section)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 4)

                    ForEach(sectionTransactions) { transaction in
                        TransactionRow(transaction: transaction)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editingTransaction = transaction
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    withAnimation {
                                        modelContext.delete(transaction)
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .transition(.asymmetric(
                                insertion: .move(edge: .top).combined(with: .opacity),
                                removal: .opacity
                            ))
                    }
                }
            }
        }
        .cardStyle()
        .sheet(item: $editingTransaction) { transaction in
            EditTransactionView(transaction: transaction)
        }
        .animation(.spring(), value: transactions.count)
    }
}

struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 10) {
            // Category color strip
            RoundedRectangle(cornerRadius: 3)
                .fill(transaction.category?.color ?? .gray)
                .frame(width: 4, height: 36)

            // Emoji
            Text(transaction.category?.emoji ?? "📦")
                .font(.title3)

            // Details
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(transaction.note.isEmpty ? (transaction.category?.name ?? "Unknown") : transaction.note)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .lineLimit(1)
                    if transaction.isRecurring {
                        Text("🔁")
                            .font(.caption2)
                    }
                }
                Text(transaction.category?.name ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Amount
            Text(transaction.amountFormatted)
                .font(.subheadline.monospacedDigit())
                .fontWeight(.semibold)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(transaction.note.isEmpty ? transaction.category?.name ?? "Transaction" : transaction.note), \(transaction.amountFormatted)\(transaction.isRecurring ? ", recurring" : "")")
    }
}

#Preview {
    TransactionListCard(transactions: [])
        .padding()
        .modelContainer(PreviewContainer.shared)
}
