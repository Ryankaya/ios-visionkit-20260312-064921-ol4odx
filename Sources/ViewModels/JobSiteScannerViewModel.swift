import Foundation

@MainActor
final class JobSiteScannerViewModel: ObservableObject {
    @Published var latestPayload: JobSitePayload?
    @Published var metrics = SiteMetrics()
    @Published var activityFeed: [ActivityLog] = []
    @Published var scanErrorMessage: String?
    @Published var statusMessage = "Scan a job-site QR to load context and trigger actions."

    private let resolver: QRCodeResolving
    private var recentPayloads: [String] = []
    private let maxRecentPayloadCount = 30

    init(resolver: QRCodeResolving = QRCodeResolver()) {
        self.resolver = resolver
    }

    func handleScannedCode(_ rawValue: String) {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return
        }

        guard !recentPayloads.contains(trimmed) else {
            return
        }

        recentPayloads.insert(trimmed, at: 0)
        if recentPayloads.count > maxRecentPayloadCount {
            recentPayloads.removeLast(recentPayloads.count - maxRecentPayloadCount)
        }

        let payload = resolver.resolve(trimmed)
        latestPayload = payload
        scanErrorMessage = nil
        metrics.scansToday += 1
        statusMessage = "Loaded \(payload.siteCode) in zone \(payload.zone). Choose an action."

        addLog(
            title: "QR Context Loaded",
            detail: "\(payload.siteCode) • \(payload.zone) • \(payload.task)"
        )
    }

    func handleScannerError(_ message: String) {
        scanErrorMessage = message
        statusMessage = "Scanner issue: \(message)"
    }

    func perform(_ action: JobSiteAction) {
        guard let payload = latestPayload else {
            statusMessage = "Scan a job-site QR before running actions."
            return
        }

        switch action {
        case .checkInCrew:
            metrics.crewCheckIns += 1
            statusMessage = "Crew checked in at \(payload.siteCode), zone \(payload.zone)."
            addLog(title: "Crew Checked In", detail: "Team linked to \(payload.siteCode) / \(payload.zone)")

        case .startSafetyAudit:
            metrics.safetyAudits += 1
            statusMessage = "Safety audit started for \(payload.siteCode)."
            addLog(title: "Safety Audit Started", detail: "PPE note: \(payload.safetyNote)")

        case .reportIssue:
            metrics.issuesLogged += 1
            statusMessage = "Issue routed with \(payload.priority.displayName) priority."
            addLog(title: "Issue Reported", detail: "\(payload.siteCode) • Task: \(payload.task)")

        case .closeTask:
            metrics.tasksClosed += 1
            statusMessage = "Task closed for \(payload.siteCode): \(payload.task)"
            addLog(title: "Task Closed", detail: "Work order marked complete")
        }
    }

    func clearActivityFeed() {
        activityFeed.removeAll()
        statusMessage = "Activity feed cleared."
    }

    private func addLog(title: String, detail: String) {
        activityFeed.insert(ActivityLog(title: title, detail: detail, date: Date()), at: 0)
        if activityFeed.count > 20 {
            activityFeed.removeLast(activityFeed.count - 20)
        }
    }
}
