---
name: budget-ui
description: Use this skill when building any SwiftUI view for this app — cards, progress bars, transaction rows, category chips, budget overview, or any UI component. Triggers on requests to create or modify views, layouts, components, or design elements.
---

# Budget App UI Patterns

## Card Component Pattern
```swift
struct CardView<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    var body: some View {
        content
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}
```

## Budget Progress Bar
```swift
struct BudgetProgressBar: View {
    let spent: Int   // cents
    let budget: Int  // cents
    var ratio: Double { budget > 0 ? Double(spent) / Double(budget) : 0 }
    var barColor: Color {
        switch ratio {
        case ..<0.7: return .green
        case 0.7..<0.9: return .yellow
        default: return .red
        }
    }
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 6).fill(Color(.systemFill))
                RoundedRectangle(cornerRadius: 6)
                    .fill(barColor)
                    .frame(width: geo.size.width * min(ratio, 1.0))
                    .animation(.spring(), value: ratio)
            }
        }
        .frame(height: 8)
    }
}
```

## Currency Formatting
```swift
extension Int {
    var asCurrency: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = .current
        return formatter.string(from: NSNumber(value: Double(self) / 100)) ?? "$0.00"
    }
}
```

## Design Tokens
- Card corner radius: 16
- Card padding: 16
- Card spacing: 12
- Shadow: opacity 0.06, radius 8
- Progress bar height: 8
- Colors: .green (< 70%), .yellow (70-89%), .red (90%+)
