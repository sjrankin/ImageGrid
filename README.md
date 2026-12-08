# ImageGrid
Stuart Rankin\
December 2026

## Summary
Program that draws a grid on an image for the purpose of enabling users to use the grid technique to draw detail drawings from the source image. The app was written to work with iPadOS 16+ and expects to be run on an iPad.

This app was written for my wife who expressed an interest in a tool of this nature.

## Usage
The user will select an image in the photos library, which will then show up in the main view. The user then selects a grid color (the previous grid color is saved and will be reused until the user changes it). A grid is then drawn on the image. The user can change the grid gap size from 64x64 to 1024x1024 at any time.

Zooming in and out is accomplished with the standard pinch gestures. A copy of the image with the current grid can be saved at any time.

## Notes
My wife's iPad has iPadOS 16 and is too old to update to a newer version. So I had to implement everything using older API calls. This was straightforward.

However, my Mac has macOS 27.2 on it, and I am (currently) running Xcode 27.2, which does not support iPadOS 16. macOS 27.2 does not support the most recent version of Xcode that *does* support iPadOS 16. 

The solution was to create a debug archive of the binary and load it onto my wife's iPad using Apple Configurator.

### User Interface

The user interface is straightforward and is designed to work in portrait or landscape orientations.

<img src="Images/ImageGridPortrait.PNG" alt="ImageGrid in portrait orientation." height="1000">

<img src="Images/ImageGridLandscape.PNG" alt="ImageGrid in landscape orientation." width="1000">

The largest area in the app (with a dark gray background) is where the image will be displayed. Tools are on the bottom.

### Usage
1. To open an image, tap **Load Image** and follow the normal iPadOS prompts.
2. The first time you run the app, the grid color will be transparent. Tap the rainbow button on the bottom right and drag the opacity slider to the right. Select a grid color if you prefer a different color.
3. You will then see a square grid overlaid on the image. 
4. You can change the size of the grid with the slider (with the small and large image icons). ImageGrid will remember your grid size between instantiations.
5. You can tell ImageGrid the size of your paper by tapping on the document button next to the color button.
6. By telling ImageGrid the size of your paper, you can add a scale to the overlay, which helps understand how to translate points on the iPad's screen to the paper whose size you selected.
7. You can also tell ImageGrid to show the grid size as well as hash marks on each grid square.
8. You can tap on any grid square in the image and the size of that particular square (or rectangle) will show up under the slider.
9. You can also save a copy of the image with the plain grid on top of it for use later on. Remember, once you save the image with the grid, that particular image has a static grid and cannot be changed. (But, you can always just open the original again and change the grid however you like.)

### Demonstration
Here is a short video of ImageGrid running on iPad hardware.

https://github.com/user-attachments/assets/39215c81-2de6-422a-9adc-64e639553d30

Video created on a fourth generation iPad Pro.



