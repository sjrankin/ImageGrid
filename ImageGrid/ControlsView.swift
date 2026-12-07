//
//  ControlsView.swift
//  ImageGrid
//
//  Created by Stuart Rankin on 12/5/26.
//

import SwiftUI
import PhotosUI
import UIKit

struct ControlsView: View
{
    @Binding var SelectedImage: UIImage?
    @Binding var GridColor: Color
    @Binding var GapSize: Double
    @Binding var ShowSavedBanner: Bool
    @Binding var Target: TargetSize?
    let SelectedCell: GridCell?
    @State private var ShowTargetSheet = false
    @State private var PickerItem: PhotosPickerItem?
    @State private var ShowError = false
    @State private var ErrorTitle = ""
    @State private var ErrorMessage = ""
    @State private var IsSaving = false

    var body: some View
    {
        HStack
        {
            PhotosPicker(selection: $PickerItem, matching: .images)
            {
                Label("Load Image", systemImage: "photo.on.rectangle")
            }
            .buttonStyle(.borderedProminent)
            .onChange(of: PickerItem)
            {
                newItem in
                guard let newItem else
                {
                    return
                }
                LoadImage(from: newItem)
            }
            Button
            {
                SaveImage()
            }
            label:
            {
                Label
                {
                    Text("Save Image")
                }
                icon:
                {
                    if IsSaving
                    {
                        ProgressView()
                    }
                    else
                    {
                        Image(systemName: "square.and.arrow.down")
                    }
                }
            }
            .disabled(SelectedImage == nil || IsTransparent(GridColor) || IsSaving)
            .buttonStyle(.borderedProminent)
            Divider()
            VStack
            {
                HStack
                {
                Text("\(Int(GapSize))")
                    .monospaced()
                    .padding(.trailing)
                Image(systemName: "photo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 10.0)
                Slider(value: $GapSize,
                       in: 64...1024,
                       step: 1)
                Image(systemName: "photo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24.0)
                }
                Text(CellDescription)
                    .font(.callout)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            Spacer()
            Button
            {
                ShowTargetSheet = true
            }
            label:
            {
                Label("Drawing Size", systemImage: Target == nil ? "doc" : "doc.fill")
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.bordered)
            ColorPicker("",
                        selection: $GridColor,
                        supportsOpacity: true)
                .labelsHidden()
        }
        .padding()
        .overlay(alignment: .top)
        {
            Color.primary
                .frame(height: 2)
                .ignoresSafeArea(edges: .horizontal)
        }
        .sheet(isPresented: $ShowTargetSheet)
        {
            TargetSizeSheet(Target: $Target)
        }
        .alert(ErrorTitle, isPresented: $ShowError)
        {
            Button("OK", role: .cancel) { }
        }
        message:
        {
            Text(ErrorMessage)
        }
    }
    
    /// The size of the tapped cell, or a hint to tap one.
    var CellDescription: String
    {
        guard let TheImage = SelectedImage else
        {
            return " "
        }
        let ImageSize = TheImage.PixelSize
        guard let SelectedCell,
              let Text = SelectedCell.Description(ImageSize: ImageSize,
                                                  Gap: GapSize,
                                                  Measure: Target?.Measure(ImageSize: ImageSize)) else
        {
            return "Tap a square to see its size."
        }
        return "Selected square: \(Text)"
    }
    
    /// Loads the photo chosen in the picker. The picker's selection is cleared afterward
    /// so it is ready for the next choice, and a failure is reported instead of ignored.
    /// - Parameter TheItem: The photo chosen in the picker.
    func LoadImage(from TheItem: PhotosPickerItem)
    {
        Task
        {
            defer
            {
                PickerItem = nil
            }
            do
            {
                guard let ImageData = try await TheItem.loadTransferable(type: Data.self),
                      let TheImage = UIImage(data: ImageData) else
                {
                    ErrorTitle = "Load Image"
                    ErrorMessage = "That photo could not be read."
                    ShowError = true
                    return
                }
                SelectedImage = TheImage
            }
            catch
            {
                ErrorTitle = "Load Image"
                ErrorMessage = error.localizedDescription
                ShowError = true
            }
        }
    }
    
    /// Saves the selected image, with its grid, to the photo library. Success is
    /// shown with a banner and failure with an alert.
    func SaveImage()
    {
        //Only one save at a time. Otherwise each extra tap saves another copy.
        guard let TheImage = SelectedImage, !IsSaving else
        {
            return
        }
        IsSaving = true
        ShowSavedBanner = false
        let Gap = GapSize
        let LineColor = GridColor
        Task
        {
            defer
            {
                IsSaving = false
            }
            do
            {
                let GridedImage = await GridRenderer.Render(TheImage,
                                                            GapSize: Gap,
                                                            GridColor: LineColor)
                try await PhotoSaver.Save(GridedImage)
                ShowSavedBanner = true
                UIAccessibility.post(notification: .announcement,
                                     argument: SavedBanner.Message)
            }
            catch
            {
                ErrorTitle = "Save Image"
                ErrorMessage = error.localizedDescription
                ShowError = true
            }
        }
    }
    
    func IsTransparent(_ TheColor: Color) -> Bool
    {
        UIColor(TheColor).cgColor.alpha == 0
    }
}
