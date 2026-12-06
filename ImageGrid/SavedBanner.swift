//
//  SavedBanner.swift
//  ImageGrid
//

import SwiftUI

/// A short confirmation that the image was saved. It needs no input and is
/// removed by its owner after a moment.
struct SavedBanner: View
{
    static let Message = "Saved to your photo library"

    var body: some View
    {
        Label(Self.Message, systemImage: "checkmark.circle.fill")
            .font(.headline)
            .padding()
            .background(.regularMaterial, in: Capsule())
    }
}

#Preview
{
    SavedBanner()
}
