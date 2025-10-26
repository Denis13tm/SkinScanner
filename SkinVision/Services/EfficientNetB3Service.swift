//
//  EfficientNetB3Service.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/26/25.
//

import CoreML
import Vision
import UIKit

final class EfficientNetB3Service {
    
    let vnModel: VNCoreMLModel
    
    init() {
        guard let modelURL = Bundle.main.url(forResource: "EfficientNetB3_Labeled", withExtension: "mlmodelc"),
              let mlModel = try? MLModel(contentsOf: modelURL),
              let vnModel = try? VNCoreMLModel(for: mlModel) else {
            fatalError("❌ EfficientNetB3_Labeled model not found or failed to load")
        }
        self.vnModel = vnModel
        print("✅ EfficientNetB3 model loaded successfully!")
    }
    
    func predict(image: UIImage, completion: @escaping ([VNClassificationObservation]) -> Void) {
        guard let ciImage = CIImage(image: image.resizeTo(size: CGSize(width: 300, height: 300))) else { return }
        
        let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
        let request = VNCoreMLRequest(model: vnModel) { request, error in
            guard let results = request.results as? [VNClassificationObservation] else {
                print("❌ No results or error: \(error?.localizedDescription ?? "unknown")")
                return
            }
            
            // Sort by confidence (descending)
            let topResults = Array(results.prefix(3))
            
            DispatchQueue.main.async {
                completion(topResults)
            }
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                print("❌ Prediction failed: \(error.localizedDescription)")
            }
        }
    }
}

extension UIImage {
    func resizeTo(size: CGSize) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
        self.draw(in: CGRect(origin: .zero, size: size))
        let resized = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resized ?? self
    }
}
