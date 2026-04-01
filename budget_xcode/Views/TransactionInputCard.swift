import SwiftUI
import SwiftData

struct TransactionInputCard: View {
    @Environment(\.modelContext) private var modelContext
    let categories: [Category]

    @State private var amountText = ""
    @State private var note = ""
    @State private var selectedCategory: Category?
    @State private var date = Date.now
    @State private var isRecurring = false
    @State private var showValidation = false

    private var isValid: Bool {
        CurrencyFormatter.shared.parseToCents(amountText) != nil && selectedCategory != nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add Transaction")
                .font(.headline)

            // Amount
            HStack {
                Text("$")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                TextField("0.00", text: $amountText)
                    .font(.title2.monospacedDigit())
                    .keyboardType(.decimalPad)
            }
            .padding(12)
            .background(Color(.tertiarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(showValidation && CurrencyFormatter.shared.parseToCents(amountText) == nil ? .red.opacity(0.5) : .clear, lineWidth: 1)
            )

            // Category picker
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories) { category in
                        CategoryPill(
                            category: category,
                            isSelected: selectedCategory?.id == category.id
                        ) {
                            selectedCategory = category
                        }
                    }
                }
            }
            .overlay(alignment: .leading) {
                if showValidation && selectedCategory == nil {
                    Text("Select a category")
                        .font(.caption2)
                        .foregroundStyle(.red)
                        .offset(y: 20)
                }
            }

            // Note
            TextField("Note (optional)", text: $note)
                .font(.subheadline)
                .padding(10)
                .background(Color(.tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            // Date + Recurring
            HStack {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()

                Spacer()

                Toggle(isOn: $isRecurring) {
                    HStack(spacing: 4) {
                        Text("🔁")
                        Text("Recurring")
                            .font(.subheadline)
                    }
                }
                .toggleStyle(.button)
                .buttonStyle(.bordered)
                .tint(isRecurring ? .accentColor : .secondary)
            }

            // Submit
            Button(action: addTransaction) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!isValid && showValidation)
        }
        .cardStyle()
    }

    private func addTransaction() {
        showValidation = true
        guard isValid,
              let cents = CurrencyFormatter.shared.parseToCents(amountText)
        else { return }

        let transaction = Transaction(
            amountCents: cents,
            note: note,
            date: date,
            isRecurring: isRecurring,
            category: selectedCategory
        )

        withAnimation(.spring()) {
            modelContext.insert(transaction)
        }

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        // Reset form
        amountText = ""
        note = ""
        selectedCategory = nil
        date = .now
        isRecurring = false
        showValidation = false
    }
}

struct CategoryPill: View {
    let category: Category
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(category.emoji)
                    .font(.caption)
                Text(category.name)
                    .font(.caption2)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(isSelected ? category.color.opacity(0.2) : Color(.tertiarySystemGroupedBackground))
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? category.color : .clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(category.name) category")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    TransactionInputCard(categories: [])
        .padding()
        .modelContainer(PreviewContainer.shared)
}
