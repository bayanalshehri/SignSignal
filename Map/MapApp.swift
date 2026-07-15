//
// MapApp.swift
// Map
//
// Created by Bayan Alshehri on 28/05/1447 AH.

import SwiftUI
import FirebaseCore
import Foundation


@main
struct MapApp: App {

    @StateObject private var languageManager = LanguageManager()
    
    init(){
        FirebaseApp.configure()

        if let savedLang = languageManager.currentLocale.identifier.components(separatedBy: "_").first {
 
            Bundle.overrideLanguage(savedLang)
        }
    }
    
    var body: some Scene {
        WindowGroup {
            MainPageView()
                .environmentObject(languageManager)
                .environment(\.locale, languageManager.currentLocale)
                .environment(\.layoutDirection, languageManager.currentLocale.layoutDirection)
                
                // حل مشكلة عدم تحديث زر اللغة
                .id(languageManager.appRefreshID)
        }
    }
}
