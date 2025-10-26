//
//  CameraView.swift
//  SkinVision
//
//  Created by Otabek Tuychiev on 10/25/25.
//

import SwiftUI
import UIKit

struct CameraCaptureView: UIViewControllerRepresentable {
    typealias Completion = (UIImage?) -> Void
    var completion: Completion
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self, completion: completion)
    }
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.cameraDevice = .rear
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraCaptureView
        let completion: Completion
        init(_ parent: CameraCaptureView, completion: @escaping Completion) {
            self.parent = parent
            self.completion = completion
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            completion(nil)
            picker.dismiss(animated: true)
        }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            var selected: UIImage?
            if let edited = info[.editedImage] as? UIImage {
                selected = edited
            } else if let original = info[.originalImage] as? UIImage {
                selected = original
            }
            completion(selected)
            picker.dismiss(animated: true)
        }
    }
}

//#Preview {
//    CameraCaptureView()
//}
