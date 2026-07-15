//import Foundation
//import Combine
//import FirebaseFirestore
//
//// MARK: - Comment Model
//struct PlaceComment: Identifiable {
//    let id: String
//    let text: String
//    let time: Date?
//}
//
//// MARK: - Comments ViewModel
//@MainActor
//final class PlaceCommentsViewModel: ObservableObject {
//    @Published var comments: [PlaceComment] = []
//
//    private let db = Firestore.firestore()
//    private let placeId: String
//    private var listener: ListenerRegistration?
//
//    init(placeId: String) {
//        self.placeId = placeId
//    }
//
//    deinit {
//        listener?.remove()
//    }
//
//    func startListening() {
//        listener?.remove()
//
//        // Firestore path (matches your screenshot):
//        // places/{placeId}/Comment/{commentId}
//        listener = db.collection("places")
//            .document(placeId)
//            .collection("Comment")
//            .order(by: "Timr", descending: true)
//            .addSnapshotListener { [weak self] snap, error in
//                guard let self else { return }
//
//                if let error {
//                    print("❌ Failed to listen comments:", error.localizedDescription)
//                    return
//                }
//
//                let docs = snap?.documents ?? []
//                self.comments = docs.map { doc in
//                    let data = doc.data()
//                    let text = (data["Text"] as? String) ?? ""
//                    let ts = (data["Timr"] as? Timestamp)?.dateValue()
//                    return PlaceComment(id: doc.documentID, text: text, time: ts)
//                }
//            }
//    }
//}
//


import Foundation
import Combine
import FirebaseFirestore

struct PlaceComment: Identifiable, Equatable {
    let id: String
    let text: String
    let tags: [String]
    let time: Date?
}

@MainActor
final class PlaceCommentsViewModel: ObservableObject {
    @Published var comments: [PlaceComment] = []

    private let db = Firestore.firestore()
    private let placeId: String
    private var listener: ListenerRegistration?

    init(placeId: String) {
        self.placeId = placeId
    }

    deinit {
        listener?.remove()
    }

    func startListening() {
        listener?.remove()

        listener = db.collection("places")
            .document(placeId)
            .collection("Comment")
            .order(by: "Timr", descending: true)
            .addSnapshotListener { [weak self] snap, error in
                guard let self else { return }

                if let error {
                    print("❌ Comments listener error:", error.localizedDescription)
                    return
                }
                
                let docs = snap?.documents ?? []

                self.comments = docs.map { doc in
                    let data = doc.data()
                    let text = (data["Text"] as? String) ?? ""
                    let tagsString = (data["Tags"] as? String) ?? ""
                    let tags = tagsString
                        .split(separator: ",")
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty }
                    let ts = (data["Timr"] as? Timestamp)?.dateValue()

                    return PlaceComment(
                        id: doc.documentID,
                        text: text,
                        tags: tags,
                        time: ts
                    )
                }
            }
    }

    func addComment(text: String, tagsCSV: String) async {
        let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedTags = tagsCSV.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedText.isEmpty || !cleanedTags.isEmpty else { return }

        do {
            let ref = db.collection("places")
                .document(placeId)
                .collection("Comment")
                .document()

            try await ref.setData([
                "Text": cleanedText,
                "Tags": cleanedTags,
                "Timr": Timestamp(date: Date())
            ])

            print("✅ Comment saved for placeId:", placeId)
        } catch {
            print("❌ Failed to save comment:", error.localizedDescription)
        }
    }
}
