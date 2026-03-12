import SwiftUI
import VisionKit

@available(iOS 16.0, *)
struct DataScannerView: UIViewControllerRepresentable {
    @Binding var scannedValues: [String]
    @Binding var errorMessage: String?

    func makeCoordinator() -> Coordinator {
        Coordinator(scannedValues: $scannedValues, errorMessage: $errorMessage)
    }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.qr, .ean13, .code128, .aztec])],
            qualityLevel: .balanced,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: false,
            isPinchToZoomEnabled: true,
            isGuidanceEnabled: true,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator

        do {
            try scanner.startScanning()
        } catch {
            context.coordinator.errorMessage = "Unable to start scanner: \(error.localizedDescription)"
        }

        return scanner
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {
        if !uiViewController.isScanning {
            do {
                try uiViewController.startScanning()
            } catch {
                context.coordinator.errorMessage = "Unable to resume scanner: \(error.localizedDescription)"
            }
        }
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        @Binding var scannedValues: [String]
        @Binding var errorMessage: String?

        init(scannedValues: Binding<[String]>, errorMessage: Binding<String?>) {
            _scannedValues = scannedValues
            _errorMessage = errorMessage
        }

        func dataScanner(
            _ dataScanner: DataScannerViewController,
            didAdd addedItems: [RecognizedItem],
            allItems: [RecognizedItem]
        ) {
            for item in addedItems {
                switch item {
                case .barcode(let barcode):
                    let raw = barcode.payloadStringValue ?? barcode.observation.symbology.rawValue
                    if !raw.isEmpty, !scannedValues.contains(raw) {
                        scannedValues.insert(raw, at: 0)
                    }
                default:
                    continue
                }
            }
        }

        func dataScanner(
            _ dataScanner: DataScannerViewController,
            becameUnavailableWithError error: DataScannerViewController.ScanningUnavailable
        ) {
            errorMessage = "Scanner unavailable: \(error.localizedDescription)"
        }
    }
}
