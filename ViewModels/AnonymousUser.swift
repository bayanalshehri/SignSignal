//
//  AnonymousUser.swift
//  Map
//
//  Created by Bayan Alshehri on 09/01/1448 AH.
//

import Foundation

/// Generates and persists a stable anonymous ID per device.
/// No login, no account system — just a UUID saved once in UserDefaults
/// so logs/comments from the same device can be associated if needed later.
enum AnonymousUser {
    private static let key = "anonymous_user_id"

    static var id: String {
        if let existing = UserDefaults.standard.string(forKey: key) {
            return existing
        }
        let newId = UUID().uuidString
        UserDefaults.standard.set(newId, forKey: key)
        return newId
    }
}
