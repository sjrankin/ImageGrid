# Installing ImageGrid on older iPads

ImageGrid supports iPadOS 16 and later. Xcode 27 can no longer pair with or debug devices
running iPadOS 16, so running the app from Xcode on those iPads does not work. This page
describes how to put a built copy of the app on such an iPad instead.

These steps have not been tested end to end. The first part, Xcode 27 not connecting, was
seen on a first generation iPad Pro (9.7-inch, `iPad6,4`) running iPadOS 16.7.16.

## What goes wrong in Xcode 27

- The iPad shows up in Finder, but Device Hub never lists it as a usable device. Pairing
  stays on "Waiting to pair".
- `xcrun devicectl list devices` shows the iPad only as a bare entry with an ECID, no name
  and no state.
- `xcrun devicectl manage pair --device <ECID>` fails with `CoreDeviceError 1014`, because
  the only connection type Xcode finds for the iPad is the one used for restoring devices.

The cable, the Trust prompt and Developer Mode are not the cause. Apple's Xcode system
requirements say which OS versions Xcode 27 can run apps on, so check there if in doubt.

## Option 1: Build with Xcode 27 and install the file

This gives an app on the iPad, but no debugging from Xcode.

1. **Find the iPad's UDID.** Connect the iPad and open it in Finder. Click the line under
   its name until it shows "UDID", then copy it. For an older iPad it is also the USB serial
   number, which the Mac can read:

   ```bash
   system_profiler SPUSBHostDataType | grep -i -A8 "ipad"
   ```

2. **Register the iPad.** On developer.apple.com, open Certificates, Identifiers & Profiles
   and then Devices, and add the iPad with its UDID. Development and ad hoc builds only
   install on registered devices.

3. **Archive.** In Xcode choose Product > Archive, then Distribute App. The method names
   have changed over the years:

   | Older name | Name in Xcode 27 |
   |---|---|
   | Development | Debugging |
   | Ad Hoc | Release Testing |

   Choose **Debugging** and export the result. It needs no extra setup and works with a
   free developer account, though builds from a free account expire after 7 days. Release
   Testing needs a paid Apple Developer Program account. Automatic signing should create a
   profile that includes the registered iPad.

4. **Install.** Plug in the iPad and unlock it. Open Apple Configurator, then drag the
   exported `ImageGrid.ipa` onto the iPad, or use Add > Apps.

5. **Turn on Developer Mode if needed.** On the iPad, open Settings > Privacy & Security >
   Developer Mode, turn it on and let the iPad restart. The switch only appears after an app
   signed for development has been installed.

6. If the app shows as untrusted, open Settings > General > VPN & Device Management and
   trust the developer profile.

## Option 2: Use an older Xcode

Xcode 26 or earlier may still pair with and debug an iPadOS 16 device. Install it beside
Xcode 27 (for example as `Xcode-26.app`) and open `ImageGrid.xcodeproj` in it. The project
already targets iPadOS 16. This is the only route that allows breakpoints and console
output on the device.

## Option 3: Test on a simulator

Xcode 27 simulators cannot run iPadOS 16. Newer simulators are fine for checking behavior
and layout, but they do not show iPadOS 16 specific problems.

## Known limits on old iPads

- A first generation iPad Pro has 2 GB of memory, so very large photos may load slowly. A
  photo that cannot be read now shows a "Load Image" alert instead of failing silently.
- No logs reach Xcode from an iPad it cannot pair with. The Mac's Console app lists
  connected devices and can show the iPad's logs.
