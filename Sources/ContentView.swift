import SwiftUI
import VisionKit

struct ContentView: View {
    @StateObject private var viewModel = JobSiteScannerViewModel()

    private var scannerIsUsable: Bool {
        if #available(iOS 16.0, *) {
            return DataScannerViewController.isSupported && DataScannerViewController.isAvailable
        }
        return false
    }

    private var formattedNow: String {
        Date.now.formatted(date: .abbreviated, time: .shortened)
    }

    private var latestPriorityColor: Color {
        switch viewModel.latestPayload?.priority {
        case .low: return Color(red: 0.13, green: 0.63, blue: 0.39)
        case .medium: return Color(red: 0.12, green: 0.49, blue: 0.95)
        case .high: return Color(red: 0.95, green: 0.58, blue: 0.15)
        case .urgent: return Color(red: 0.89, green: 0.23, blue: 0.16)
        case .none: return Color.secondary
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                background

                ScrollView {
                    VStack(spacing: 20) {
                        heroCard
                        scannerCard
                        contextCard
                        actionsCard
                        activityCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("SitePilot QR")
                        .font(.headline.weight(.semibold))
                }
            }
        }
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0.95, green: 0.97, blue: 1.0),
                Color(red: 0.92, green: 0.96, blue: 0.98),
                Color(red: 0.97, green: 0.95, blue: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            Circle()
                .fill(Color(red: 0.25, green: 0.56, blue: 0.95).opacity(0.15))
                .frame(width: 300, height: 300)
                .offset(x: 130, y: -280)
                .blur(radius: 10)
        )
        .overlay(
            Circle()
                .fill(Color(red: 0.12, green: 0.67, blue: 0.58).opacity(0.13))
                .frame(width: 260, height: 260)
                .offset(x: -150, y: 360)
                .blur(radius: 14)
        )
        .ignoresSafeArea()
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Job-site QR Operations")
                .font(.title2.weight(.bold))
            Text("Scan once, then trigger check-in, safety, and task workflows in seconds.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                MetricChip(
                    title: "Productivity",
                    value: "\(viewModel.metrics.productivityScore)%",
                    symbolName: "speedometer",
                    accent: .blue
                )
                MetricChip(
                    title: "Scans Today",
                    value: "\(viewModel.metrics.scansToday)",
                    symbolName: "qrcode.viewfinder",
                    accent: .teal
                )
            }

            HStack(spacing: 10) {
                MetricChip(
                    title: "Check-ins",
                    value: "\(viewModel.metrics.crewCheckIns)",
                    symbolName: "person.2.fill",
                    accent: .indigo
                )
                MetricChip(
                    title: "Tasks Closed",
                    value: "\(viewModel.metrics.tasksClosed)",
                    symbolName: "checkmark.circle.fill",
                    accent: .green
                )
            }
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var scannerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Live Scanner")
                    .font(.headline)
                Spacer()
                Text(formattedNow)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Group {
                if scannerIsUsable {
                    if #available(iOS 16.0, *) {
                        DataScannerView(
                            onCodeScanned: viewModel.handleScannedCode,
                            onError: viewModel.handleScannerError
                        )
                        .frame(height: 280)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Color.primary.opacity(0.12), lineWidth: 1)
                        )
                    }
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "iphone.slash")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Text("Live scanning requires a supported physical iPhone/iPad.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 42)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }

            Text(viewModel.statusMessage)
                .font(.footnote)
                .foregroundStyle(.secondary)

            if let scanErrorMessage = viewModel.scanErrorMessage {
                Text(scanErrorMessage)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.red)
            }
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var contextCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Current Site Context")
                .font(.headline)

            if let payload = viewModel.latestPayload {
                VStack(spacing: 10) {
                    contextRow(label: "Site", value: payload.siteCode)
                    contextRow(label: "Zone", value: payload.zone)
                    contextRow(label: "Task", value: payload.task)
                    contextRow(label: "Safety", value: payload.safetyNote)

                    HStack {
                        Text("Priority")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(payload.priority.displayName)
                            .font(.subheadline.weight(.semibold))
                            .padding(.vertical, 6)
                            .padding(.horizontal, 12)
                            .background(latestPriorityColor.opacity(0.18), in: Capsule())
                            .foregroundStyle(latestPriorityColor)
                    }
                }
            } else {
                Text("Scan a job-site QR to populate operational context automatically.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            }
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var actionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(JobSiteAction.allCases) { action in
                    QuickActionButton(
                        action: action,
                        isEnabled: viewModel.latestPayload != nil,
                        onTap: { viewModel.perform(action) }
                    )
                }
            }
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var activityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Activity Feed")
                    .font(.headline)
                Spacer()
                Button("Clear") {
                    viewModel.clearActivityFeed()
                }
                .buttonStyle(.bordered)
            }

            if viewModel.activityFeed.isEmpty {
                Text("No actions yet. Scan a code to start your job-site flow.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ForEach(viewModel.activityFeed.prefix(6)) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title)
                            .font(.subheadline.weight(.semibold))
                        Text(item.detail)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Text(item.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func contextRow(label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 64, alignment: .leading)

            Text(value)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
