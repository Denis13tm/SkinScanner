//
//  HistoryView.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/25/25.
//

import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var vm: ScanViewModel
    
    var body: some View {
        List {
            if vm.scans.isEmpty {
                Text("No scans yet. Tap 'Scan new spot' to start.")
                    .foregroundColor(.secondary)
            } else {
                ForEach(vm.scans) { scan in
                    NavigationLink {
                        ResultView(result: scan)
                            .environmentObject(vm)
                    } label: {
                        HStack {
                            if let img = vm.image(for: scan.imageFilename) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipped()
                                    .cornerRadius(8)
                            } else {
                                Rectangle()
                                    .fill(.gray.opacity(0.2))
                                    .frame(width: 60, height: 60)
                                    .cornerRadius(8)
                            }
                            VStack(alignment: .leading) {
                                Text(scan.risk.rawValue.capitalized)
                                    .font(.headline)
                                Text(scan.date, style: .date)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Text(String(format: "%.0f%%", scan.confidence * 100))
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 6)
                    }
                }
                .onDelete(perform: delete)
            }
        }
        .navigationTitle("My Scans")
        .toolbar {
            EditButton()
        }
    }
    
    func delete(at offsets: IndexSet) {
        for idx in offsets {
            let scan = vm.scans[idx]
            vm.delete(scan: scan)
        }
    }
}

#Preview {
    HistoryView()
}
