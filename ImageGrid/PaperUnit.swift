//
//  PaperUnit.swift
//  ImageGrid
//

import Foundation

/// A unit that a paper size can be measured in.
enum PaperUnit: String, CaseIterable, Identifiable
{
    case Inches
    case Millimeters
    case Centimeters
    
    var id: String
    {
        rawValue
    }
    
    /// The unit's full name.
    var Name: String
    {
        rawValue
    }
    
    /// How many millimeters one of this unit is.
    var MillimetersPerUnit: Double
    {
        switch self
        {
            case .Inches:
                return 25.4
            case .Millimeters:
                return 1.0
            case .Centimeters:
                return 10.0
        }
    }
    
    /// The short form shown beside a measurement.
    var Abbreviation: String
    {
        switch self
        {
            case .Inches:
                return "in"
            case .Millimeters:
                return "mm"
            case .Centimeters:
                return "cm"
        }
    }
}
