//
//  NoiseModels.swift
//  recordingsheet
//
//  Created by Sarah Alnasser on 30/11/2025.
//
import Foundation

struct NoiseLog: Identifiable, Codable {
    let id: String
    let placeId: String
    let userId: String
    let timestamp: Date

    let category: NoiseCategory
    let averageDb: Float

    let crowdLevel: Int
    let floor: Int
    let timeSlotID: String
    let source: NoiseSource?
    let noiseCuz: String?
}
enum NoiseSessionState: Equatable {
    case idle
    case recording
    case result(NoiseCategory)
}

enum NoiseCategory: String, Codable, Equatable {
    case veryQuiet
    case Quiet
    case normal
    case loud
    case veryLoud
}

struct NoiseAnalyzer {
    func category(for averageDb: Float) -> NoiseCategory {
        switch averageDb {
        case ..<(-50):
            return .veryQuiet
        case -50 ..< -35:
            return .Quiet
        case -35 ..< -20:
            return .normal
        case -20 ..< -5:
            return .loud
        default: // -5 ... 0 and anything else out of range
            return .veryLoud
        }
    }
}

// MARK: - NoiseSource

enum NoiseSource: String, CaseIterable, Identifiable, Codable {
    case outside
    case music
    case machine
    case conversation

    var id: Self { self }

    var title: String {
        switch self {
        case .outside:      return "Outside"
        case .music:        return "Music"
        case .machine:      return "Machine"
        case .conversation: return "People"
        }
    }

    var exampleText: String {
        switch self {
        case .outside:      return "Examples: cars, construction, traffic"
        case .music:        return "Examples: speakers, TV, background music"
        case .machine:      return "Examples: AC, printer, fans, machines"
        case .conversation: return "Examples: people talking, group discussion"
        }
    }
}

