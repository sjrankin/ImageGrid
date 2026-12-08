//
//  GridedImageView.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import SwiftUI
import PhotosUI

struct GridedImageView: View
{
    let LoadedImage: UIImage?
    let GapSize: Double
    let GridColor: Color
    let Target: TargetSize?
    @Binding var SelectedCell: GridCell?
    
    var body: some View
    {
        VStack
        {
            if let TheImage = LoadedImage
            {
                ZoomableImageView(TheImage: TheImage,
                                  GapSize: GapSize,
                                  GridColor: GridColor,
                                  Measure: Target?.Measure(ImageSize: TheImage.PixelSize),
                                  ShowDimensions: Target?.ShowDimensions ?? true,
                                  ShowTicks: Target?.ShowTicks ?? false,
                                  SelectedCell: $SelectedCell)
            }
            else
            {
                Spacer()
                VStack(alignment: .center)
                {
                    Image(systemName: "photo.artframe")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 200)
                        .foregroundStyle(.red)
                    Text("Please load an image.")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.top)
                        .foregroundStyle(.primary)
                }
                Spacer()
                
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background
        {
            Color(white: 0.25)
        }
    }
}

