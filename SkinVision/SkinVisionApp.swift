//
//  SkinVisionApp.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/25/25.
//

import SwiftUI

@main
struct SkinVisionApp: App {
    @StateObject private var scanVM = ScanViewModel()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
                    .environmentObject(scanVM)
            }
        }
    }
}
