import SwiftUI
import SwiftData

@main
struct BudgetApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("lastLaunchMonth") private var lastLaunchMonth = ""

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Category.self,
            Transaction.self,
            UserProfile.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    handleRecurringTransactions()
                }
        }
        .modelContainer(sharedModelContainer)
    }

    private func handleRecurringTransactions() {
        let currentMonth = DateHelpers.currentMonthKey()
        guard lastLaunchMonth != currentMonth else { return }

        let previousMonth = lastLaunchMonth
        lastLaunchMonth = currentMonth

        guard !previousMonth.isEmpty else { return }

        let context = sharedModelContainer.mainContext
        RecurringTransactionHandler.processRecurring(
            context: context,
            previousMonthKey: previousMonth
        )
    }
}
