import SwiftUI
import SwiftData

struct MainTabView: View {
    @State private var recurringBannerCount: Int? = nil

    var body: some View {
        TabView {
            NavigationStack {
                HomeView()
                    .navigationTitle("Budget")
                    .navigationBarTitleDisplayMode(.large)
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }

            NavigationStack {
                CategoryBreakdownView()
                    .navigationTitle("Categories")
                    .navigationBarTitleDisplayMode(.large)
            }
            .tabItem {
                Label("Categories", systemImage: "chart.bar.fill")
            }

            NavigationStack {
                SettingsView()
                    .navigationTitle("Settings")
                    .navigationBarTitleDisplayMode(.large)
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .overlay(alignment: .top) {
            if let count = recurringBannerCount {
                RecurringBanner(count: count) {
                    withAnimation {
                        recurringBannerCount = nil
                    }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .padding(.top, 50)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .recurringTransactionsAdded)) { notification in
            if let count = notification.object as? Int {
                withAnimation(.spring()) {
                    recurringBannerCount = count
                }
            }
        }
    }
}

struct RecurringBanner: View {
    let count: Int
    let dismiss: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "arrow.2.squarepath")
            Text("\(count) recurring charge\(count == 1 ? "" : "s") added for \(DateHelpers.currentMonthYearString())")
                .font(.subheadline)
                .fontWeight(.medium)
            Spacer()
            Button(action: dismiss) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
    }
}

#Preview {
    MainTabView()
        .modelContainer(PreviewContainer.shared)
}
