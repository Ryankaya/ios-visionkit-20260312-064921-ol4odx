import Foundation

enum ScanPriority: String, CaseIterable, Codable {
    case low
    case medium
    case high
    case urgent

    var displayName: String {
        rawValue.capitalized
    }
}

struct JobSitePayload: Identifiable, Equatable {
    let id = UUID()
    let rawValue: String
    let siteCode: String
    let zone: String
    let task: String
    let priority: ScanPriority
    let safetyNote: String
    let scannedAt: Date
}

enum JobSiteAction: String, CaseIterable, Identifiable {
    case checkInCrew
    case startSafetyAudit
    case reportIssue
    case closeTask

    var id: String { rawValue }

    var title: String {
        switch self {
        case .checkInCrew: return "Check In Crew"
        case .startSafetyAudit: return "Start Safety Audit"
        case .reportIssue: return "Report Issue"
        case .closeTask: return "Close Task"
        }
    }

    var subtitle: String {
        switch self {
        case .checkInCrew: return "Log team arrival for this zone"
        case .startSafetyAudit: return "Launch prefilled checklist"
        case .reportIssue: return "Create and route site incident"
        case .closeTask: return "Mark work order complete"
        }
    }

    var symbolName: String {
        switch self {
        case .checkInCrew: return "person.3.sequence.fill"
        case .startSafetyAudit: return "checklist.checked"
        case .reportIssue: return "exclamationmark.bubble.fill"
        case .closeTask: return "checkmark.seal.fill"
        }
    }
}

struct SiteMetrics {
    var scansToday: Int = 0
    var crewCheckIns: Int = 0
    var safetyAudits: Int = 0
    var issuesLogged: Int = 0
    var tasksClosed: Int = 0

    var productivityScore: Int {
        let base = 35
        let score = base + (tasksClosed * 12) + (safetyAudits * 8) + (crewCheckIns * 5) - (issuesLogged * 3)
        return min(max(score, 0), 100)
    }
}

struct ActivityLog: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let date: Date
}
