//
//  GridCell.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/7/26.
//

import CoreGraphics
import Foundation

/// One square, or cut-off square at the right or bottom edge, of the grid.
struct GridCell: Equatable
{
    let Column: Int
    let Row: Int

    /// Finds the cell holding a point in the image.
    /// - Parameters:
    ///   - Point: A point in image pixels.
    ///   - ImageSize: The size of the image in pixels.
    ///   - Gap: The distance between grid lines in image pixels.
    /// - Returns: The cell, or nil if the point is outside the image.
    init?(Point: CGPoint, ImageSize: CGSize, Gap: Double)
    {
        guard Gap > 0, Point.x >= 0, Point.y >= 0, Point.x < ImageSize.width, Point.y < ImageSize.height else
        {
            return nil
        }
        Column = Int(Double(Point.x) / Gap)
        Row = Int(Double(Point.y) / Gap)
    }

    /// The area of this cell in image pixels, which is smaller than a whole square at the edges.
    /// - Parameters:
    ///   - ImageSize: The size of the image in pixels.
    ///   - Gap: The distance between grid lines in image pixels.
    /// - Returns: The area, or nil if the cell is no longer inside the image, such as after
    ///   the grid became larger.
    func PixelRect(ImageSize: CGSize, Gap: Double) -> CGRect?
    {
        let Left = Double(Column) * Gap
        let Top = Double(Row) * Gap
        guard Gap > 0, Left < Double(ImageSize.width), Top < Double(ImageSize.height) else
        {
            return nil
        }
        return CGRect(x: Left,
                      y: Top,
                      width: min(Gap, Double(ImageSize.width) - Left),
                      height: min(Gap, Double(ImageSize.height) - Top))
    }

    /// Describes the size of this cell for display, such as "1.73 × 0.65 in".
    /// - Parameters:
    ///   - ImageSize: The size of the image in pixels.
    ///   - Gap: The distance between grid lines in image pixels.
    ///   - Measure: Converts pixels to the drawing's units. Pixels are used if nil.
    /// - Returns: The description, or nil if the cell is outside the image.
    func Description(ImageSize: CGSize, Gap: Double, Measure: CellMeasure?) -> String?
    {
        guard let Area = PixelRect(ImageSize: ImageSize, Gap: Gap) else
        {
            return nil
        }
        if let Measure
        {
            return "\(Measure.Number(for: Double(Area.width))) × \(Measure.Text(for: Double(Area.height)))"
        }
        let Format = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0...2))
        return "\(Double(Area.width).formatted(Format)) × \(Double(Area.height).formatted(Format)) px"
    }
}
