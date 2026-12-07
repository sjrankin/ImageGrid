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
    @AppStorage("GridColor") private var StoredGridColor = ""
    @State private var ShowSavedBanner = false
    @State private var PaperTarget: TargetSize?
    @State private var SelectedCell: GridCell?
    
    var body: some View
    {
        VStack(spacing: 0)
        {
            GridedImageView(LoadedImage: SourceImage,
                            GapSize: GapSize,
                            GridColor: GridColor,
                            Target: PaperTarget,
                            SelectedCell: $SelectedCell)
                .overlay(alignment: .top)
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
                         ShowSavedBanner: $ShowSavedBanner,
                         Target: $PaperTarget,
                         SelectedCell: SelectedCell)
                .frame(height: 100)
        }
        .padding(.bottom)
        .onAppear
        {
            if let SavedColor = Color(StoredString: StoredGridColor)
            {
                GridColor = SavedColor
            }
        }
        .onChange(of: SourceImage)
        {
            _ in
            SelectedCell = nil
        }
        .onChange(of: GridColor)
        {
            newColor in
            StoredGridColor = newColor.StoredString
        }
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
