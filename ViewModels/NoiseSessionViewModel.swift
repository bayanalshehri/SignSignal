//
//  NoiseSessionViewModel.swift
//  recordingsheet
//
//  Created by Sarah Alnasser on 30/11/2025.

import Foundation
import Combine

@MainActor
class NoiseSessionViewModel: ObservableObject {

    @Published var state: NoiseSessionState = .idle
    @Published var elapsed: TimeInterval = 0.0
    @Published var visualLevel: Float = 0.0
    
    @Published var noiseCuz: String = ""

    // ✅ user inputs while recording
    @Published var selectedFloor: Int = 1
    @Published var crowdLevel: Int = 3          // 1...5
    @Published var selectedSource: NoiseSource? = nil

    private let recorder: AudioRecorderService
    private let analyzer: NoiseAnalyzer
    private let repo: NoiseLogRepository
    private let maxDuration: TimeInterval = 60

    private var samples: [Float] = []

    // ✅ we must know which place we’re recording for
    private let placeId: String
    
    var currentPlaceId: String { placeId }

    init(
        placeId: String,
        recorder: AudioRecorderService,
        analyzer: NoiseAnalyzer,
        repo: NoiseLogRepository
    ) {
        self.placeId = placeId
        self.recorder = recorder
        self.analyzer = analyzer
        self.repo = repo

        recorder.levelDidChange = { [weak self] level in
            guard let self else { return }
            Task { @MainActor in
                self.visualLevel = level
                self.samples.append(level)
            }
        }

        recorder.timeDidChange = { [weak self] t in
            guard let self else { return }
            Task { @MainActor in
                self.elapsed = t
            }
        }
    }

    func startRecording() {
        state = .recording
        samples.removeAll()
        elapsed = 0
        try? recorder.startRecording(maxDuration: maxDuration)
    }

    func finishRecording() {
        recorder.stopRecording()

        let avg = samples.isEmpty ? 0 : samples.reduce(0, +) / Float(samples.count)
        let category = analyzer.category(for: avg)
        state = .result(category)
    }

    func logResult(userId: String) async {
        guard case let .result(category) = state else { return }

        let avg = samples.isEmpty ? 0 : samples.reduce(0, +) / Float(samples.count)
        let now = Date()

        let slotId = TimeSlotResolver.slotId(for: now)

        let log = NoiseLog(
            id: UUID().uuidString,
            placeId: placeId,
            userId: userId,
            timestamp: now,
            category: category,
            averageDb: avg,
            crowdLevel: crowdLevel,
            floor: selectedFloor,
            timeSlotID: slotId,
            source: selectedSource,
            noiseCuz: noiseCuz.isEmpty ? nil : noiseCuz// ✅ save "Outside/Music/Machine/People"
        )


        do {
            try await repo.upload(log: log)
            print("✅ Uploaded log for place:", placeId)
        } catch {
            print("❌ Upload failed:", error.localizedDescription)
        }
    }
}

