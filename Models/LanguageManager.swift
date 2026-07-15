//
// LanguageManager.swift (الذي كان Observable.swift)
//

import Foundation
import SwiftUI
import Combine

final class LanguageManager: ObservableObject {
    
    let supportedLanguages: [String] = ["en", "ar"]
    
    @AppStorage("app_language") private var storedLanguage: String = ""

    @Published var currentLocale: Locale = Locale.current
    
    @Published var appRefreshID = UUID()

    init() {
        if let savedLang = getSavedLanguageIdentifier(), supportedLanguages.contains(savedLang) {
            updateLanguage(with: savedLang)
        } else {
       
            updateLanguage(with: Locale.current.identifier)
        }
    }
    private func getSavedLanguageIdentifier() -> String? {
        return storedLanguage.components(separatedBy: "_").first
    }
    
    func updateLanguage(with identifier: String) {
        storedLanguage = identifier
        
        if supportedLanguages.contains(identifier) {
            currentLocale = Locale(identifier: identifier)
        } else {
            currentLocale = Locale.current
        }
        Bundle.overrideLanguage(currentLocale.identifier)
        appRefreshID = UUID()
    }
}

extension Locale {
    var layoutDirection: LayoutDirection {
        if Locale.characterDirection(forLanguage: identifier) == .rightToLeft {
            return .rightToLeft
        }
        return .leftToRight
    }
}
