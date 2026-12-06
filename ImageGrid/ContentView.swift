//
//  ContentView.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import SwiftUI
import PhotosUI

struct ContentView: View
{
    @State private var SourceImage: UIImage?
    @State private var GridColor: Color = .white.opacity(0)
    @AppStorage("GapSize") private var GapSize: Double = 32.0
    //Color can't be used with AppStorage directly, so it is kept as a string.
    @AppStorage("GridColor") private var StoredGridColor = ""
    @State private var ShowSavedBanner = false
    
    var body: some View
    {
        VStack(spacing: 0)
        {
            GridedImageView(LoadedImage: SourceImage,
                            GapSize: GapSize,
                            GridColor: GridColor)
                .overlay(alignment: .bottom)
                {
                    ZStack
                    {
                        if ShowSavedBanner
                        {
                            SavedBanner()
                                .padding()
                                .transition(.opacity)
                        }
                    }
                    .animation(.default, value: ShowSavedBanner)
                    .allowsHitTesting(false)
                }
            ControlsView(SelectedImage: $SourceImage,
                         GridColor: $GridColor,
                         GapSize: $GapSize,
                         ShowSavedBanner: $ShowSavedBanner)
                .frame(height: 80)
        }
        .padding(.bottom)
        .onAppear
        {
            if let SavedColor = ColorStorage.Decode(StoredGridColor)
            {
                GridColor = SavedColor
            }
        }
        .onChange(of: GridColor)
        {
            newColor in
            StoredGridColor = ColorStorage.Encode(newColor)
        }
        //Removes the banner after a moment. A new save cancels the earlier wait.
        .task(id: ShowSavedBanner)
        {
            guard ShowSavedBanner else
            {
                return
            }
            do
            {
                try await Task.sleep(for: .seconds(2))
                ShowSavedBanner = false
            }
            catch
            {
                //Cancelled, so leave the banner to whatever cancelled the wait.
            }
        }
    }
}

#Preview
{
    ContentView()
}
