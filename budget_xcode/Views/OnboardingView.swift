import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var selectedCategories: Set<String> = []
    @State private var budgetAmounts: [String: String] = [:]
    @State private var currentStep: OnboardingStep = .selectCategories

    enum OnboardingStep {
        case selectCategories
        case setBudgets
    }

    private let predefined = Category.predefined

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                switch currentStep {
                case .selectCategories:
                    categorySelectionView
                case .setBudgets:
                    budgetSetupView
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(currentStep == .selectCategories ? "Choose Categories" : "Set Budgets")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if currentStep == .selectCategories {
                        Button("Next") {
                            withAnimation {
                                currentStep = .setBudgets
                            }
                        }
                        .fontWeight(.semibold)
                        .disabled(selectedCategories.isEmpty)
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    if currentStep == .setBudgets {
                        Button("Back") {
                            withAnimation {
                                currentStep = .selectCategories
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Category Selection

    private var categorySelectionView: some View {
        VStack(spacing: 16) {
            Text("Select the categories you want to track.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)
                .padding(.top, 8)

            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12),
                ], spacing: 12) {
                    ForEach(predefined) { item in
                        CategoryChip(
                            emoji: item.emoji,
                            name: item.name,
                            colorHex: item.colorHex,
                            isSelected: selectedCategories.contains(item.name)
                        ) {
                            toggleCategory(item.name)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }

            if !selectedCategories.isEmpty {
                Text("\(selectedCategories.count) categories selected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)
            }
        }
    }

    // MARK: - Budget Setup

    private var budgetSetupView: some View {
        VStack(spacing: 16) {
            Text("Set a monthly budget for each category.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)
                .padding(.top, 8)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(selectedCategoriesSorted) { item in
                        BudgetInputRow(
                            emoji: item.emoji,
                            name: item.name,
                            colorHex: item.colorHex,
                            amount: binding(for: item.name)
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }

            Button(action: saveAndFinish) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(allBudgetsValid ? Color.accentColor : Color.gray)
                    )
            }
            .disabled(!allBudgetsValid)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
    }

    // MARK: - Helpers

    private var selectedCategoriesSorted: [Category.Predefined] {
        predefined.filter { selectedCategories.contains($0.name) }
    }

    private var allBudgetsValid: Bool {
        selectedCategories.allSatisfy { name in
            guard let text = budgetAmounts[name], !text.isEmpty else { return false }
            return CurrencyFormatter.shared.parseToCents(text) != nil
        }
    }

    private func toggleCategory(_ name: String) {
        if selectedCategories.contains(name) {
            selectedCategories.remove(name)
            budgetAmounts.removeValue(forKey: name)
        } else {
            selectedCategories.insert(name)
        }
    }

    private func binding(for name: String) -> Binding<String> {
        Binding(
            get: { budgetAmounts[name] ?? "" },
            set: { budgetAmounts[name] = $0 }
        )
    }

    private func saveAndFinish() {
        for (index, item) in selectedCategoriesSorted.enumerated() {
            let cents = CurrencyFormatter.shared.parseToCents(budgetAmounts[item.name] ?? "0") ?? 0
            let category = Category(
                name: item.name,
                emoji: item.emoji,
                colorHex: item.colorHex,
                monthlyBudgetCents: cents,
                sortOrder: index
            )
            modelContext.insert(category)
        }

        try? modelContext.save()

        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let emoji: String
    let name: String
    let colorHex: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(emoji)
                    .font(.title3)
                Text(name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color(hex: colorHex))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: colorHex).opacity(0.12) : Color(.tertiarySystemGroupedBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color(hex: colorHex).opacity(0.4) : .clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(name) category")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Budget Input Row

struct BudgetInputRow: View {
    let emoji: String
    let name: String
    let colorHex: String
    @Binding var amount: String

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: colorHex))
                .frame(width: 4, height: 40)

            Text(emoji)
                .font(.title3)

            Text(name)
                .font(.subheadline)
                .fontWeight(.medium)

            Spacer()

            HStack(spacing: 4) {
                Text("$")
                    .foregroundStyle(.secondary)
                TextField("0", text: $amount)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
            }
            .font(.body.monospacedDigit())
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.tertiarySystemGroupedBackground))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(name) budget")
        .accessibilityValue(amount.isEmpty ? "not set" : "\(amount) dollars")
    }
}

#Preview {
    OnboardingView()
        .modelContainer(PreviewContainer.shared)
}
