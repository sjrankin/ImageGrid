//
//  CellMeasure+Ticks.swift
//  ImageGrid
//

import SwiftUI

extension CellMeasure
{
    /// Past this many tick marks none are drawn, so a very fine grid can't make the drawing slow.
    private static let MostTicks = 40000
    
    /// Tick marks across the whole image. Every grid square is divided evenly by them, so each
    /// square has the same marks and its size can be read off them. The marks run from the top
    /// and left edges, with the middle mark of each square longer than the rest.
    /// - Parameters:
    ///   - ImageSize: The size of the image in pixels.
    ///   - Gap: The distance between grid lines in image pixels.
    /// - Returns: The marks, in image pixels.
    func TickPath(in ImageSize: CGSize, Gap: CGFloat) -> Path
    {
        var Ticks = Path()
        let Divisions = Unit.TickDivisions
        guard Gap > 0, Divisions > 1 else
        {
            return Ticks
        }
        let Step = Gap / CGFloat(Divisions)
        let ShortHalf = Gap * 0.05
        let LongHalf = Gap * 0.1
        let AcrossCount = Int(ImageSize.width / Step) + 1
        let DownCount = Int(ImageSize.height / Step) + 1
        let Lines = Int(ImageSize.width / Gap) + Int(ImageSize.height / Gap) + 2
        guard (AcrossCount + DownCount) * Lines <= Self.MostTicks else
        {
            return Ticks
        }
        //The line at 0 is the image's edge, so its marks only point inward.
        let VerticalLines = [0.0] + Array(stride(from: Gap, to: ImageSize.width, by: Gap))
        let HorizontalLines = [0.0] + Array(stride(from: Gap, to: ImageSize.height, by: Gap))
        for X in VerticalLines
        {
            for Index in 1..<max(DownCount, 2)
            {
                //The marks that fall on a grid line are left out.
                guard !Index.isMultiple(of: Divisions) else
                {
                    continue
                }
                let Y = CGFloat(Index) * Step
                guard Y < ImageSize.height else
                {
                    break
                }
                let Half = Index % Divisions == Divisions / 2 ? LongHalf : ShortHalf
                Ticks.move(to: CGPoint(x: X == 0 ? 0 : X - Half, y: Y))
                Ticks.addLine(to: CGPoint(x: X + Half, y: Y))
            }
        }
        for Y in HorizontalLines
        {
            for Index in 1..<max(AcrossCount, 2)
            {
                guard !Index.isMultiple(of: Divisions) else
                {
                    continue
                }
                let X = CGFloat(Index) * Step
                guard X < ImageSize.width else
                {
                    break
                }
                let Half = Index % Divisions == Divisions / 2 ? LongHalf : ShortHalf
                Ticks.move(to: CGPoint(x: X, y: Y == 0 ? 0 : Y - Half))
                Ticks.addLine(to: CGPoint(x: X, y: Y + Half))
            }
        }
        return Ticks
    }
}
