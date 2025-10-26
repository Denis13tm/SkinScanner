//
//  Untitled.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/25/25.
//

import Foundation
import UIKit

enum RiskLevel: String, Codable, Equatable {
    case low, medium, high
}

struct ScanResult: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let imageFilename: String
    let type: String
    let risk: RiskLevel
    let confidence: Double
    let topPredictions: [String: Double]?
    
    init(id: UUID = .init(),
         date: Date = Date(),
         imageFilename: String,
         type: String,
         risk: RiskLevel,
         confidence: Double,
         topPredictions: [String: Double]? = nil) {
        self.id = id
        self.date = date
        self.imageFilename = imageFilename
        self.type = type
        self.risk = risk
        self.confidence = confidence
        self.topPredictions = topPredictions
    }
}
