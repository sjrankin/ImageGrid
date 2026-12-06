//
//  ZoomableImageView.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import SwiftUI
import UIKit

/// An image with a grid that can be zoomed by pinching and reset by double tapping.
struct ZoomableImageView: UIViewRepresentable
{
    let TheImage: UIImage
    let GapSize: Double
    let GridColor: Color

    func makeUIView(context: Context) -> ZoomingImageScrollView
    {
        ZoomingImageScrollView()
    }

    func updateUIView(_ TheView: ZoomingImageScrollView, context: Context)
    {
        TheView.Show(TheImage, GapSize: GapSize, GridColor: GridColor)
    }
}
