import SwiftUI

// MARK: - CommentTag

enum CommentTag: String, CaseIterable, Identifiable, Hashable {

    // Noise
    case quiet
    case normalNoise
    case noisy

    // Crowd/Light
    case low
    case normalCrowd
    case high

    // ✅ NEW
    case fragile
    case heights

    var id: String { rawValue }

    var title: String {
        switch self {
        case .quiet:         return "Quite"   // keeping your spelling
        case .normalNoise:   return "Normal"
        case .noisy:         return "Noisy"
        case .low:           return "Low"
        case .normalCrowd:   return "Normal"
        case .high:          return "High"
        case .fragile:       return "Fragile"
        case .heights:       return "Heights"
        }
    }

    var icon: String {
        switch self {
        case .quiet, .normalNoise, .noisy:
            return "headphones"
        case .low, .normalCrowd, .high:
            return "lightbulb"
        case .fragile:
            return "exclamationmark.triangle"
        case .heights:
            return "arrow.up.right"
        }
    }

    var assetColorName: String {
        switch self {
        case .quiet, .low:
            return "blue"
        case .normalNoise, .normalCrowd:
            return "orange"
        case .noisy, .high:
            return "pink"
        case .fragile:
            return "orange"
        case .heights:
            return "blue"
        }
    }

    var sortOrder: Int {
        switch self {
        case .quiet: return 0
        case .normalNoise: return 1
        case .noisy: return 2
        case .low: return 3
        case .normalCrowd: return 4
        case .high: return 5
        case .fragile: return 6
        case .heights: return 7
        }
    }
    static func from(title: String) -> CommentTag? {
        switch title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "quite", "quiet":
            return .quiet
        case "normal":
            return .normalNoise
        case "noisy":
            return .noisy
        case "low":
            return .low
        case "high":
            return .high
        case "fragile":
            return .fragile
        case "heights":
            return .heights
        default:
            return nil
        }
    }
}

// MARK: - TagButton (Selectable badge)

struct TagButton: View {
    let tag: CommentTag
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: tag.icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.black)

                Text(tag.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.black)
                    .lineLimit(1)
            }
            .frame(height: 38)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(isSelected ? 0.95 : 0.55))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color(tag.assetColorName), lineWidth: isSelected ? 3 : 1.8)
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - SelectedTagChip (shown above the textbox)

struct SelectedTagChip: View {
    let tag: CommentTag
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Text(tag.title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black)

            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.gray.opacity(0.7))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.9))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(tag.assetColorName), lineWidth: 2)
        )
    }
}

struct CommentTagDisplayChip: View {
    let tag: CommentTag

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: tag.icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.black)

            Text(tag.title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.black)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.95))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(tag.assetColorName), lineWidth: 1.8)
        )
    }
}

// MARK: - CommentComposerView

struct CommentComposerView: View {
    let placeId: String
    @Environment(\.dismiss) private var dismiss

    @State private var text: String = ""
    @State private var selected: Set<CommentTag> = []

    @FocusState private var editorFocused: Bool

    /// ✅ call this when user taps Post
    var onPost: ((_ text: String, _ tagsCSV: String) -> Void)? = nil

    private var selectedTagsCSV: String {
        selected
            .sorted(by: { $0.sortOrder < $1.sortOrder })
            .map { $0.title }
            .joined(separator: ", ")
    }

    private var allTags: [CommentTag] {
        [.quiet, .normalNoise, .noisy, .low, .normalCrowd, .high, .fragile, .heights]
    }

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        ZStack {
            Color("white").ignoresSafeArea()

            VStack(spacing: 16) {

                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color("brown"))
                    }
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 16)

                // ✅ Selected tags appear as chips (NOT inside the textbox)
                if !selected.isEmpty {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], spacing: 10) {
                        ForEach(selected.sorted(by: { $0.sortOrder < $1.sortOrder }), id: \.self) { tag in
                            SelectedTagChip(tag: tag) {
                                selected.remove(tag)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                }

                // Text box
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color("blue"), lineWidth: 3)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.9))
                        )

                    TextEditor(text: $text)
                        .focused($editorFocused)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                        .font(.system(size: 18))
                        .foregroundColor(.black)

                    if text.isEmpty {
                        Text("Write your comment…")
                            .padding(.horizontal, 16)
                            .padding(.vertical, 16)
                            .foregroundColor(.gray.opacity(0.6))
                    }
                }
                .frame(height: 240)
                .padding(.horizontal, 18)

                // Tags grid (multi-select)
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(allTags, id: \.self) { tag in
                        TagButton(tag: tag, isSelected: selected.contains(tag)) {
                            if selected.contains(tag) {
                                selected.remove(tag)
                            } else {
                                selected.insert(tag)
                            }
                            editorFocused = false
                        }
                    }
                }
                .padding(.horizontal, 18)

                Spacer()

                // ✅ Post button moved to the bottom
                Button {
                    let finalText = text.trimmingCharacters(in: .whitespacesAndNewlines)
                    let safeText = finalText.isEmpty ? selectedTagsCSV : finalText

                    onPost?(safeText, selectedTagsCSV)

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        dismiss()
                    }
                } label: {
                    Text("Post")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color("brown"))
                        .foregroundColor(.white)
                        .cornerRadius(14)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 12)
            }
        }
        .navigationBarBackButtonHidden(true) // ✅ prevents extra nav back button
    }
}

// MARK: - Preview

#Preview {
    CommentComposerView(placeId: "testPlaceId") { text, tags in
        print("POST:", text, "| TAGS:", tags)
    }
}

