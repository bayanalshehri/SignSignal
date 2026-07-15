import SwiftUI
import CoreLocation
import Combine
import UIKit
import FirebaseFirestore
import MapKit

// MARK: - Stats ViewModel
@MainActor
final class PlaceStatsViewModel: ObservableObject {
    @Published var slotStats: [String: Double] = [:]
    @Published var currentStateText: String = "—"
    @Published var currentReasonText: String = ""
    @Published var lastRecordedTimeText: String = ""

    private let db = Firestore.firestore()
    let orderedSlots: [String] = ["6-9", "10-12", "13-16", "17-20", "20-24"]

    func load(placeId: String) async {
        await fetchSlotStats(placeId: placeId)
        await fetchLatestState(placeId: placeId)
    }

    private func fetchSlotStats(placeId: String) async {
        do {
            let snap = try await db.collection("places")
                .document(placeId)
                .collection("slotStats")
                .getDocuments()

            var dict: [String: Double] = [:]
            for doc in snap.documents {
                let id = doc.documentID
                let noiseAvg = (doc.data()["noiseAvg"] as? Double) ?? 0
                dict[id] = noiseAvg
            }
            self.slotStats = dict
        } catch { }
    }

    private func fetchLatestState(placeId: String) async {
        do {
            let snap = try await db.collection("places")
                .document(placeId)
                .collection("Logs")
                .order(by: "timestamp", descending: true)
                .limit(to: 1)
                .getDocuments()

            guard let doc = snap.documents.first else {
                currentStateText = "—"
                currentReasonText = ""
                lastRecordedTimeText = ""
                return
            }

            let data = doc.data()

            if let ts = (data["timestamp"] as? Timestamp)?.dateValue() {
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm"
                lastRecordedTimeText = formatter.string(from: ts)
            } else {
                lastRecordedTimeText = ""
            }

            let category = (data["noiseCategory"] as? String) ?? ""
            let cuz = (data["NoiseCuz"] as? String) ?? ""   // ✅ matches your DB key exactly

            currentStateText = category.isEmpty ? "—" : category
            currentReasonText = cuz.isEmpty ? "" : "due to \(cuz)"

        } catch { }
    }

    func currentSlotID() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<10:  return "6-9"
        case 10..<13: return "10-12"
        case 13..<17: return "13-16"
        case 17..<21: return "17-20"
        default:      return "20-24"
        }
    }
}

// MARK: - Slot graph view
struct SlotBarGraphView: View {
    let orderedSlots: [String]
    let slotStats: [String: Double]   // noiseAvg (negative dB values)
    let currentSlotID: String

    private func normalized(_ db: Double) -> Double {
        let clamped = min(max(db, -80), -5)
        return (clamped - (-80)) / ((-5) - (-80))
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Text("Live:")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color("pink"))
                Text(currentSlotID)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color("brown"))
                Spacer()
                Text("Avg")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(Color("brown").opacity(0.7))
            }

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(orderedSlots, id: \.self) { slot in
                    let avg = slotStats[slot] ?? -80
                    let h = max(8, normalized(avg) * 90)

                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(slot == currentSlotID ? Color("pink") : Color("gray").opacity(0.55))
                            .frame(width: 14, height: h)

                        Text(slot)
                            .font(.caption2)
                            .foregroundColor(Color("brown").opacity(0.7))
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.6))
        .cornerRadius(18)
    }
}

// MARK: - Apple Map
struct AppleMapView: View {
    let coordinate: CLLocationCoordinate2D
    @State private var region: MKCoordinateRegion

    init(coordinate: CLLocationCoordinate2D) {
        self.coordinate = coordinate
        _region = State(initialValue: MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        ))
    }

    var body: some View {
        Map(coordinateRegion: $region, annotationItems: [Pin(coordinate: coordinate)]) { pin in
            MapMarker(coordinate: pin.coordinate)
        }
    }

    private struct Pin: Identifiable {
        let id = UUID()
        let coordinate: CLLocationCoordinate2D
    }
}

// MARK: - Stretchy header image
struct StretchyHeader: View {
    let place: Place
    private let baseHeight: CGFloat = 260

    var body: some View {
        GeometryReader { geo in
            let minY = geo.frame(in: .global).minY
            let extra = minY > 0 ? minY : 0
            let height = baseHeight + extra

            Image("acad")
                .resizable()
                .scaledToFill()
                .frame(height: height)
                .clipped()
                .offset(y: minY > 0 ? -minY : 0)
        }
        .frame(height: baseHeight)
    }
}

// MARK: - Sheet container
struct SheetContainer: View {
    let place: Place
    @ObservedObject var commentsVM: PlaceCommentsViewModel

    var body: some View {
        let recorder = SystemAudioRecorderService()
        let repo = FirebaseNoiseLogRepository()
        let vm = NoiseSessionViewModel(
            placeId: place.id,
            recorder: recorder,
            analyzer: NoiseAnalyzer(),
            repo: repo
        )

        NoiseSheetView(vm: vm, commentsVM: commentsVM)
    }
}

// MARK: - Place Detail View
struct PlaceDetailView: View {
    let place: Place

    @StateObject private var statsVM = PlaceStatsViewModel()
    @StateObject private var commentsVM: PlaceCommentsViewModel

    @State private var showSheet = false
    @State private var currentCommentsPage = 0
    @State private var selectedComment: PlaceComment? = nil

    @EnvironmentObject private var homeVM: HomeViewModel
    @Environment(\.dismiss) private var dismiss

    init(place: Place) {
        self.place = place
        _commentsVM = StateObject(wrappedValue: PlaceCommentsViewModel(placeId: place.id))
    }

    var body: some View {
        ZStack(alignment: .top) {

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    StretchyHeader(place: place)

                    VStack(spacing: 20) {

                        Text(place.name.uppercased())
                            .font(.headline)
                            .tracking(3)
                            .foregroundColor(Color("brown"))
                            .padding(.top, 12)

                        SlotBarGraphView(
                            orderedSlots: statsVM.orderedSlots,
                            slotStats: statsVM.slotStats,
                            currentSlotID: statsVM.currentSlotID()
                        )

                        ZStack {
                            Rectangle().fill(Color("blue")).frame(height: 1)

                            Button {
                                showSheet = true
                            } label: {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 70, height: 70)
                                    .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
                                    .overlay(Circle().stroke(Color("blue"), lineWidth: 3))
                                    .overlay(
                                        Image(systemName: "waveform.and.mic")
                                            .foregroundColor(Color("brown"))
                                            .font(.system(size: 24))
                                    )
                            }
                        }
                        .sheet(isPresented: $showSheet, onDismiss: {
                            Task { await statsVM.load(placeId: place.id) }
                        }) {
                            SheetContainer(place: place, commentsVM: commentsVM)
                        }

                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white)
                            .frame(height: 110)
                            .shadow(color: .black.opacity(0.03), radius: 3, x: 0, y: 2)
                            .overlay(
                                HStack(alignment: .center) {

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(statsVM.currentStateText)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(Color("brown"))

                                        if !statsVM.currentReasonText.isEmpty {
                                            Text(statsVM.currentReasonText)
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(Color("brown").opacity(0.8))
                                                .lineLimit(1)
                                        }
                                    }
                                    .padding(.horizontal, 16)

                                    Spacer()

                                    Text(statsVM.lastRecordedTimeText)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Color("brown").opacity(0.7))
                                        .padding(.trailing, 16)
                                }
                            )

                        commentsSection

                        mapCard
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                    .background(Color("white"))
                    .cornerRadius(32, corners: [.topLeft, .topRight])
                    .offset(y: -32)
                    .padding(.top, -32)
                }
            }

            topButtons
            
            if let selectedComment {
                Color.black.opacity(0.28)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                            self.selectedComment = nil
                        }
                    }
                    .zIndex(2)

                VStack {
                    Spacer()
                    ExpandedCommentCard(
                        comment: selectedComment,
                        onClose: {
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                                self.selectedComment = nil
                            }
                        }
                    )
                    .padding(.horizontal, 24)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.scale(scale: 0.95).combined(with: .opacity))
                .zIndex(3)
            }
        }
        
        .ignoresSafeArea(edges: .top)
        .navigationBarBackButtonHidden(true)
        .task {
            await statsVM.load(placeId: place.id)

            // ✅ this is the important part for showing comments
            commentsVM.startListening()
        }
    }

    // MARK: - Comments Section
    private var commentsSection: some View {
        let comments = commentsVM.comments
        let perPage = 6
        let pages = max(1, Int(ceil(Double(comments.count) / Double(perPage))))

        return VStack(spacing: 14) {

            TabView(selection: $currentCommentsPage) {
                            ForEach(0..<pages, id: \.self) { page in
                                let start = page * perPage
                                let end = min(start + perPage, comments.count)
                                let slice = (start < end) ? Array(comments[start..<end]) : []

                                ScrollView {
                                    LazyVGrid(columns: [.init(.flexible(), spacing: 12), .init(.flexible(), spacing: 12)], spacing: 12) {

                                        ForEach(0..<perPage, id: \.self) { index in
                                            if index < slice.count {
                                                let c = slice[index]
                                                RoundedRectangle(cornerRadius: 18)
                                                    .fill(Color.white)
                                                    .frame(height: 120)
                                                    .shadow(color: .black.opacity(0.03), radius: 3, x: 0, y: 2)
                                                    .overlay(
                                                        VStack(alignment: .leading, spacing: 10) {

                                                            // 🔹 Top row: text + time
                                                            HStack(alignment: .top) {
                                                                Text(c.text)
                                                                    .font(.system(size: 14, weight: .medium))
                                                                    .foregroundColor(Color("brown"))
                                                                    .multilineTextAlignment(.leading)
                                                                    .lineLimit(3)
                                                                    .frame(maxWidth: .infinity, alignment: .leading)

                                                                if let time = c.time {
                                                                    Text(timeString(from: time))
                                                                        .font(.system(size: 13, weight: .medium))
                                                                        .foregroundColor(Color.gray)
                                                                        .padding(.leading, 8)
                                                                }
                                                            }

                                                            if !c.tags.isEmpty {
                                                                HStack(spacing: 8) {
                                                                    ForEach(Array(c.tags.prefix(1)), id: \.self) { tagTitle in
                                                                        if let tag = CommentTag.from(title: tagTitle) {
                                                                            CommentTagDisplayChip(tag: tag)
                                                                        }
                                                                    }

                                                                    if c.tags.count > 1 {
                                                                        Text("+\(c.tags.count - 1)")
                                                                            .font(.system(size: 12, weight: .semibold))
                                                                            .foregroundColor(Color("brown"))
                                                                            .padding(.horizontal, 8)
                                                                            .padding(.vertical, 6)
                                                                            .background(
                                                                                RoundedRectangle(cornerRadius: 12)
                                                                                    .fill(Color.white.opacity(0.95))
                                                                            )
                                                                            .overlay(
                                                                                RoundedRectangle(cornerRadius: 12)
                                                                                    .stroke(Color("gray"), lineWidth: 1.2)
                                                                            )
                                                                    }

                                                                    Spacer()
                                                                }
                                                            }
                                                        }
                                                        .padding(.horizontal, 14)
                                                        .padding(.vertical, 12),
                                                        alignment: .topLeading
                                                    )
                                                    .onTapGesture {
                                                        withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                                                            selectedComment = c
                                                        }
                                                    }
                                            } else {
                                                RoundedRectangle(cornerRadius: 18)
                                                    .fill(Color.white)
                                                    .frame(height: 120)
                                                    .shadow(color: .black.opacity(0.03), radius: 3, x: 0, y: 2)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 4)
                                }
                                .tag(page)
                            }
                        }
                        .frame(height: 340)
                        .tabViewStyle(.page(indexDisplayMode: .never))
            // dots
            HStack(spacing: 6) {
                ForEach(0..<pages, id: \.self) { index in
                    Circle()
                        .fill(index == currentCommentsPage ? Color.gray : Color.gray.opacity(0.4))
                        .frame(width: 6, height: 6)
                }
            }
        }
    }

    // MARK: - Top Buttons
    private var topButtons: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .foregroundColor(Color("brown"))
                    .font(.system(size: 20, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.9)))
                    .shadow(color: .black.opacity(0.12), radius: 3, x: 0, y: 2)
            }

            Spacer()

            Button { homeVM.toggleFavorite(place) } label: {
                Image(systemName: homeVM.isFavorite(place) ? "heart.fill" : "heart")
                    .foregroundColor(Color("orange"))
                    .font(.system(size: 22, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.9)))
                    .shadow(color: .black.opacity(0.12), radius: 3, x: 0, y: 2)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 34)
    }

    // MARK: - Map
    private var mapCard: some View {
        AppleMapView(coordinate: place.coordinate)
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
    }
}

private func timeString(from date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "h:mm a"
    return formatter.string(from: date)
}

// MARK: - Rounded corners helper
struct DetailRoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        Path(UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        ).cgPath)
    }
}

struct ExpandedCommentCard: View {
    let comment: PlaceComment
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                Spacer()

                if let time = comment.time {
                    Text(expandedTimeString(from: time))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.gray)
                }

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("brown"))
                        .frame(width: 28, height: 28)
                        .background(
                            Circle().fill(Color.white.opacity(0.95))
                        )
                }
            }

            Text(comment.text)
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(Color("brown"))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            if !comment.tags.isEmpty {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 110), spacing: 10)],
                    alignment: .leading,
                    spacing: 10
                ) {
                    ForEach(comment.tags, id: \.self) { tagTitle in
                        if let tag = CommentTag.from(title: tagTitle) {
                            CommentTagDisplayChip(tag: tag)
                        }
                    }
                }
            }
        }
        .padding(22)
        .frame(maxWidth: 420, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.12), radius: 20, x: 0, y: 8)
        )
    }

    private func expandedTimeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
}
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        self.clipShape(DetailRoundedCorner(radius: radius, corners: corners))
    }
}

