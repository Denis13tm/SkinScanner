//
//  ResultView.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/25/25.
//

import SwiftUI

struct ResultView: View {
    @EnvironmentObject var vm: ScanViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showCamera = false
    let result: ScanResult
    
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Scan Result")
                .font(.title2.bold())
            
            if let img = vm.image(for: result.imageFilename) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                    .cornerRadius(12)
                    .shadow(radius: 4)
            }
            
            // ⚠️ Unknown / Uncertain holatlar
            if result.type == "unknown" || result.type == "uncertain" {
                Spacer()
                
                VStack(spacing: 10) {
                    Text("⚠️ Could not confidently classify this image")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Text("Try retaking the photo with better lighting and focus.")
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .font(.subheadline)
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .padding(.horizontal)
                
                Spacer()
                
                Button {
                    // 🗑 Eski "unknown" scan’ni darhol o‘chiramiz
                    vm.delete(scan: result)
                    
                    // 📍 Rescan flag
                    vm.shouldRescan = true
                    
                    // 📍 ResultView yopiladi
                    dismiss()
                } label: {
                    Text("Rescan")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
                
            } else {
                // 🔹 Faqat aniqlangan holatlarda ko‘rsatamiz
                Group {
                    HStack {
                        Text("Type:")
                        Spacer()
                        Text(result.type.capitalized)
                            .bold()
                    }
                    .padding(.horizontal)
                    
                    HStack {
                        Text("Risk:")
                        Spacer()
                        Text(result.risk.rawValue.capitalized)
                            .bold()
                            .foregroundColor(color(for: result.risk))
                    }
                    .padding(.horizontal)
                    
                    HStack {
                        Text("Confidence:")
                        Spacer()
                        Text(String(format: "%.0f%%", result.confidence * 100))
                    }
                    .padding(.horizontal)
                    
                    if let top3 = result.topPredictions {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Top Predictions:")
                                .font(.headline)
                            ForEach(top3.sorted(by: { $0.value > $1.value }), id: \.key) { label, conf in
                                HStack {
                                    Text(label.capitalized)
                                    Spacer()
                                    Text(String(format: "%.1f%%", conf * 100))
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }
                    
                    recommendations
                }
                
                Spacer()
                
                Button {
                    dismiss()
                } label: {
                    Text("Done")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
            }
        }
        .padding()
        .sheet(isPresented: $showCamera) {
            CameraCaptureView { image in
                showCamera = false
                if let newImage = image {
                    Task {
                        await vm.analyze(image: newImage, replace: result)
                        dismiss()
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    var recommendations: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recommendations:")
                .font(.headline)
            switch result.risk {
            case .low:
                Text("Low risk. Monitor the spot and rescan if it changes in shape, size, or color. Consider monthly self-checks.")
            case .medium:
                Text("Medium risk. Consider consulting a dermatologist for further assessment. Keep photo history and compare.")
            case .high:
                Text("High risk. See a dermatologist as soon as possible. Bring this image and history.")
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(10)
        .padding(.horizontal)
    }
    
    func color(for level: RiskLevel) -> Color {
        switch level {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
}

//#Preview {
//    ResultView()
//}
