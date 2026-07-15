////
////  NoiseSheetView.swift
////  recordingsheet
////
////  Created by Sarah Alnasser on 30/11/2025.
////
//
//import FirebaseFirestore
//import SwiftUI
//
//// MARK: - NoiseSheetView
//
//struct NoiseSheetView: View {
//    @Environment(\.dismiss) private var dismiss
//    @StateObject private var vm: NoiseSessionViewModel
//    @ObservedObject var commentsVM: PlaceCommentsViewModel
//    @State private var canFinishRecording = false
//
//    init(vm: NoiseSessionViewModel, commentsVM: PlaceCommentsViewModel) {
//        _vm = StateObject(wrappedValue: vm)
//        self.commentsVM = commentsVM
//    }
//
//    // MARK: - Derived State
//
//    private var titleForState: String {
//        switch vm.state {
//        case .idle:
//            return "Record noise level"
//        case .recording:
//            return "Recording…"
//        case .result:
//            return "Result"
//        }
//    }
//
//    private var isResultState: Bool {
//        if case .result = vm.state {
//            return true
//        }
//        return false
//    }
//
//    // MARK: - Body
//
//    var body: some View {
//        ZStack(alignment: .top) {
//
//            Group {
//                switch vm.state {
//                case .idle:
//                    IdleRecordView(onStart: vm.startRecording)
//
//                case .recording:
//                    RecordingView(
//                        elapsed: vm.elapsed,
//                        level: vm.visualLevel,
//                        onFinish: vm.finishRecording,
//                        canFinishRecording: $canFinishRecording,
//                        onFloorSelected: { floor in
//                            vm.selectedFloor = floor
//                        },
//                        onCrowdSelected: { crowd in
//                            vm.crowdLevel = crowd
//                        }
//                    )
//
//                case .result(let category):
//                    ResultView(
//                        category: category,
//                        placeId: vm.currentPlaceId,
//                        commentsVM: commentsVM,
//                        onLog: { selectedSource in
//                            Task {
//                                vm.selectedSource = selectedSource
//                                await vm.logResult(userId: AnonymousUser.id)
//                            }
//                        },
//                        onPostComment: { text, tagsCSV in
//                            let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
//                            let cleanedTags = tagsCSV.trimmingCharacters(in: .whitespacesAndNewlines)
//                            guard !cleanedText.isEmpty || !cleanedTags.isEmpty else { return }
//
//                            Task {
//                                await commentsVM.addComment(text: cleanedText, tagsCSV: cleanedTags)
//                            }
//                        }
//                    )
//                }
//            }
//            .animation(.easeInOut, value: vm.state)
//
//            header
//        }
//        .ignoresSafeArea(edges: .top)
//        .interactiveDismissDisabled(isResultState)
//    }
//
//    // MARK: - Header
//
//    private var header: some View {
//        HStack {
//            if isResultState {
//                Button(action: {
//                    Task {
//                        await vm.logResult(userId: AnonymousUser.id)
//                        dismiss()
//                    }
//                }) {
//                    Text("Save")
//                        .font(.system(size: 18, weight: .semibold))
//                        .foregroundColor(Color("brown"))
//                        .padding(.horizontal, 16)
//                        .padding(.vertical, 8)
//                        .background(
//                            Capsule().fill(Color.white.opacity(0.9))
//                        )
//                }
//                .padding(.leading, 16)
//            } else {
//                Button(action: { dismiss() }) {
//                    Image(systemName: "xmark")
//                        .font(.system(size: 18, weight: .semibold))
//                        .foregroundColor(Color("brown"))
//                        .frame(width: 32, height: 32)
//                        .background(
//                            Circle().fill(Color.white.opacity(0.9))
//                        )
//                }
//                .padding(.leading, 16)
//            }
//
//            Spacer()
//
//            if case .recording = vm.state {
//                Button(action: {
//                    if canFinishRecording {
//                        vm.finishRecording()
//                    }
//                }) {
//                    Image(systemName: "checkmark")
//                        .font(.system(size: 18, weight: .semibold))
//                        .foregroundColor(Color.white)
//                        .frame(width: 32, height: 32)
//                        .background(
//                            Circle()
//                                .fill(canFinishRecording ? Color("orange") : Color.gray.opacity(0.4))
//                        )
//                        .shadow(radius: canFinishRecording ? 2 : 0)
//                }
//                .disabled(!canFinishRecording)
//                .padding(.trailing, 16)
//            }
//        }
//        .overlay(
//            VStack(spacing: 6) {
//                RoundedRectangle(cornerRadius: 3)
//                    .fill(Color.gray.opacity(0.4))
//                    .frame(width: 40, height: 4)
//
//                Text(titleForState)
//                    .font(.system(size: 24, weight: .bold))
//                    .foregroundColor(Color("brown"))
//            }
//        )
//        .padding(.top, 12)
//    }
//
//    // MARK: - IdleRecordView
//
//    struct IdleRecordView: View {
//        let onStart: () -> Void
//
//        var body: some View {
//            VStack {
//                Spacer()
//                Button(action: onStart) {
//                    Image(systemName: "mic.fill")
//                        .font(.system(size: 70))
//                        .foregroundColor(Color("brown"))
//                        .padding(60)
//                        .background(.ultraThinMaterial)
//                        .clipShape(Circle())
//                }
//                Spacer()
//            }
//            .frame(maxWidth: .infinity, maxHeight: .infinity)
//            .background(
//                LinearGradient(
//                    colors: [Color("white"), Color("blue")],
//                    startPoint: .top,
//                    endPoint: .bottom
//                )
//                .ignoresSafeArea()
//            )
//        }
//    }
//
//    // MARK: - RecordingView
//
//    struct RecordingView: View {
//        let elapsed: TimeInterval
//        let level: Float
//        let onFinish: () -> Void
//        @Binding var canFinishRecording: Bool
//
//        let onFloorSelected: (Int) -> Void
//        let onCrowdSelected: (Int) -> Void
//
//        @State private var selectedCrowdedness: Int? = nil
//        @State private var selectedFloor: Int? = nil
//
//        private var canFinishInternal: Bool {
//            elapsed >= 15.0 && selectedCrowdedness != nil && selectedFloor != nil
//        }
//
//        private var progress: Double {
//            min(elapsed / 60.0, 1.0)
//        }
//
//        var body: some View {
//            ZStack {
//                LinearGradient(
//                    colors: [Color("white"), Color("blue")],
//                    startPoint: .top,
//                    endPoint: .bottom
//                )
//                .ignoresSafeArea()
//
//                VStack(spacing: 0) {
//                    Spacer()
//
//                    ZStack {
//                        Circle()
//                            .stroke(Color("white").opacity(0.3), lineWidth: 16)
//                            .frame(width: 200, height: 200)
//
//                        Circle()
//                            .trim(from: 0, to: progress)
//                            .stroke(Color("orange"), style: StrokeStyle(lineWidth: 16, lineCap: .round))
//                            .frame(width: 200, height: 200)
//                            .rotationEffect(.degrees(-90))
//                            .animation(.linear(duration: 0.5), value: progress)
//
//                        ZStack {
//                            Circle()
//                                .fill(Color.white.opacity(0.9))
//                                .frame(width: 140, height: 140)
//                                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
//
//                            AnimatedWaveIcon(level: level)
//                                .frame(width: 60, height: 60)
//                        }
//                    }
//
//                    Spacer()
//
//                    VStack(spacing: 8) {
//                        Text(String(format: "%02d:%02d",
//                                    Int(elapsed) / 60,
//                                    Int(elapsed) % 60))
//                        .font(.system(size: 48, weight: .regular))
//                        .foregroundColor(Color("brown"))
//
//                        if !canFinishInternal {
//                            Text("Record at least 15 seconds")
//                                .font(.system(size: 16, weight: .medium))
//                                .foregroundColor(Color("brown").opacity(0.6))
//                        }
//                    }
//                    .padding(.bottom, 24)
//
//                    FloorSelector(
//                        selectedFloor: Binding<Int?>(
//                            get: { selectedFloor },
//                            set: { newValue in
//                                selectedFloor = newValue
//                                if let floor = newValue {
//                                    onFloorSelected(floor)
//                                }
//                            }
//                        )
//                    )
//                    .padding(.bottom, 16)
//
//                    CrowdednessSelector(
//                        selectedLevel: Binding<Int?>(
//                            get: { selectedCrowdedness },
//                            set: { newValue in
//                                selectedCrowdedness = newValue
//                                if let crowd = newValue {
//                                    onCrowdSelected(crowd)
//                                }
//                            }
//                        )
//                    )
//                    .padding(.bottom, 24)
//
//                }
//                .onChange(of: canFinishInternal) { newValue in
//                    canFinishRecording = newValue
//                }
//                .onAppear {
//                    canFinishRecording = canFinishInternal
//                }
//            }
//        }
//    }
//
//    // MARK: - Animated Wave Icon
//
//    struct AnimatedWaveIcon: View {
//        let level: Float
//        @State private var animationPhase: CGFloat = 0
//
//        private var normalized: CGFloat {
//            CGFloat(max(0, min(1, (level + 80) / 80)))
//        }
//
//        var body: some View {
//            HStack(alignment: .center, spacing: 3) {
//                ForEach(0..<5, id: \.self) { index in
//                    RoundedRectangle(cornerRadius: 2)
//                        .fill(Color("blue"))
//                        .frame(width: 6, height: barHeight(for: index))
//                        .animation(
//                            .easeInOut(duration: 0.3)
//                            .repeatForever(autoreverses: true)
//                            .delay(Double(index) * 0.1),
//                            value: animationPhase
//                        )
//                }
//            }
//            .onAppear { animationPhase = 1 }
//        }
//
//        private func barHeight(for index: Int) -> CGFloat {
//            let baseHeight: CGFloat = 20
//            let maxHeight: CGFloat = 50
//
//            let heightMultiplier: CGFloat
//            switch index {
//            case 0, 4: heightMultiplier = 0.5
//            case 1, 3: heightMultiplier = 0.8
//            case 2: heightMultiplier = 1.0
//            default: heightMultiplier = 0.5
//            }
//
//            let levelEffect = 0.3 + (normalized * 0.7)
//            let animatedHeight = baseHeight + (maxHeight - baseHeight) * heightMultiplier * levelEffect
//
//            let phase = sin(animationPhase * .pi * 2 + Double(index) * 0.5) * 0.3 + 0.7
//            return animatedHeight * phase
//        }
//    }
//
//    // MARK: - ResultView
//
//    struct ResultView: View {
//        let category: NoiseCategory
//        let placeId: String
//        @ObservedObject var commentsVM: PlaceCommentsViewModel
//        let onLog: (_ source: NoiseSource) -> Void
//        let onPostComment: (_ text: String, _ tagsCSV: String) -> Void
//
//        @State private var selectedNoiseSource: NoiseSource = .outside
//
//        private var message: String {
//            switch category {
//            case .Quiet: return "Quiet noise volume"
//            case .veryQuiet: return "Very Quiet noise volume"
//            case .normal: return "Normal noise volume"
//            case .loud: return "Loud noise volume"
//            case .veryLoud: return "Very Loud noise volume"
//            }
//        }
//
////        private var backgroundColor: LinearGradient {
////            switch category {
////            case .Quiet, .veryQuiet:
////                return LinearGradient(colors: [Color("white"), Color("blue")],
////                                      startPoint: .top, endPoint: .bottom)
////            case .normal:
////                return LinearGradient(colors: [Color("white"), Color("orange")],
////                                      startPoint: .top, endPoint: .bottom)
////            case .loud, .veryLoud:
////                return LinearGradient(colors: [Color("white"), Color("red")],
////                                      startPoint: .top, endPoint: .bottom)
////            }
////        }
//        private var backgroundColor: Color {
//            Color("white")
//        }
//        private var gaugeValue: Double {
//            switch category {
//            case .Quiet: return 0.1
//            case .veryQuiet: return 0.3
//            case .normal: return 0.5
//            case .loud: return 0.8
//            case .veryLoud: return 1.0
//            }
//        }
//
//        private var shouldShowNoiseSourceQuestion: Bool {
//            switch category {
//            case .normal, .loud, .veryLoud: return true
//            case .Quiet, .veryQuiet: return false
//            }
//        }
//
//        var body: some View {
//            NavigationStack {
//                ZStack {
//                    backgroundColor.ignoresSafeArea()
//
//                    VStack(spacing: 0) {
//                        Spacer().frame(height: 80)
//
//                        VStack(spacing: 10) {
//                            Text(message)
//                                .font(.title2)
//                                .fontWeight(.bold)
//                                .foregroundColor(Color("brown"))
//                        }
//                        .padding(.top, 10)
//
//                        ZStack(alignment: .bottom) {
//                            CharacterFace(category: category)
//                                .frame(width: UIScreen.main.bounds.width * 0.85)
//                                .frame(height: UIScreen.main.bounds.height * 0.45)
//                                .offset(y: 20)
//
//                            VStack(spacing: 12) {
//                                NoiseGaugeView(value: gaugeValue)
//                                    .frame(height: 140)
//                                    .padding(.horizontal, 40)
//                                    .offset(y: -40)
//                                Circle()
//                                    .fill(Color("white"))
//                                    .frame(width: 14, height: 14)
//                                    .padding(.top, 8)
//                                    .offset(y: -40)
//                            }
//
//                            if shouldShowNoiseSourceQuestion {
//                                VStack(spacing: 8) {
//                                    Text("Where does most of the noise come from?")
//                                        .font(.system(size: 16, weight: .semibold))
//                                        .foregroundColor(Color("brown"))
//                                        .multilineTextAlignment(.center)
//
//                                    Picker("Noise source", selection: $selectedNoiseSource) {
//                                        ForEach(NoiseSource.allCases) { source in
//                                            Text(source.title).tag(source)
//                                        }
//                                    }
//                                    .pickerStyle(.segmented)
//
//                                    Text(selectedNoiseSource.exampleText)
//                                        .font(.footnote)
//                                        .foregroundColor(Color("brown").opacity(0.8))
//                                        .multilineTextAlignment(.center)
//                                }
//                                .padding(.horizontal, 20)
//                                .offset(y: 150)
//                            }
//
//                            NavigationLink {
//                                CommentComposerView(placeId: placeId) { text, tagsCSV in
//                                    onPostComment(text, tagsCSV)
//                                }
//                            } label: {
//                                Text("Leave a comment!")
//                                    .font(.system(size: 20, weight: .medium))
//                                    .foregroundColor(Color("brown"))
//                                    .padding(.horizontal, 50)
//                                    .padding(.vertical, 16)
//                                    .underline(true, color: Color("brown"))
//                            }
//                            .offset(y: 240)
//                            .simultaneousGesture(TapGesture().onEnded {
//                                onLog(selectedNoiseSource)
//                            })
//                        }
//
//                        Spacer()
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: - CharacterFace
//
//    struct CharacterFace: View {
//        let category: NoiseCategory
//
//        private var imageName: String {
//            switch category {
//            case .Quiet, .veryQuiet: return "character_low"
//            case .normal: return "character_normal"
//            case .loud, .veryLoud: return "character_high"
//            }
//        }
//
//        var body: some View {
//            Image(imageName)
//                .resizable()
//                .scaledToFit()
//        }
//    }
//
//    // MARK: - GaugeArc
//
//    struct GaugeArc: Shape {
//        func path(in rect: CGRect) -> Path {
//            let size = min(rect.width, rect.height)
//            let radius = size / 2
//            let center = CGPoint(x: rect.midX, y: rect.maxY)
//
//            var path = Path()
//            path.addArc(center: center,
//                        radius: radius,
//                        startAngle: .degrees(180),
//                        endAngle: .degrees(0),
//                        clockwise: false)
//            return path
//        }
//    }
//
//    // MARK: - NoiseGaugeView
//
//    struct NoiseGaugeView: View {
//        let value: Double
//
//        var body: some View {
//            GeometryReader { geo in
//                let size = min(geo.size.width, geo.size.height)
//                let lineWidth = size * 0.18
//                let clamped = max(0, min(1, value))
//
//                ZStack {
//                    GaugeArc()
//                        .stroke(Color("white").opacity(0.25),
//                                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
//
//                    GaugeArc()
//                        .trim(from: 0, to: clamped)
//                        .stroke(Color.white,
//                                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
//                }
//            }
//        }
//    }
//
//    // MARK: - CrowdednessSelector
//
//    struct CrowdednessSelector: View {
//        @Binding var selectedLevel: Int?
//
//        var body: some View {
//            VStack(spacing: 16) {
//                Text("How crowded is the place?")
//                    .font(.title3)
//                    .fontWeight(.semibold)
//                    .foregroundColor(Color("brown"))
//
//                ZStack {
//                    RoundedRectangle(cornerRadius: 36)
//                        .fill(Color("white").opacity(0.3))
//                        .frame(height: 80)
//                        .padding(.horizontal, 10)
//
//                    HStack(spacing: 20) {
//                        ForEach(1...5, id: \.self) { level in
//                            Button(action: {
//                                selectedLevel = level
//                            }) {
//                                Image(systemName: "figure.arms.open")
//                                    .font(.system(size: 36))
//                                    .foregroundColor(
//                                        selectedLevel != nil && level <= selectedLevel!
//                                        ? Color("brown")
//                                        : Color("brown").opacity(0.3)
//                                    )
//                                    .frame(width: 50, height: 70)
//                            }
//                        }
//                    }
//                }
//            }
//            .padding(.horizontal, 20)
//        }
//    }
//}
//
//// MARK: - FloorSelector
//
//struct FloorSelector: View {
//    @Binding var selectedFloor: Int?
//
//    let floors = [1, 2, 3, 4]
//
//    var body: some View {
//        VStack(spacing: 16) {
//            Text("Which floor are you on?")
//                .font(.title3)
//                .fontWeight(.semibold)
//                .foregroundColor(Color("brown"))
//
//            ZStack {
//                RoundedRectangle(cornerRadius: 36)
//                    .fill(Color("white").opacity(0.3))
//                    .frame(height: 60)
//                    .padding(.horizontal, 10)
//
//                HStack(spacing: 20) {
//                    ForEach(floors, id: \.self) { floor in
//                        Button(action: {
//                            selectedFloor = floor
//                        }) {
//                            Text("\(floor)")
//                                .font(.system(size: 26, weight: .bold))
//                                .foregroundColor(
//                                    selectedFloor == floor
//                                    ? Color("brown")
//                                    : Color("brown").opacity(0.3)
//                                )
//                                .frame(width: 50, height: 70)
//                        }
//                    }
//                }
//            }
//        }
//        .padding(.horizontal, 20)
//    }
//}
//

//
//  NoiseSheetView.swift
//  recordingsheet
//
//  Created by Sarah Alnasser on 30/11/2025.
//

import FirebaseFirestore
import SwiftUI

// MARK: - NoiseSheetView

struct NoiseSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm: NoiseSessionViewModel
    @ObservedObject var commentsVM: PlaceCommentsViewModel
    @State private var canFinishRecording = false
    @State private var hasSavedLog = false

    init(vm: NoiseSessionViewModel, commentsVM: PlaceCommentsViewModel) {
        _vm = StateObject(wrappedValue: vm)
        self.commentsVM = commentsVM
    }

    // MARK: - Derived State

    private var titleForState: String {
        switch vm.state {
        case .idle:
            return "Record noise level"
        case .recording:
            return "Recording…"
        case .result:
            return "Result"
        }
    }

    private var isResultState: Bool {
        if case .result = vm.state {
            return true
        }
        return false
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {

                Group {
                    switch vm.state {
                    case .idle:
                        IdleRecordView(onStart: vm.startRecording)

                    case .recording:
                        RecordingView(
                            elapsed: vm.elapsed,
                            level: vm.visualLevel,
                            onFinish: vm.finishRecording,
                            canFinishRecording: $canFinishRecording,
                            onFloorSelected: { floor in
                                vm.selectedFloor = floor
                            },
                            onCrowdSelected: { crowd in
                                vm.crowdLevel = crowd
                            }
                        )

                    case .result(let category):
                        ResultView(
                            category: category,
                            placeId: vm.currentPlaceId,
                            commentsVM: commentsVM,
                            onPostComment: { text, tagsCSV in
                                let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
                                let cleanedTags = tagsCSV.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !cleanedText.isEmpty || !cleanedTags.isEmpty else { return }

                                Task {
                                    if !hasSavedLog {
                                        await vm.logResult(userId: AnonymousUser.id)
                                        hasSavedLog = true
                                    }
                                    await commentsVM.addComment(text: cleanedText, tagsCSV: cleanedTags)
                                    dismiss()
                                }
                            }
                        )
                    }
                }
                .animation(.easeInOut, value: vm.state)

                header
            }
            .ignoresSafeArea(edges: .top)
            .interactiveDismissDisabled(isResultState)
            .navigationBarHidden(true)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            if isResultState {
                Button(action: {
                    Task {
                        if !hasSavedLog {
                            await vm.logResult(userId: AnonymousUser.id)
                            hasSavedLog = true
                        }
                        dismiss()
                    }
                }) {
                    Text("Save")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("brown"))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(Color.white.opacity(0.9))
                        )
                }
                .padding(.leading, 16)
            } else {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("brown"))
                        .frame(width: 32, height: 32)
                        .background(
                            Circle().fill(Color.white.opacity(0.9))
                        )
                }
                .padding(.leading, 16)
            }

            Spacer()

            if case .recording = vm.state {
                Button(action: {
                    if canFinishRecording {
                        vm.finishRecording()
                    }
                }) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color.white)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle()
                                .fill(canFinishRecording ? Color("orange") : Color.gray.opacity(0.4))
                        )
                        .shadow(radius: canFinishRecording ? 2 : 0)
                }
                .disabled(!canFinishRecording)
                .padding(.trailing, 16)
            }
        }
        .overlay(
            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.gray.opacity(0.4))
                    .frame(width: 40, height: 4)

                if !isResultState {
                    Text(titleForState)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("brown"))
                }
            }
        )
        .padding(.top, 12)
    }

    // MARK: - IdleRecordView

    struct IdleRecordView: View {
        let onStart: () -> Void

        var body: some View {
            VStack {
                Spacer()
                Button(action: onStart) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 70))
                        .foregroundColor(Color("brown"))
                        .padding(60)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                LinearGradient(
                    colors: [Color("white"), Color("blue")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
        }
    }

    // MARK: - RecordingView

    struct RecordingView: View {
        let elapsed: TimeInterval
        let level: Float
        let onFinish: () -> Void
        @Binding var canFinishRecording: Bool

        let onFloorSelected: (Int) -> Void
        let onCrowdSelected: (Int) -> Void

        @State private var selectedCrowdedness: Int? = nil
        @State private var selectedFloor: Int? = nil

        private var canFinishInternal: Bool {
            elapsed >= 15.0 && selectedCrowdedness != nil && selectedFloor != nil
        }

        private var progress: Double {
            min(elapsed / 60.0, 1.0)
        }

        var body: some View {
            ZStack {
                LinearGradient(
                    colors: [Color("white"), Color("blue")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()

                    ZStack {
                        Circle()
                            .stroke(Color("white").opacity(0.3), lineWidth: 16)
                            .frame(width: 200, height: 200)

                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(Color("orange"), style: StrokeStyle(lineWidth: 16, lineCap: .round))
                            .frame(width: 200, height: 200)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 0.5), value: progress)

                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.9))
                                .frame(width: 140, height: 140)
                                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)

                            AnimatedWaveIcon(level: level)
                                .frame(width: 60, height: 60)
                        }
                    }

                    Spacer()

                    VStack(spacing: 8) {
                        Text(String(format: "%02d:%02d",
                                    Int(elapsed) / 60,
                                    Int(elapsed) % 60))
                        .font(.system(size: 48, weight: .regular))
                        .foregroundColor(Color("brown"))

                        if !canFinishInternal {
                            Text("Record at least 15 seconds")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color("brown").opacity(0.6))
                        }
                    }
                    .padding(.bottom, 24)

                    FloorSelector(
                        selectedFloor: Binding<Int?>(
                            get: { selectedFloor },
                            set: { newValue in
                                selectedFloor = newValue
                                if let floor = newValue {
                                    onFloorSelected(floor)
                                }
                            }
                        )
                    )
                    .padding(.bottom, 16)

                    CrowdednessSelector(
                        selectedLevel: Binding<Int?>(
                            get: { selectedCrowdedness },
                            set: { newValue in
                                selectedCrowdedness = newValue
                                if let crowd = newValue {
                                    onCrowdSelected(crowd)
                                }
                            }
                        )
                    )
                    .padding(.bottom, 24)

                }
                .onChange(of: canFinishInternal) { newValue in
                    canFinishRecording = newValue
                }
                .onAppear {
                    canFinishRecording = canFinishInternal
                }
            }
        }
    }

    // MARK: - Animated Wave Icon

    struct AnimatedWaveIcon: View {
        let level: Float
        @State private var animationPhase: CGFloat = 0

        private var normalized: CGFloat {
            CGFloat(max(0, min(1, (level + 80) / 80)))
        }

        var body: some View {
            HStack(alignment: .center, spacing: 3) {
                ForEach(0..<5, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color("blue"))
                        .frame(width: 6, height: barHeight(for: index))
                        .animation(
                            .easeInOut(duration: 0.3)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.1),
                            value: animationPhase
                        )
                }
            }
            .onAppear { animationPhase = 1 }
        }

        private func barHeight(for index: Int) -> CGFloat {
            let baseHeight: CGFloat = 20
            let maxHeight: CGFloat = 50

            let heightMultiplier: CGFloat
            switch index {
            case 0, 4: heightMultiplier = 0.5
            case 1, 3: heightMultiplier = 0.8
            case 2: heightMultiplier = 1.0
            default: heightMultiplier = 0.5
            }

            let levelEffect = 0.3 + (normalized * 0.7)
            let animatedHeight = baseHeight + (maxHeight - baseHeight) * heightMultiplier * levelEffect

            let phase = sin(animationPhase * .pi * 2 + Double(index) * 0.5) * 0.3 + 0.7
            return animatedHeight * phase
        }
    }

    // MARK: - ResultView

    struct ResultView: View {
        let category: NoiseCategory
        let placeId: String
        @ObservedObject var commentsVM: PlaceCommentsViewModel
        let onPostComment: (_ text: String, _ tagsCSV: String) -> Void

        @State private var selectedNoiseSource: NoiseSource = .outside

        private var message: String {
            switch category {
            case .Quiet: return "Quiet noise volume"
            case .veryQuiet: return "Very Quiet noise volume"
            case .normal: return "Normal noise volume"
            case .loud: return "Loud noise volume"
            case .veryLoud: return "Very Loud noise volume"
            }
        }

        private var backgroundColor: Color {
            Color("white")
        }

        private var gaugeValue: Double {
            switch category {
            case .Quiet: return 0.1
            case .veryQuiet: return 0.3
            case .normal: return 0.5
            case .loud: return 0.8
            case .veryLoud: return 1.0
            }
        }

        private var shouldShowNoiseSourceQuestion: Bool {
            switch category {
            case .normal, .loud, .veryLoud: return true
            case .Quiet, .veryQuiet: return false
            }
        }

        var body: some View {
            ZStack {
                backgroundColor.ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer().frame(height: 50)

                    VStack(spacing: 10) {
                        Text(message)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color("brown"))
                    }
                    .padding(.top, 10)

                    ZStack(alignment: .bottom) {
                        CharacterFace(category: category)
                            .frame(width: UIScreen.main.bounds.width * 0.85)
                            .frame(height: UIScreen.main.bounds.height * 0.45)
                            .offset(y: 20)

                        VStack(spacing: 12) {
                            NoiseGaugeView(value: gaugeValue)
                                .frame(height: 140)
                                .padding(.horizontal, 40)
                                .offset(y: -40)
                            Circle()
                                .fill(Color("white"))
                                .frame(width: 14, height: 14)
                                .padding(.top, 8)
                                .offset(y: -40)
                        }

                        if shouldShowNoiseSourceQuestion {
                            VStack(spacing: 8) {
                                Text("Where does most of the noise come from?")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color("brown"))
                                    .multilineTextAlignment(.center)

                                Picker("Noise source", selection: $selectedNoiseSource) {
                                    ForEach(NoiseSource.allCases) { source in
                                        Text(source.title).tag(source)
                                    }
                                }
                                .pickerStyle(.segmented)

                                Text(selectedNoiseSource.exampleText)
                                    .font(.footnote)
                                    .foregroundColor(Color("brown").opacity(0.8))
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.horizontal, 20)
                            .offset(y: 150)
                        }

                        NavigationLink {
                            CommentComposerView(placeId: placeId) { text, tagsCSV in
                                onPostComment(text, tagsCSV)
                            }
                        } label: {
                            Text("Leave a comment!")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(Color("brown"))
                                .padding(.horizontal, 50)
                                .padding(.vertical, 16)
                                .underline(true, color: Color("brown"))
                        }
                        .offset(y: 240)
                    }

                    Spacer()
                }
            }
        }
    }

    // MARK: - CharacterFace

    struct CharacterFace: View {
        let category: NoiseCategory

        private var imageName: String {
            switch category {
            case .Quiet, .veryQuiet: return "character_low"
            case .normal: return "character_normal"
            case .loud, .veryLoud: return "character_high"
            }
        }

        var body: some View {
            Image(imageName)
                .resizable()
                .scaledToFit()
        }
    }

    // MARK: - GaugeArc

    struct GaugeArc: Shape {
        func path(in rect: CGRect) -> Path {
            let size = min(rect.width, rect.height)
            let radius = size / 2
            let center = CGPoint(x: rect.midX, y: rect.maxY)

            var path = Path()
            path.addArc(center: center,
                        radius: radius,
                        startAngle: .degrees(180),
                        endAngle: .degrees(0),
                        clockwise: false)
            return path
        }
    }

    // MARK: - NoiseGaugeView

    struct NoiseGaugeView: View {
        let value: Double

        var body: some View {
            GeometryReader { geo in
                let size = min(geo.size.width, geo.size.height)
                let lineWidth = size * 0.18
                let clamped = max(0, min(1, value))

                ZStack {
                    GaugeArc()
                        .stroke(Color("white").opacity(0.25),
                                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

                    GaugeArc()
                        .trim(from: 0, to: clamped)
                        .stroke(Color.white,
                                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                }
            }
        }
    }

    // MARK: - CrowdednessSelector

    struct CrowdednessSelector: View {
        @Binding var selectedLevel: Int?

        var body: some View {
            VStack(spacing: 16) {
                Text("How crowded is the place?")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(Color("brown"))

                ZStack {
                    RoundedRectangle(cornerRadius: 36)
                        .fill(Color("white").opacity(0.3))
                        .frame(height: 80)
                        .padding(.horizontal, 10)

                    HStack(spacing: 20) {
                        ForEach(1...5, id: \.self) { level in
                            Button(action: {
                                selectedLevel = level
                            }) {
                                Image(systemName: "figure.arms.open")
                                    .font(.system(size: 36))
                                    .foregroundColor(
                                        selectedLevel != nil && level <= selectedLevel!
                                        ? Color("brown")
                                        : Color("brown").opacity(0.3)
                                    )
                                    .frame(width: 50, height: 70)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - FloorSelector

struct FloorSelector: View {
    @Binding var selectedFloor: Int?

    let floors = [1, 2, 3, 4]

    var body: some View {
        VStack(spacing: 16) {
            Text("Which floor are you on?")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color("brown"))

            ZStack {
                RoundedRectangle(cornerRadius: 36)
                    .fill(Color("white").opacity(0.3))
                    .frame(height: 60)
                    .padding(.horizontal, 10)

                HStack(spacing: 20) {
                    ForEach(floors, id: \.self) { floor in
                        Button(action: {
                            selectedFloor = floor
                        }) {
                            Text("\(floor)")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(
                                    selectedFloor == floor
                                    ? Color("brown")
                                    : Color("brown").opacity(0.3)
                                )
                                .frame(width: 50, height: 70)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }
}
