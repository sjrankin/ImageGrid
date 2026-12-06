//
//  GridRenderer.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import SwiftUI
import UIKit

/// Creates a full resolution copy of an image with the grid drawn on it.
nonisolated enum GridRenderer
{
    /// Draws the grid onto a copy of the image. Runs off the main actor so the
    /// user interface stays responsive with large images.
    /// - Parameters:
    ///   - TheImage: The original image.
    ///   - GapSize: The distance between lines in pixels.
    ///   - GridColor: The color of the lines.
    @concurrent
    static func Render(_ TheImage: UIImage, GapSize: Double, GridColor: Color) async -> UIImage
    {
        let PixelSize = TheImage.PixelSize
        let Format = UIGraphicsImageRendererFormat()
        Format.scale = 1.0
        return UIGraphicsImageRenderer(size: PixelSize, format: Format).image
        {
            Renderer in
            TheImage.draw(in: CGRect(origin: .zero, size: PixelSize))
            let Context = Renderer.cgContext
            Context.addPath(GridGeometry.Lines(in: PixelSize, Gap: GapSize).cgPath)
            Context.setStrokeColor(UIColor(GridColor).cgColor)
            Context.setLineWidth(GridGeometry.LineWidth(for: PixelSize))
            Context.strokePath()
        }
    }
}
