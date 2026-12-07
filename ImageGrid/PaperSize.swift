//
//  PaperSize.swift
//  ImageGrid
//

import Foundation

/// A standard paper size. Sizes are given in portrait, so the width is the shorter side.
struct PaperSize: Identifiable, Hashable
{
    let Name: String
    let Width: Double
    let Height: Double
    let Unit: PaperUnit
    
    var id: String
    {
        Name
    }
    
    /// The name used when the user enters their own size.
    static let CustomName = "Custom"
    
    /// The sizes used in the United States, measured in inches.
    static let US: [PaperSize] =
    [
        PaperSize(Name: "Letter", Width: 8.5, Height: 11.0, Unit: .Inches),
        PaperSize(Name: "Legal", Width: 8.5, Height: 14.0, Unit: .Inches),
        PaperSize(Name: "Tabloid", Width: 11.0, Height: 17.0, Unit: .Inches),
        PaperSize(Name: "Executive", Width: 7.25, Height: 10.5, Unit: .Inches),
        PaperSize(Name: "Statement", Width: 5.5, Height: 8.5, Unit: .Inches),
        PaperSize(Name: "ANSI C", Width: 17.0, Height: 22.0, Unit: .Inches),
        PaperSize(Name: "ANSI D", Width: 22.0, Height: 34.0, Unit: .Inches)
    ]
    
    /// The ISO sizes used almost everywhere else, measured in millimeters.
    static let Metric: [PaperSize] =
    [
        PaperSize(Name: "A3", Width: 297.0, Height: 420.0, Unit: .Millimeters),
        PaperSize(Name: "A4", Width: 210.0, Height: 297.0, Unit: .Millimeters),
        PaperSize(Name: "A5", Width: 148.0, Height: 210.0, Unit: .Millimeters),
        PaperSize(Name: "A6", Width: 105.0, Height: 148.0, Unit: .Millimeters),
        PaperSize(Name: "B4", Width: 250.0, Height: 353.0, Unit: .Millimeters),
        PaperSize(Name: "B5", Width: 176.0, Height: 250.0, Unit: .Millimeters)
    ]
    
    /// Looks up a standard size by name.
    /// - Parameter Name: The name of the size, such as "A4".
    /// - Returns: The size, or nil if there is no standard size with that name.
    static func Named(_ Name: String) -> PaperSize?
    {
        (US + Metric).first { $0.Name == Name }
    }
    
    /// The size as text, such as "8.5 × 11 in".
    var Summary: String
    {
        let Style = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0...2))
        return "\(Width.formatted(Style)) × \(Height.formatted(Style)) \(Unit.Abbreviation)"
    }
}
