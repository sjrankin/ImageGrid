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
    @State private var PickerItem: PhotosPickerItem?
    @State private var ShowSaveError = false
    @State private var SaveErrorMessage = ""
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
                Task
                {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data)
                    {
                        SelectedImage = uiImage
                    }
                }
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
            .padding(.horizontal)
            Spacer()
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
        .alert("Save Image", isPresented: $ShowSaveError)
        {
            Button("OK", role: .cancel) { }
        }
        message:
        {
            Text(SaveErrorMessage)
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
                SaveErrorMessage = error.localizedDescription
                ShowSaveError = true
            }
        }
    }
    
    func IsTransparent(_ TheColor: Color) -> Bool
    {
        UIColor(TheColor).cgColor.alpha == 0
    }
}
