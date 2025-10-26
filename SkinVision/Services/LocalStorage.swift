//
//  LocalStorage.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/25/25.
//

import Foundation
import UIKit

final class LocalStorage {
    static let shared = LocalStorage()
    private init() {}
    
    private let scansFile = "scans.json"
    var imagesDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("images")
    }
    
    private var scansURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(scansFile)
    }
    
    func save(scans: [ScanResult]) {
        do {
            let data = try JSONEncoder().encode(scans)
            try data.write(to: scansURL)
        } catch {
            print("Save scans error:", error)
        }
    }
    
    func loadScans() -> [ScanResult] {
        do {
            let data = try Data(contentsOf: scansURL)
            let arr = try JSONDecoder().decode([ScanResult].self, from: data)
            return arr
        } catch {
            return []
        }
    }
    
    func loadImage(named filename: String) -> UIImage? {
        let url = imagesDirectory.appendingPathComponent(filename)
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
    
    func deleteImage(named filename: String) {
        let url = imagesDirectory.appendingPathComponent(filename)
        do {
            if FileManager.default.fileExists(atPath: url.path) {
                try FileManager.default.removeItem(at: url)
            }
        } catch {
            print("Delete image error:", error)
        }
    }
}
