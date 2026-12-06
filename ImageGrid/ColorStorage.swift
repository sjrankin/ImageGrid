//
//  ColorStorage.swift
//  ImageGrid
//

import SwiftUI
import UIKit

/// Converts colors to and from strings so they can be kept in user defaults.
enum ColorStorage
{
    /// Encodes a color as "red,green,blue,alpha".
    /// - Parameter TheColor: The color to encode.
    static func Encode(_ TheColor: Color) -> String
    {
        var Red: CGFloat = 0
        var Green: CGFloat = 0
        var Blue: CGFloat = 0
        var Alpha: CGFloat = 0
        UIColor(TheColor).getRed(&Red, green: &Green, blue: &Blue, alpha: &Alpha)
        return [Red, Green, Blue, Alpha]
            .map { String(Double($0)) }
            .joined(separator: ",")
    }

    /// Decodes a string made by `Encode`.
    /// - Parameter Stored: The stored string.
    /// - Returns: The color, or nil if the string is not a stored color.
    static func Decode(_ Stored: String) -> Color?
    {
        let Parts = Stored.split(separator: ",").compactMap { Double($0) }
        guard Parts.count == 4 else
        {
            return nil
        }
        return Color(UIColor(red: Parts[0],
                             green: Parts[1],
                             blue: Parts[2],
                             alpha: Parts[3]))
    }
}
