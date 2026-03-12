# SitePilot QR (VisionKit + SwiftUI)

A product-style iOS app that turns a scanned **job-site QR code** into immediate operational actions.

## Product goal

Move teams from scan-only behavior to **scan -> context -> action -> logged outcome**:

- Scan a site QR.
- Auto-load site/zone/task/safety context.
- Trigger actions: crew check-in, safety audit, issue report, task close.
- Track activity feed and productivity metrics.

## Architecture (MVVM)

- `Sources/Models`: domain models (`JobSitePayload`, `JobSiteAction`, metrics/logs)
- `Sources/Services`: QR parsing/resolution (`QRCodeResolver`)
- `Sources/ViewModels`: app state + action orchestration (`JobSiteScannerViewModel`)
- `Sources/Views`: composable UI cards/components + scanner surface

## Supported QR payload formats

- Pipe format: `SITE:NYC-014|ZONE:A3|TASK:Panel Inspection|PRIORITY:HIGH|SAFETY:Harness required`
- URL query: `https://ops.example.com/site?site=NYC-014&zone=A3&task=Panel%20Inspection&priority=high`
- JSON: `{"site":"NYC-014","zone":"A3","task":"Panel Inspection","priority":"high","safety":"Harness required"}`

## Apple docs used

- https://developer.apple.com/documentation/visionkit
- https://developer.apple.com/documentation/visionkit/datascannerviewcontroller
- https://developer.apple.com/documentation/visionkit/datascannerviewcontrollerdelegate/datascanner(_:becameunavailablewitherror:)

## Run notes

- `DataScannerViewController` requires a supported physical iPhone/iPad.
- Simulator will show fallback messaging where live camera scanning is unavailable.
