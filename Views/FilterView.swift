////
//// filter.swift
//// map
////
//// Created by Ghida Abdullah al-Mughamer on 10/06/1447 AH.
////
//
//import SwiftUI
//
//struct FilterView: View {
//    // Bindings connect directly to the @State in MainPageView
//    @Binding var isShowingFilterSheet: Bool
//    @Binding var selectedSort: SortOption
//    @Binding var isFilteringFavorites: Bool
//    
//    
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 25) {
//            
//            // MARK: - Header & Close Button
//            HStack {
//                Text("Filter & Sort")
//                    .font(.largeTitle)
//                    .fontWeight(.bold)
//                    .foregroundColor(Color("brown"))
//                
//                Spacer()
//                
//                Button(action: {
//                    isShowingFilterSheet = false // Dismiss the sheet
//                }) {
//                    Image(systemName: "xmark.circle.fill")
//                        .font(.title)
//                        .foregroundColor(.gray)
//                }
//            }
//            
//            Divider()
//            
//            // MARK: - 1. Sorting Options (Thicker, Full Width Picker)
//            VStack(alignment: .center, spacing: 10) {
//                Text("Sort By")
//                    .font(.headline)
//                    .foregroundColor(.secondary)
//                    .frame(maxWidth: .infinity, alignment: .leading)
//                
//                Picker("Sort Option", selection: $selectedSort) {
//                    // Uses the SortOption defined in NearbyModels.swift
//                    ForEach(SortOption.allCases) { option in
//                        Text(option.rawValue).tag(option)
//                    }
//                }
//                .pickerStyle(.segmented)
//                .frame(height: 50)
//            }
//            .frame(maxWidth: .infinity)
//            
//            Divider()
//            
//            // MARK: - 2. Favorites Filter (Customization Option)
//            VStack(alignment: .leading, spacing: 10) {
//                Text("Customization")
//                    .font(.headline)
//                    .foregroundColor(.secondary)
//                
//                Toggle(isOn: $isFilteringFavorites) {
//                    Label("Show only Favorites", systemImage: isFilteringFavorites ? "heart.fill" : "heart")
//                }
//                .toggleStyle(.switch)
//                .tint(Color("orange"))
//            }
//            .frame(maxWidth: .infinity, alignment: .leading)
//            
//            Spacer()
//            
//            // MARK: - Apply Button
//            Button(action: {
//                isShowingFilterSheet = false // Dismiss the sheet
//            }) {
//                Text("Apply Filters (\(isFilteringFavorites ? "1 Active" : "0 Active"))")
//                    .font(.title2)
//                    .fontWeight(.semibold)
//                    .frame(maxWidth: .infinity)
//                    .padding()
//                    .background(Color("brown"))
//                    .foregroundColor(.white)
//                    .cornerRadius(12)
//            }
//        }
//        .padding()
//    }
//}
//
//// Required for Preview purposes
//#Preview {
//    FilterView(
//        isShowingFilterSheet: .constant(true),
//        selectedSort: .constant(.closest),
//        isFilteringFavorites: .constant(false)
//    )
//}
//

import SwiftUI

struct FilterView: View {
    @Binding var selectedSort: SortOption
    @Binding var isFilteringFavorites: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {

            Text("Sort by")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 14)
                .padding(.top, 10)

            ForEach(SortOption.allCases) { option in
                Button {
                    selectedSort = option
                } label: {
                    HStack {
                        Text(option.rawValue)
                            .font(.system(size: 15))
                            .foregroundColor(.black)
                        Spacer()
                        if selectedSort == option {
                            Image(systemName: "checkmark")
                                .foregroundColor(Color("blue"))
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
            }

            Divider().padding(.vertical, 4)

            Toggle(isOn: $isFilteringFavorites) {
                Text("Favorites only")
                    .font(.system(size: 15))
            }
            .toggleStyle(.switch)
            .tint(Color("orange"))
            .padding(.horizontal, 14)
            .padding(.bottom, 10)
        }
        .frame(width: 220)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 4)
        )
    }
}

#Preview {
    FilterView(
        selectedSort: .constant(.closest),
        isFilteringFavorites: .constant(false)
    )
}
