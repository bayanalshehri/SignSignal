//
//  NoiseServices.swift
//  recordingsheet
//
//  Created by Sarah Alnasser on 30/11/2025.
//


//Purpose: Protocols for the “Model / Service” layer.
import Foundation
import AVFoundation

// MARK: - Repository Protocol

protocol NoiseLogRepository {
    func upload(log: NoiseLog) async throws
}

// MARK: - Audio Recorder Protocol

protocol AudioRecorderService: AnyObject {
    var currentLevel: Float { get }          // latest dB value
    var levelDidChange: ((Float) -> Void)? { get set }
    var timeDidChange: ((TimeInterval) -> Void)? { get set }

    func startRecording(maxDuration: TimeInterval) throws
    func stopRecording()
}

// MARK: - Real System Recorder

final class SystemAudioRecorderService: NSObject, AudioRecorderService, AVAudioRecorderDelegate {

    var currentLevel: Float = -80
    var levelDidChange: ((Float) -> Void)?
    var timeDidChange: ((TimeInterval) -> Void)?

    private var recorder: AVAudioRecorder?
    private var meterTimer: Timer?
    private var startDate: Date?

    func startRecording(maxDuration: TimeInterval) throws {
        let session = AVAudioSession.sharedInstance()

        // Configure audio session
        try session.setCategory(.playAndRecord,
                                mode: .default,
                                options: [.defaultToSpeaker])
        try session.setActive(true)

        // Temp file just to satisfy AVAudioRecorder
        let tmpURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("noise-\(UUID().uuidString).m4a")

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue
        ]

        recorder = try AVAudioRecorder(url: tmpURL, settings: settings)
        recorder?.isMeteringEnabled = true
        recorder?.delegate = self
        recorder?.record(forDuration: maxDuration)

        startDate = Date()

        // Timer to poll meters ~10 times per second
        meterTimer = Timer.scheduledTimer(withTimeInterval: 0.1,
                                          repeats: true) { [weak self] _ in
            guard let self, let recorder = self.recorder else { return }

            recorder.updateMeters()
            let power = recorder.averagePower(forChannel: 0)  // ~ -80 ... 0 dB

            self.currentLevel = power

            DispatchQueue.main.async {
                self.levelDidChange?(power)
                if let start = self.startDate {
                    self.timeDidChange?(Date().timeIntervalSince(start))
                }
            }
        }
    }

    func stopRecording() {
        recorder?.stop()
        recorder = nil

        meterTimer?.invalidate()
        meterTimer = nil
    }

    // Just clean up if recorder stops by itself
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder,
                                         successfully flag: Bool) {
        meterTimer?.invalidate()
        meterTimer = nil
    }

    deinit {
        meterTimer?.invalidate()
    }
}

