//
//  TargetSize.swift
//  ImageGrid
//

import Foundation

/// The paper a drawing is meant for. It is used to say how big each grid square is on the
/// paper.
struct TargetSize: Equatable
{
    /// The name of the standard size, or `PaperSize.CustomName`.
    var PaperName = "Letter"
    var Width = 8.5
    var Height = 11.0
    var Unit = PaperUnit.Inches
    var IsLandscape = false
    /// The border left on each side of the paper, as a percentage of the paper's size.
    var BorderPercent = 10.0
    /// Whether each grid square shows its length.
    var ShowDimensions = true
    /// Whether tick marks, one for each unit or part of one, are drawn along the grid lines.
    var ShowTicks = false
    
    /// The largest border allowed. Two borders must always leave room for the drawing.
    static let LargestBorderPercent = 45.0
    
    var IsCustom: Bool
    {
        PaperName == PaperSize.CustomName
    }
    
    /// The paper's width, once its orientation is taken into account.
    var PaperWidth: Double
    {
        IsLandscape ? max(Width, Height) : min(Width, Height)
    }
    
    /// The paper's height, once its orientation is taken into account.
    var PaperHeight: Double
    {
        IsLandscape ? min(Width, Height) : max(Width, Height)
    }
    
    /// The width left for the drawing inside the borders.
    var DrawingWidth: Double
    {
        PaperWidth * (1.0 - 2.0 * BorderPercent / 100.0)
    }
    
    /// The height left for the drawing inside the borders.
    var DrawingHeight: Double
    {
        PaperHeight * (1.0 - 2.0 * BorderPercent / 100.0)
    }
    
    /// True if the sizes and border can be used.
    var IsValid: Bool
    {
        Width > 0.0 && Height > 0.0
            && BorderPercent >= 0.0 && BorderPercent <= Self.LargestBorderPercent
    }
    
    /// Chooses a size by name. A standard size replaces the measurements. Choosing the custom
    /// size keeps the current ones so they can be edited.
    /// - Parameter Name: The name of a standard size, or `PaperSize.CustomName`.
    mutating func Select(_ Name: String)
    {
        PaperName = Name
        if let Standard = PaperSize.Named(Name)
        {
            Width = Standard.Width
            Height = Standard.Height
            Unit = Standard.Unit
        }
    }
    
    /// Changes the unit and converts the measurements, so the paper stays the same size. The
    /// size then counts as a custom one, since it may no longer match a standard size.
    /// - Parameter NewUnit: The unit to measure in.
    mutating func ChangeUnit(to NewUnit: PaperUnit)
    {
        let Factor = Unit.MillimetersPerUnit / NewUnit.MillimetersPerUnit
        Width *= Factor
        Height *= Factor
        Unit = NewUnit
        PaperName = PaperSize.CustomName
    }
    
    /// How the image's pixels map to the paper.
    ///
    /// Most images are not the same shape as the paper, so the border can only apply along one
    /// side. It applies to the image's longest side, which is scaled to fill the paper's matching
    /// side inside the border. The other side follows from the image's shape, and may leave more
    /// room than the border, or less, but it is never allowed to run off the paper. A square image
    /// has no longest side, so it is made to fit inside the border on both.
    /// - Parameter ImageSize: The size of the image in pixels.
    /// - Returns: The measure, or nil if the size or image can't be used.
    func Measure(ImageSize: CGSize) -> CellMeasure?
    {
        guard IsValid, ImageSize.width > 0, ImageSize.height > 0 else
        {
            return nil
        }
        let WidthScale = DrawingWidth / ImageSize.width
        let HeightScale = DrawingHeight / ImageSize.height
        let LongestSideScale: Double
        if ImageSize.width > ImageSize.height
        {
            LongestSideScale = WidthScale
        }
        else if ImageSize.height > ImageSize.width
        {
            LongestSideScale = HeightScale
        }
        else
        {
            LongestSideScale = min(WidthScale, HeightScale)
        }
        let PaperScale = min(PaperWidth / ImageSize.width, PaperHeight / ImageSize.height)
        return CellMeasure(UnitsPerPixel: min(LongestSideScale, PaperScale), Unit: Unit)
    }
}
