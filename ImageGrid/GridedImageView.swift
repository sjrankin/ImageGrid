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
    
    var body: some View
    {
        VStack
        {
            if let TheImage = LoadedImage
            {
                Image(uiImage: TheImage)
                    .resizable()
                    .scaledToFit()
                    .overlay
                    {
                        GridOverlay(ImageSize: TheImage.PixelSize,
                                    GapSize: GapSize,
                                    GridColor: GridColor)
                    }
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
            //Dark gray. Using a view here keeps it out from under the status bar.
            Color(white: 0.25)
        }
    }
}

