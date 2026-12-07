//
//  CellMeasure.swift
//  ImageGrid
//

import Foundation

/// Turns lengths in image pixels into lengths on the paper.
struct CellMeasure
{
    /// How many paper units one image pixel covers.
    let UnitsPerPixel: Double
    let Unit: PaperUnit
    
    /// A length on the paper as text, such as "30.86 mm".
    /// - Parameter Pixels: The length in image pixels.
    func Text(for Pixels: Double) -> String
    {
        "\(Number(for: Pixels)) \(Unit.Abbreviation)"
    }

    /// A length on the paper as a number without its unit, such as "30.86".
    /// - Parameter Pixels: The length in image pixels.
    func Number(for Pixels: Double) -> String
    {
        (Pixels * UnitsPerPixel).formatted(.number.precision(.fractionLength(0...2)))
    }
}
