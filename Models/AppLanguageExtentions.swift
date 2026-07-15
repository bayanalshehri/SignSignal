//
//  AppLanguageExtentions.swift
//  Map
//
//  Created by Norah Khalid on 13/12/2025.
//

//
// AppLanguageExtensions.swift
//

import Foundation

// إضافة بسيطة لتجاوز اللغة في الـ Bundle (لضمان عمل النصوص في كل مكان)
extension Bundle {
    private static var bundle: Bundle!
    public static func overrideLanguage(_ languageCode: String) {
        let path = Bundle.main.path(forResource: languageCode, ofType: "lproj")
        Bundle.bundle = path != nil ? Bundle(path: path!) : Bundle.main
    }
}
