//
//  CellLabelsView.swift
//  ImageGrid
//

import UIKit

/// Draws the length of every grid box that can be seen. It is drawn on the screen rather than
/// in the zoomed image, so the text stays sharp at any zoom and only the boxes in view cost
/// anything.
///
/// A whole box has its width near its bottom. A box cut off by the right edge shows its shorter
/// width there, centered in what is left. A box cut off by the bottom edge shows its shorter
/// height, turned to read upward along the left side.
final class CellLabelsView: UIView
{
    private var Measure: CellMeasure?
    private var LabelColor: UIColor = .clear
    /// Where the whole image is, in this view's coordinates.
    private var ImageRect: CGRect = .zero
    private var ImagePixelSize: CGSize = .zero
    private var GapSize: Double = 0.0
    
    /// Labels are not drawn when they would be smaller than this.
    private static let SmallestFontSize: CGFloat = 6.0
    private static let LargestFontSize: CGFloat = 28.0
    /// The text in a whole box takes up at most this much of the box's width.
    private static let WholeBoxTextShare: CGFloat = 0.4
    /// The text is made this much of the size that would fill WholeBoxTextShare.
    private static let TextScale: CGFloat = 0.8
    /// Text in a cut-off box is made smaller if needed so it takes up no more than this much of
    /// the length it describes.
    private static let CutOffTextShare: CGFloat = 0.8
    /// A cut-off box with less than this left, in image pixels, is not counted.
    private static let SmallestRemainder = 0.5
    
    /// The cell the user tapped, which is tinted.
    private var SelectedCell: GridCell?
    
    override init(frame: CGRect)
    {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        isUserInteractionEnabled = false
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder)
    {
        fatalError("init(coder:) is not supported")
    }
    
    /// Sets what to draw and where, and redraws.
    /// - Parameters:
    ///   - Measure: Gives the length shown in each box, or nil to show none.
    ///   - Color: The color of the text.
    ///   - ImageRect: The area the image takes up in this view.
    ///   - PixelSize: The size of the image in pixels.
    ///   - GapSize: The distance between grid lines in image pixels.
    func Configure(Measure: CellMeasure?, Color: UIColor, ImageRect: CGRect, PixelSize: CGSize, GapSize: Double,
                   SelectedCell: GridCell?)
    {
        self.SelectedCell = SelectedCell
        self.Measure = Measure
        LabelColor = Color
        self.ImageRect = ImageRect
        ImagePixelSize = PixelSize
        self.GapSize = GapSize
        setNeedsDisplay()
    }
    
    /// Tints the selected cell, which lies under the labels.
    private func DrawSelection()
    {
        guard let SelectedCell, ImagePixelSize.width > 0, ImageRect.width > 0,
              let Area = SelectedCell.PixelRect(ImageSize: ImagePixelSize, Gap: GapSize) else
        {
            return
        }
        let PointsPerPixel = ImageRect.width / ImagePixelSize.width
        let Box = CGRect(x: ImageRect.minX + Area.minX * PointsPerPixel,
                         y: ImageRect.minY + Area.minY * PointsPerPixel,
                         width: Area.width * PointsPerPixel,
                         height: Area.height * PointsPerPixel)
        LabelColor.withAlphaComponent(0.3).setFill()
        UIRectFillUsingBlendMode(Box, .normal)
    }
    
    override func draw(_ rect: CGRect)
    {
        DrawSelection()
        guard let Measure, GapSize > 0, ImagePixelSize.width > 0, ImagePixelSize.height > 0,
              ImageRect.width > 0 else
        {
            return
        }
        let PointsPerPixel = ImageRect.width / ImagePixelSize.width
        let BoxSize = CGFloat(GapSize) * PointsPerPixel
        //The size of the text in a whole box. Every label uses it, or less if it must.
        let WholeText = Measure.Text(for: GapSize)
        let ReferenceWidth = TextSize(WholeText, FontSize: 100.0).width
        //Letter spacing changes with the font size, so the estimate is corrected at the real size.
        let Estimate = Self.WholeBoxTextShare * BoxSize / ReferenceWidth * 100.0
        let EstimateWidth = TextSize(WholeText, FontSize: Estimate).width
        let FontSize = min(Estimate * Self.WholeBoxTextShare * BoxSize / max(EstimateWidth, 1.0) * Self.TextScale,
                           Self.LargestFontSize)
        guard FontSize >= Self.SmallestFontSize else
        {
            return
        }
        let WholeColumns = Int((ImagePixelSize.width / CGFloat(GapSize)).rounded(.down))
        let WholeRows = Int((ImagePixelSize.height / CGFloat(GapSize)).rounded(.down))
        let ColumnRemainder = Double(ImagePixelSize.width) - Double(WholeColumns) * GapSize
        let RowRemainder = Double(ImagePixelSize.height) - Double(WholeRows) * GapSize
        let Columns = WholeColumns + (ColumnRemainder >= Self.SmallestRemainder ? 1 : 0)
        let Rows = WholeRows + (RowRemainder >= Self.SmallestRemainder ? 1 : 0)
        let FirstColumn = max(0, Int(((rect.minX - ImageRect.minX) / BoxSize).rounded(.down)))
        let LastColumn = min(Columns - 1, Int(((rect.maxX - ImageRect.minX) / BoxSize).rounded(.down)))
        let FirstRow = max(0, Int(((rect.minY - ImageRect.minY) / BoxSize).rounded(.down)))
        let LastRow = min(Rows - 1, Int(((rect.maxY - ImageRect.minY) / BoxSize).rounded(.down)))
        guard FirstColumn <= LastColumn, FirstRow <= LastRow else
        {
            return
        }
        for Row in FirstRow...LastRow
        {
            let IsRowCutOff = Row >= WholeRows
            let HeightPixels = IsRowCutOff ? RowRemainder : GapSize
            let Top = ImageRect.minY + CGFloat(Row) * BoxSize
            let Height = CGFloat(HeightPixels) * PointsPerPixel
            for Column in FirstColumn...LastColumn
            {
                let IsColumnCutOff = Column >= WholeColumns
                let WidthPixels = IsColumnCutOff ? ColumnRemainder : GapSize
                let Left = ImageRect.minX + CGFloat(Column) * BoxSize
                let Width = CGFloat(WidthPixels) * PointsPerPixel
                //The width is shown unless the box is a short one whose width is a whole box's.
                if !IsRowCutOff || IsColumnCutOff
                {
                    DrawWidth(Measure.Text(for: WidthPixels), FontSize: FontSize,
                              Left: Left, Bottom: Top + Height, Width: Width, BoxSize: BoxSize)
                }
                if IsRowCutOff
                {
                    DrawHeight(Measure.Text(for: HeightPixels), FontSize: FontSize,
                               Left: Left, Top: Top, Height: Height, BoxSize: BoxSize)
                }
            }
        }
    }
    
    /// Draws a width centered across the bottom of a box.
    private func DrawWidth(_ Text: String, FontSize: CGFloat, Left: CGFloat, Bottom: CGFloat,
                           Width: CGFloat, BoxSize: CGFloat)
    {
        guard let Fitted = FittedFontSize(Text, FontSize: FontSize, Length: Width) else
        {
            return
        }
        let Size = TextSize(Text, FontSize: Fitted)
        let Origin = CGPoint(x: Left + (Width - Size.width) / 2.0,
                             y: Bottom - Size.height - BoxSize * 0.03)
        (Text as NSString).draw(at: Origin, withAttributes: Attributes(FontSize: Fitted))
    }
    
    /// Draws a height turned to read upward, centered along the left side of a box.
    private func DrawHeight(_ Text: String, FontSize: CGFloat, Left: CGFloat, Top: CGFloat,
                            Height: CGFloat, BoxSize: CGFloat)
    {
        guard let Fitted = FittedFontSize(Text, FontSize: FontSize, Length: Height),
              let Context = UIGraphicsGetCurrentContext() else
        {
            return
        }
        let Size = TextSize(Text, FontSize: Fitted)
        Context.saveGState()
        Context.translateBy(x: Left + BoxSize * 0.03 + Size.height / 2.0, y: Top + Height / 2.0)
        Context.rotate(by: -.pi / 2.0)
        (Text as NSString).draw(at: CGPoint(x: -Size.width / 2.0, y: -Size.height / 2.0),
                                withAttributes: Attributes(FontSize: Fitted))
        Context.restoreGState()
    }
    
    /// The text size to use so the text is no more than part of a length, or the size given if
    /// it already fits. Whole boxes already fit, since their size was chosen to.
    /// - Returns: The size, or nil if it would be too small to read.
    private func FittedFontSize(_ Text: String, FontSize: CGFloat, Length: CGFloat) -> CGFloat?
    {
        let Width = TextSize(Text, FontSize: FontSize).width
        let Fitted = Width > Self.CutOffTextShare * Length
            ? FontSize * Self.CutOffTextShare * Length / Width
            : FontSize
        return Fitted >= Self.SmallestFontSize ? Fitted : nil
    }
    
    private func Attributes(FontSize: CGFloat) -> [NSAttributedString.Key: Any]
    {
        [.font: UIFont.monospacedDigitSystemFont(ofSize: FontSize, weight: .semibold),
         .foregroundColor: LabelColor]
    }
    
    private func TextSize(_ Text: String, FontSize: CGFloat) -> CGSize
    {
        (Text as NSString).size(withAttributes: Attributes(FontSize: FontSize))
    }
}
