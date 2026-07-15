//
//  TimeSlots.swift
//  Map
//
//  Created by Bayan Alshehri on 21/06/1447 AH.
//
import Foundation

enum TimeSlot: String, CaseIterable, Identifiable {
    case morning6to9 = "6–9 AM"
    case lateMorning10to12 = "10–12"
    case afternoon1to4 = "1–4 PM"
    case evening5to8 = "5–8 PM"
    case night8to12 = "8–12"

    var id: String { rawValue }
}

struct TimeSlotRule {
    let slot: TimeSlot
    let startHour: Int
    let endHour: Int
}

/// Central place for all your slot definitions
enum TimeSlotConfig {
    static let rules: [TimeSlotRule] = [
        .init(slot: .morning6to9,        startHour: 6,  endHour: 9),
        .init(slot: .lateMorning10to12,  startHour: 10, endHour: 12),
        .init(slot: .afternoon1to4,      startHour: 13, endHour: 16),
        .init(slot: .evening5to8,        startHour: 17, endHour: 20),
        .init(slot: .night8to12,         startHour: 20, endHour: 24) // 8PM–12AM
    ]

    static func slot(for date: Date, calendar: Calendar = .current) -> TimeSlot? {
        let hour = calendar.component(.hour, from: date)

        for rule in rules {
            // endHour is exclusive
            if hour >= rule.startHour && hour < rule.endHour {
                return rule.slot
            }
        }
        return nil
    }
}

struct SlotAverages {
    let slot: TimeSlot
    let avgNoiseDb: Double?
    let avgCrowdedness: Double?
    let count: Int
}

enum TimeSlotAverager {

    /// Generic log type your Firebase fetch will map into
    struct LogPoint {
        let timestamp: Date
        let avgDb: Double
        let crowdedness: Int
    }

    static func computeAverages(
        logs: [LogPoint],
        calendar: Calendar = .current
    ) -> [SlotAverages] {

        let grouped = Dictionary(grouping: logs) { log in
            TimeSlotConfig.slot(for: log.timestamp, calendar: calendar)
        }

        return TimeSlot.allCases.map { slot in
            let items = grouped[slot] ?? []
            guard !items.isEmpty else {
                return SlotAverages(slot: slot, avgNoiseDb: nil, avgCrowdedness: nil, count: 0)
            }

            let avgDb = items.map(\.avgDb).reduce(0, +) / Double(items.count)
            let avgCrowd = items.map { Double($0.crowdedness) }.reduce(0, +) / Double(items.count)

            return SlotAverages(slot: slot, avgNoiseDb: avgDb, avgCrowdedness: avgCrowd, count: items.count)
        }
    }
}

