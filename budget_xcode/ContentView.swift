import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("isSignedIn") private var isSignedIn = false
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var hasCheckedKeychain = false
    @State private var keychainHasUser = false

    var body: some View {
        Group {
            if !hasCheckedKeychain {
                ProgressView()
            } else if !isSignedIn && !keychainHasUser {
                SignInView()
            } else if !hasCompletedOnboarding {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        .onAppear {
            restoreSession()
        }
    }

    private func restoreSession() {
        if let userID = KeychainHelper.load(key: "appleUserID"), !userID.isEmpty {
            keychainHasUser = true
            isSignedIn = true
        }
        hasCheckedKeychain = true
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewContainer.shared)
}
