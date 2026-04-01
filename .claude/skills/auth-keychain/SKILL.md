---
name: auth-keychain
description: Use this skill when implementing Sign in with Apple, storing or retrieving user identity from the Keychain, handling authentication state, or managing UserProfile in SwiftData. Triggers on any mention of auth, Sign in with Apple, Keychain, user identity, login, or session.
---

# Auth Pattern for budget_xcode

## Sign in with Apple Setup
Add to Info.plist capability: Sign In with Apple
Add entitlement: com.apple.developer.applesignin

## UserProfile SwiftData Model
```swift
@Model class UserProfile {
    var id: UUID
    var appleUserID: String
    var displayName: String
    var email: String
    var createdAt: Date

    init(appleUserID: String, displayName: String, email: String) {
        self.id = UUID()
        self.appleUserID = appleUserID
        self.displayName = displayName
        self.email = email
        self.createdAt = Date()
    }
}
```

## Keychain Storage (for appleUserID persistence)
```swift
import Security

struct KeychainHelper {
    static func save(key: String, value: String) {
        let data = Data(value.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        guard let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
```

## Auth State
```swift
// In App struct or ContentView
@AppStorage("isSignedIn") var isSignedIn = false
@AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding = false

// Routing logic
if !isSignedIn {
    SignInView()
} else if !hasCompletedOnboarding {
    OnboardingView()
} else {
    HomeView()
}
```

## Rules
- Always store appleUserID in Keychain, not UserDefaults
- Check Keychain on launch to restore session silently
- UserProfile goes in SwiftData for display data (name, email)
- appleUserID is the source of truth for identity
