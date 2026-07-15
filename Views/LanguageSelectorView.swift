//
// LanguageSelectorView.swift
// Map
//
// Created by Norah Khalid on 13/12/2025.
//
import SwiftUI

struct LanguageSelectorView: View {
    
    // الوصول إلى مدير اللغة
    @EnvironmentObject var languageManager: LanguageManager
    
    // خاصية لإغلاق الـ Sheet تلقائياً
    @Environment(\.dismiss) var dismiss
    
    // 1. ✨ تعديل: تم إزالة التعريف المكرر وتم إعطاء قيمة افتراضية ✨
    @State private var selectedLanguageId: String = "en"
    
    // اللغات التي ستظهر للمستخدم
    private let displayLanguages: [(id: String, name: String)] = [
        ("en", "English"),
        ("ar", "العربية")
    ]
    
    // 2. ✨ تعديل: تم حذف دالة init() بالكامل ✨
    
    var body: some View {
        NavigationView { // نضيف NavigationView إذا أردنا عنوان وإغلاق
            VStack(spacing: 30) {
                
                Text("select_language_title")
                    .font(.title2)
                
                Picker("language_selection_label", selection: $selectedLanguageId) {
                    ForEach(displayLanguages, id: \.id) { lang in
                        Text(lang.name).tag(lang.id)
                    }
                }
                .pickerStyle(.segmented)
                
                Spacer() // لدفع الزر إلى الأسفل
                
                Button("Apply Language") {
                    languageManager.updateLanguage(with: selectedLanguageId)
                    dismiss() // لإغلاق الـ Sheet بعد التغيير
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.borderedProminent)
            }
            .padding()
            
            // 3. ✨ تعديل: استخدام .onAppear لجلب القيمة المحفوظة بأمان عند ظهور الـ View ✨
            .onAppear {
                // جلب اللغة المحفوظة وتعيينها كقيمة مبدئية
                selectedLanguageId = languageManager.currentLocale.identifier.components(separatedBy: "_").first ?? "en"
            }
            
            .navigationTitle("Language Settings") // يجب ترجمة هذا أيضاً
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { // يجب ترجمة "Close" أيضاً
                        dismiss()
                    }
                }
            }
        }
    }
}

