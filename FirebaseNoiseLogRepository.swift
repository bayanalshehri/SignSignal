//
//  FirebaseNoiseLogRepository.swift
//  Map
//
//  Created by Bayan Alshehri on 21/06/1447 AH.
//
import Foundation
import FirebaseFirestore

final class FirebaseNoiseLogRepository: NoiseLogRepository {

    private let db = Firestore.firestore()

    func upload(log: NoiseLog) async throws {

        // 1) Save log to: places/{placeId}/Logs/{logId}
        let logRef = db.collection("places")
            .document(log.placeId)
            .collection("Logs")
            .document(log.id)

        var logData: [String: Any] = [
            "userId": log.userId,
            "timestamp": Timestamp(date: log.timestamp),
            "avgDb": log.averageDb,
            "noiseCategory": log.category.rawValue,
            "crowdLevel": log.crowdLevel,
            "floor": log.floor,
            "timeSlotID": log.timeSlotID
        ]

        // ✅ Only add if not nil (avoids Firestore nil crash)
        if let source = log.source?.rawValue {
            logData["source"] = source
        }
        
        if let cuz = log.noiseCuz {
            logData["NoiseCuz"] = cuz
        }
        
        try await logRef.setData(logData)

        // 2) Update aggregated stats in: places/{placeId}/slotStats/{timeSlotID}
        let statsRef = db.collection("places")
            .document(log.placeId)
            .collection("slotStats")
            .document(log.timeSlotID)

        try await db.runTransaction { transaction, errorPointer in
            let snapshot: DocumentSnapshot
            do {
                snapshot = try transaction.getDocument(statsRef)
            } catch let err as NSError {
                errorPointer?.pointee = err
                return nil
            }

            let oldCount = (snapshot.data()?["count"] as? Int) ?? 0
            let oldNoiseSum = (snapshot.data()?["noiseSum"] as? Double) ?? 0.0
            let oldCrowdSum = (snapshot.data()?["crowdSum"] as? Double) ?? 0.0

            let newCount = oldCount + 1
            let newNoiseSum = oldNoiseSum + Double(log.averageDb)
            let newCrowdSum = oldCrowdSum + Double(log.crowdLevel)

            let newNoiseAvg = newNoiseSum / Double(newCount)
            let newCrowdAvg = newCrowdSum / Double(newCount)

            transaction.setData([
                "count": newCount,
                "noiseSum": newNoiseSum,
                "crowdSum": newCrowdSum,
                "noiseAvg": newNoiseAvg,
                "crowdAvg": newCrowdAvg
            ], forDocument: statsRef, merge: true)

            return nil
        }
    }
}
