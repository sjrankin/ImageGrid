//
//  ZoomingImageScrollView.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import SwiftUI
import UIKit

/// A scroll view showing an image and its grid. Pinching zooms both together, and
/// double tapping returns them to the size that fits the view.
/// UIKit is used because SwiftUI's pinch gesture on iPadOS 16 (required version) does not report where
/// the fingers are, so it can't zoom about that point.
final class ZoomingImageScrollView: UIScrollView, UIScrollViewDelegate
{
    /// The smallest zoom, relative to the size that fits the view.
    private static let SmallestZoom: CGFloat = 0.25
    /// The largest zoom always allows at least this many points per image pixel.
    private static let LargestPointsPerPixel: CGFloat = 4.0
    /// The largest zoom is never less than this, relative to the fitted size.
    private static let LeastLargestZoom: CGFloat = 4.0

    /// Holds the image and grid, and is the view that is zoomed.
    private let ContentView = UIView()
    private let ImageView = UIImageView()
    private let GridLayer = CAShapeLayer()

    private var GapSize: Double = 0.0
    private var GridColor: UIColor = .clear
    /// The view size the current layout was made for.
    private var LaidOutSize: CGSize = .zero

    override init(frame: CGRect)
    {
        super.init(frame: frame)
        delegate = self
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never
        GridLayer.fillColor = nil
        ContentView.addSubview(ImageView)
        ContentView.layer.addSublayer(GridLayer)
        addSubview(ContentView)
        let DoubleTap = UITapGestureRecognizer(target: self, action: #selector(ResetZoom))
        DoubleTap.numberOfTapsRequired = 2
        addGestureRecognizer(DoubleTap)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder)
    {
        fatalError("init(coder:) is not supported")
    }

    /// Shows an image and grid. The zoom is kept unless the image is a different one.
    /// - Parameters:
    ///   - TheImage: The image to show.
    ///   - GapSize: The distance between grid lines in image pixels.
    ///   - GridColor: The color of the grid lines.
    func Show(_ TheImage: UIImage, GapSize: Double, GridColor: Color)
    {
        self.GapSize = GapSize
        self.GridColor = UIColor(GridColor)
        if ImageView.image !== TheImage
        {
            ImageView.image = TheImage
            //Forces a new layout, which also removes the previous image's zoom.
            LaidOutSize = .zero
            setNeedsLayout()
        }
        else
        {
            DrawGrid()
        }
    }

    override func layoutSubviews()
    {
        super.layoutSubviews()
        //This is also called while scrolling and zooming, so only a new size matters.
        if bounds.size != LaidOutSize
        {
            FitImage()
        }
    }

    /// Sizes the image to fit the view, with no zoom.
    private func FitImage()
    {
        guard let TheImage = ImageView.image, bounds.width > 0, bounds.height > 0 else
        {
            return
        }
        let PixelSize = TheImage.PixelSize
        guard PixelSize.width > 0, PixelSize.height > 0 else
        {
            return
        }
        LaidOutSize = bounds.size
        //The content must be resized while it is not zoomed.
        minimumZoomScale = 1.0
        maximumZoomScale = 1.0
        zoomScale = 1.0
        let PointsPerPixel = min(bounds.width / PixelSize.width, bounds.height / PixelSize.height)
        let FittedSize = CGSize(width: PixelSize.width * PointsPerPixel,
                                height: PixelSize.height * PointsPerPixel)
        ContentView.frame = CGRect(origin: .zero, size: FittedSize)
        ImageView.frame = ContentView.bounds
        contentSize = FittedSize
        minimumZoomScale = Self.SmallestZoom
        maximumZoomScale = max(Self.LeastLargestZoom, Self.LargestPointsPerPixel / PointsPerPixel)
        contentOffset = .zero
        CenterContent()
        DrawGrid()
    }

    /// Draws the grid over the fitted image. Zooming then scales it with the image.
    private func DrawGrid()
    {
        guard let TheImage = ImageView.image, TheImage.PixelSize.width > 0 else
        {
            return
        }
        let PixelSize = TheImage.PixelSize
        let PointsPerPixel = ContentView.bounds.width / PixelSize.width
        let Scaling = CGAffineTransform(scaleX: PointsPerPixel, y: PointsPerPixel)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        GridLayer.frame = ContentView.bounds
        GridLayer.path = GridGeometry.Lines(in: PixelSize, Gap: GapSize).applying(Scaling).cgPath
        GridLayer.strokeColor = GridColor.cgColor
        GridLayer.lineWidth = GridGeometry.LineWidth(for: PixelSize) * PointsPerPixel
        CATransaction.commit()
    }

    /// Keeps the content in the middle of the view when it is smaller than the view.
    private func CenterContent()
    {
        ContentView.center = CGPoint(x: max(contentSize.width, bounds.width) / 2.0,
                                     y: max(contentSize.height, bounds.height) / 2.0)
    }

    /// Revert zoom level to original state.
    @objc private func ResetZoom()
    {
        setZoomScale(1.0, animated: true)
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView?
    {
        ContentView
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView)
    {
        CenterContent()
    }
}
