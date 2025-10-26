//
//  AIService.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/25/25.
//

import UIKit
import Vision

final class AIService {
    static let shared = AIService()
    private let efficientNet = EfficientNetB3Service()
    private init() {}

    func analyzeImage(filename: String) async -> ScanResult {
        let url = LocalStorage.shared.imagesDirectory.appendingPathComponent(filename)
        guard let uiImage = UIImage(contentsOfFile: url.path),
              let cgImage = uiImage.cgImage else {
            print("⚠️ Rasm topilmadi: \(filename)")
            return ScanResult(imageFilename: filename, type: "unknown", risk: .medium, confidence: 0.5, topPredictions: nil)
        }

        let handler = VNImageRequestHandler(cgImage: cgImage)
        var observations: [VNClassificationObservation] = []

        let request = VNCoreMLRequest(model: EfficientNetB3Service().vnModel) { request, _ in
            observations = (request.results as? [VNClassificationObservation]) ?? []
        }

        do { try handler.perform([request]) }
        catch { print("❌ Model ishlov berishda xato: \(error)") }

        guard let best = observations.first else {
            return ScanResult(imageFilename: filename, type: "unknown", risk: .medium, confidence: 0, topPredictions: nil)
        }

        // ✅ Top 3 dictionary yasaymiz
        let top3 = Dictionary(uniqueKeysWithValues: observations.prefix(3).map {
            ($0.identifier, Double($0.confidence))
        })

        // ⚠️ Agar model ishonchi juda past bo‘lsa (masalan < 0.3), "uncertain" deb qaytaramiz
        if best.confidence < 0.3 {
            return ScanResult(
                imageFilename: filename,
                type: "uncertain",
                risk: .medium,
                confidence: Double(best.confidence),
                topPredictions: top3
            )
        }

        let identifier = best.identifier.lowercased()
        let confidence = Double(best.confidence)
        let risk: RiskLevel = identifier.contains("cancer") || identifier.contains("malignant")
            ? (confidence > 0.7 ? .high : .medium)
            : .low

        return ScanResult(
            imageFilename: filename,
            type: identifier,
            risk: risk,
            confidence: confidence,
            topPredictions: top3
        )
    }
}
