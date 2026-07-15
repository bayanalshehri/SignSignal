//
//  NoiseMocks.swift
//  recordingsheet
//
//  Created by Sarah Alnasser on 30/11/2025.
//



//Purpose: mocks + preview-only stuff.

#if DEBUG
import Foundation
import SwiftUI

#if DEBUG
final class MockNoiseLogRepository: NoiseLogRepository {
    func upload(log: NoiseLog) async throws {
        _ = try JSONEncoder().encode(log)
    }
}
#endif

final class MockAudioRecorderService: AudioRecorderService {
    var currentLevel: Float = -40
    var levelDidChange: ((Float) -> Void)?
    var timeDidChange: ((TimeInterval) -> Void)?

    private var timer: Timer?
    private var startDate: Date?

    func startRecording(maxDuration: TimeInterval) throws {
        startDate = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self else { return }
            let t = Date().timeIntervalSince(self.startDate ?? Date())
            self.timeDidChange?(t)
            self.currentLevel = Float.random(in: -60 ... 0)
            self.levelDidChange?(self.currentLevel)
            if t >= maxDuration {
                self.stopRecording()
            }
        }
    }

    func stopRecording() {
        timer?.invalidate()
        timer = nil
    }
}
#endif

