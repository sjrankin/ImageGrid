//
//  GridOverlay.swift
//  ImageGrid
//

import SwiftUI

/// Draws the grid over a displayed image, scaled to match the image's pixels.
struct GridOverlay: View
{
    let ImageSize: CGSize
    let GapSize: Double
    let GridColor: Color
    
    var body: some View
    {
        Canvas
        {
            context, size in
            guard ImageSize.width > 0 else
            {
                return
            }
            let Scale = size.width / ImageSize.width
            context.scaleBy(x: Scale, y: Scale)
            context.stroke(GridGeometry.Lines(in: ImageSize, Gap: GapSize),
                           with: .color(GridColor),
                           lineWidth: GridGeometry.LineWidth(for: ImageSize))
        }
        .allowsHitTesting(false)
    }
}
