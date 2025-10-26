//
//  ScanViewModel.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/25/25.
//

import SwiftUI
import Combine

final class ScanViewModel: ObservableObject {
    @Published var scans: [ScanResult] = []
    @Published var isAnalyzing: Bool = false
    @Published var lastResult: ScanResult? = nil
    @Published var shouldRescan: Bool = false
    
    private let storage = LocalStorage.shared
    private let ai = AIService.shared
    
    init() {
        self.scans = storage.loadScans()
    }
    
    func analyze(image: UIImage, replace resultToReplace: ScanResult? = nil) async {
        guard let filename = saveImageToDocs(image: image) else { return }
        isAnalyzing = true
        
        // 🔹 AI tahlilini background’da bajarish
        let result = await ai.analyzeImage(filename: filename)
        
        isAnalyzing = false
        lastResult = result
        
        // ⚠️ Agar model "unknown" yoki "uncertain" desa, saqlamaymiz
        let isLowConfidence = result.type == "unknown" || result.type == "uncertain"
        
        if isLowConfidence {
            print("⚠️ Low confidence scan detected — skipping save.")
            // 🔸 Faqat image’ni ham o‘chiramiz (diskni toza tutish uchun)
            LocalStorage.shared.deleteImage(named: filename)
            return
        }
        
        if let old = resultToReplace,
           let index = scans.firstIndex(where: { $0.id == old.id }) {
            // 🧠 Eski scan’ni yangilaymiz
            scans[index] = result
        } else {
            // 🆕 Yangi scan yaratamiz
            scans.insert(result, at: 0)
        }
        
        storage.save(scans: scans)
    }
    private func saveImageToDocs(image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        let filename = UUID().uuidString + ".jpg"
        let url = LocalStorage.shared.imagesDirectory.appendingPathComponent(filename)
        do {
            try FileManager.default.createDirectory(at: LocalStorage.shared.imagesDirectory, withIntermediateDirectories: true)
            try data.write(to: url)
            return filename
        } catch {
            print("Save image error:", error)
            return nil
        }
    }
    
    func image(for filename: String) -> UIImage? {
        return LocalStorage.shared.loadImage(named: filename)
    }
    
    func delete(scan: ScanResult) {
        if let idx = scans.firstIndex(where: { $0.id == scan.id }) {
            // remove image file
            LocalStorage.shared.deleteImage(named: scan.imageFilename)
            scans.remove(at: idx)
            storage.save(scans: scans)
        }
    }
}
