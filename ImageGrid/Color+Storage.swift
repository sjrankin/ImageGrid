//
//  Color+Storage.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import SwiftUI
import UIKit

/// Converts colors to and from strings so they can be kept in user defaults.
extension Color
{
    /// Creates a color from a string made by `StoredString`.
    /// - Parameter StoredString: The stored string.
    /// - Returns: nil if the string is not a stored color.
    init?(StoredString: String)
    {
        let Parts = StoredString.split(separator: ",").compactMap { Double($0) }
        guard Parts.count == 4 else
        {
            return nil
        }
        self.init(UIColor(red: Parts[0],
                          green: Parts[1],
                          blue: Parts[2],
                          alpha: Parts[3]))
    }

    /// The color as "red,green,blue,alpha", for keeping in user defaults.
    var StoredString: String
    {
        var Red: CGFloat = 0
        var Green: CGFloat = 0
        var Blue: CGFloat = 0
        var Alpha: CGFloat = 0
        UIColor(self).getRed(&Red, green: &Green, blue: &Blue, alpha: &Alpha)
        return [Red, Green, Blue, Alpha]
            .map { String(Double($0)) }
            .joined(separator: ",")
    }
}
