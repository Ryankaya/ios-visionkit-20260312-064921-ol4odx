import SwiftUI
import VisionKit

struct ContentView: View {
    @State private var scannedValues: [String] = []
    @State private var errorMessage: String?

    private var scannerIsUsable: Bool {
        if #available(iOS 16.0, *) {
            return DataScannerViewController.isSupported && DataScannerViewController.isAvailable
        }
        return false
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if scannerIsUsable {
                    if #available(iOS 16.0, *) {
                        DataScannerView(scannedValues: $scannedValues, errorMessage: $errorMessage)
                            .frame(height: 320)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                            )
                    }
                } else {
                    Text("Live scanning is unavailable on this device or simulator. Run on a supported physical iPhone/iPad.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                HStack {
                    Text("Scanned Codes")
                        .font(.headline)
                    Spacer()
                    Button("Clear") {
                        scannedValues.removeAll()
                    }
                    .buttonStyle(.bordered)
                }

                List(scannedValues, id: \.self) { value in
                    Text(value)
                        .textSelection(.enabled)
                        .font(.body.monospaced())
                }
                .listStyle(.plain)
            }
            .padding()
            .navigationTitle("VisionKit Scanner")
        }
    }
}
