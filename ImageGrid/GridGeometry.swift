//
//  GridGeometry.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import SwiftUI

/// Grid measurements, in image pixels, shared by the on-screen and saved grids.
nonisolated enum GridGeometry
{
    /// The width of a grid line. Larger images get thicker lines so they stay visible.
    /// - Parameter ImageSize: The size of the image in pixels.
    static func LineWidth(for ImageSize: CGSize) -> CGFloat
    {
        max(1.0, (max(ImageSize.width, ImageSize.height) / 1000.0).rounded())
    }
    
    /// All of the grid lines for an image. The first line in each direction is one gap
    /// from the upper left corner.
    /// - Parameters:
    ///   - ImageSize: The size of the image in pixels.
    ///   - Gap: The distance between lines in pixels.
    static func Lines(in ImageSize: CGSize, Gap: CGFloat) -> Path
    {
        var Grid = Path()
        guard Gap > 0 else
        {
            return Grid
        }
        for X in stride(from: Gap, to: ImageSize.width, by: Gap)
        {
            Grid.move(to: CGPoint(x: X, y: 0))
            Grid.addLine(to: CGPoint(x: X, y: ImageSize.height))
        }
        for Y in stride(from: Gap, to: ImageSize.height, by: Gap)
        {
            Grid.move(to: CGPoint(x: 0, y: Y))
            Grid.addLine(to: CGPoint(x: ImageSize.width, y: Y))
        }
        return Grid
    }
}
