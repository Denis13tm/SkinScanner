//
//  HomeView.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/25/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var vm: ScanViewModel
    @State private var showCamera = false
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("SkinCheck")
                .font(.largeTitle.weight(.semibold))
            Text("Detect early. Stay safe.")
                .foregroundColor(.secondary)
            
            Spacer()
            
            Button(action: { showCamera = true }) {
                HStack {
                    Image(systemName: "camera.on.rectangle")
                    Text("Scan new spot")
                        .font(.headline)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
                .padding(.horizontal)
            }
            
            NavigationLink {
                HistoryView()
                    .environmentObject(vm)
            } label: {
                Text("My Scans (\(vm.scans.count))")
                    .foregroundColor(.blue)
            }
            
            Spacer()
        }
        .sheet(isPresented: $showCamera) {
            CameraCaptureView { image in
                showCamera = false
                if let img = image {
                    Task {
                        await vm.analyze(image: img)
                    }
                }
            }
        }
        .navigationTitle("Home")
        .overlay {
            if vm.isAnalyzing {
                ProgressView("Analyzing…")
                    .progressViewStyle(CircularProgressViewStyle())
                    .padding()
                    .background(.regularMaterial)
                    .cornerRadius(12)
            }
        }
        .onChange(of: vm.lastResult) { new in
            if let res = new {
                // navigate to result screen
                DispatchQueue.main.async {
                    // simple navigation using sheet
                    // you can replace with navigation stack push for production
                    vm.lastResult = res // already set
                }
            }
        }
        .sheet(item: $vm.lastResult) { result in
            ResultView(result: result)
                .environmentObject(vm)
        }
        .onChange(of: vm.shouldRescan) { should in
            if should {
                vm.shouldRescan = false
                showCamera = true  // 📸 avtomatik kamera ochiladi
            }
        }
    }
}

#Preview {
    HomeView()
}
