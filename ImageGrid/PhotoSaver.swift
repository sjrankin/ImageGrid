//
//  PhotoSaver.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import Photos
import UIKit

/// Saves images to the user's photo library.
nonisolated enum PhotoSaver
{
    enum SaveError: LocalizedError
    {
        case NotAuthorized

        var errorDescription: String?
        {
            "Image Grid is not allowed to add photos. You can change this in Settings."
        }
    }

    /// Adds an image to the photo library, asking for add-only access if needed.
    /// - Parameter TheImage: The image to save.
    static func Save(_ TheImage: UIImage) async throws
    {
        let Status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard Status == .authorized || Status == .limited else
        {
            throw SaveError.NotAuthorized
        }
        try await PHPhotoLibrary.shared().performChanges
        {
            PHAssetChangeRequest.creationRequestForAsset(from: TheImage)
        }
    }
}
