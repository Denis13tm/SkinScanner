//
//  ImagePickerView.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/26/25.
//

import SwiftUI
import PhotosUI

struct ImagePickerView: View {
    @Binding var selectedImage: UIImage?
    @State private var showPicker = false
    
    var body: some View {
        VStack {
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 300)
                    .cornerRadius(12)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.gray, lineWidth: 2)
                    .frame(height: 300)
                    .overlay(Text("Tap to select image"))
                    .onTapGesture { showPicker.toggle() }
            }
        }
        .photosPicker(isPresented: $showPicker, selection: .constant(nil))
        .onChange(of: showPicker) { _ in
            // Open image picker manually if needed
        }
    }
}
