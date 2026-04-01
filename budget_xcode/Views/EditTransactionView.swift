import SwiftUI
import SwiftData

struct EditTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var transaction: Transaction

    @Query(filter: #Predicate<Category> { $0.isActive }, sort: \Category.sortOrder)
    private var categories: [Category]

    @State private var amountText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    HStack {
                        Text("$")
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                    }
                }

                Section("Category") {
                    ForEach(categories) { category in
                        let isSelected = transaction.category?.id == category.id
                        Button {
                            transaction.category = category
                        } label: {
                            HStack {
                                Text(category.emoji)
                                Text(category.name)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color.accentColor)
                                }
                            }
                        }
                    }
                }

                Section("Details") {
                    TextField("Note", text: $transaction.note)
                    DatePicker("Date", selection: $transaction.date, displayedComponents: .date)
                    Toggle("Recurring", isOn: $transaction.isRecurring)
                }

                Section {
                    Button("Delete Transaction", role: .destructive) {
                        modelContext.delete(transaction)
                        dismiss()
                    }
                }
            }
            .navigationTitle("Edit Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        if let cents = CurrencyFormatter.shared.parseToCents(amountText) {
                            transaction.amountCents = cents
                        }
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                let dollars = Double(transaction.amountCents) / 100.0
                amountText = String(format: "%.2f", dollars)
            }
        }
    }
}
