import Foundation
import SwiftData

@Model
class UserProfile {
    var id: UUID
    var appleUserID: String
    var displayName: String
    var email: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        appleUserID: String,
        displayName: String = "",
        email: String = "",
        createdAt: Date = .now
    ) {
        self.id = id
        self.appleUserID = appleUserID
        self.displayName = displayName
        self.email = email
        self.createdAt = createdAt
    }
}
