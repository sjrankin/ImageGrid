//
//  UIImage+PixelSize.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import UIKit

nonisolated extension UIImage
{
    /// The size of the image in pixels, taking its orientation into account.
    var PixelSize: CGSize
    {
        CGSize(width: size.width * scale, height: size.height * scale)
    }
}
