---
name: swiftdata-patterns
description: Use this skill whenever creating, editing, or querying SwiftData models, setting up ModelContainer, writing @Query properties, or handling SwiftData relationships. Triggers on any mention of @Model, ModelContainer, @Query, SwiftData schema, or persistence.
---

# SwiftData Patterns for budget_xcode

## ModelContainer Setup (App entry point)
```swift
@main
struct BudgetApp: App {
    let container: ModelContainer = {
        let schema = Schema([Category.self, Transaction.self, UserProfile.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        return try! ModelContainer(for: schema, configurations: config)
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
```

## Preview Pattern (always use this)
```swift
#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Category.self, Transaction.self, configurations: config)
    return YourView()
        .modelContainer(container)
}
```

## Query Pattern
```swift
@Query(sort: \Transaction.date, order: .reverse) var transactions: [Transaction]
@Query(filter: #Predicate<Transaction> { $0.isRecurring == true }) var recurring: [Transaction]
```

## Rules
- Always store money as Int (cents)
- All @Model classes need explicit initializers with defaults
- Never force unwrap optionals from SwiftData queries
- Use .inMemory config in all previews
