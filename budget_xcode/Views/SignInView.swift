import SwiftUI
import SwiftData
import AuthenticationServices

struct SignInView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("isSignedIn") private var isSignedIn = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 16) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.tint)

                Text("Budget")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))

                Text("Simple, private budgeting.\nAll data stays on your device.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.bottom, 48)

            Spacer()

            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { result in
                handleSignIn(result: result)
            }
            .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
            .frame(height: 50)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)

            #if DEBUG
            Button("Skip Sign In (Debug)") {
                createDebugProfile()
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.bottom, 24)
            #endif
        }
        .background(Color(.systemGroupedBackground))
    }

    private func handleSignIn(result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let auth):
            guard let credential = auth.credential as? ASAuthorizationAppleIDCredential else { return }

            let userID = credential.user
            let fullName = [credential.fullName?.givenName, credential.fullName?.familyName]
                .compactMap { $0 }
                .joined(separator: " ")
            let email = credential.email ?? ""

            KeychainHelper.save(key: "appleUserID", value: userID)

            let profile = UserProfile(
                appleUserID: userID,
                displayName: fullName,
                email: email
            )
            modelContext.insert(profile)
            try? modelContext.save()

            withAnimation {
                isSignedIn = true
            }

        case .failure:
            break
        }
    }

    private func createDebugProfile() {
        let debugID = "debug-user-\(UUID().uuidString.prefix(8))"
        KeychainHelper.save(key: "appleUserID", value: debugID)

        let profile = UserProfile(
            appleUserID: debugID,
            displayName: "Debug User",
            email: "debug@example.com"
        )
        modelContext.insert(profile)
        try? modelContext.save()

        withAnimation {
            isSignedIn = true
        }
    }
}

#Preview {
    SignInView()
        .modelContainer(PreviewContainer.shared)
}
