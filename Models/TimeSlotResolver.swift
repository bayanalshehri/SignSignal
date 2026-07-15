//
//  TimeSlotResolver.swift
//  Map
//
//  Created by Bayan Alshehri on 21/06/1447 AH.
//

import Foundation

enum TimeSlotResolver {

    /// Your 5 slots:
    /// 6-9 am, 10-12, 1-4 pm, 5-8 pm, 8-12 (night)
    static func slotId(for date: Date = Date(), calendar: Calendar = .current) -> String {
        let hour = calendar.component(.hour, from: date)

        switch hour {
        case 6..<9:
            return "6-9"
        case 10..<12:
            return "10-12"
        case 13..<16:
            return "13-16"
        case 17..<20:
            return "17-20"
        case 20..<24:
            return "20-24"
        default:
            // outside your ranges (midnight-6am + 9-10am + 12-1pm + 4-5pm)
            // choose what you prefer; here we map them to nearest reasonable slot
            if hour < 6 { return "20-24" }
            if hour == 9 { return "6-9" }
            if hour == 12 { return "10-12" }
            if hour == 16 { return "13-16" }
            return "17-20" // hour == 4pm -> 16, handled above
        }
    }
}

