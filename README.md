# VisionKit Scanner Demo

A minimal SwiftUI iOS app that demonstrates **VisionKit** live scanning using `DataScannerViewController`.

## What it demonstrates

- Live camera-based scanning for QR and barcode content.
- Handling scanner availability and runtime errors.
- Displaying newly recognized values in a simple SwiftUI list.

## Apple documentation used

- https://developer.apple.com/documentation/visionkit
- https://developer.apple.com/documentation/visionkit/datascannerviewcontroller
- https://developer.apple.com/documentation/visionkit/datascannerviewcontrollerdelegate/datascanner(_:becameunavailablewitherror:)

## Run notes

- `DataScannerViewController` requires a supported physical device.
- The app shows a fallback message when scanner support is unavailable (for example in Simulator).
