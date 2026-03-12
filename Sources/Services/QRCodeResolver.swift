import Foundation

protocol QRCodeResolving {
    func resolve(_ rawValue: String) -> JobSitePayload
}

struct QRCodeResolver: QRCodeResolving {
    func resolve(_ rawValue: String) -> JobSitePayload {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)

        if let payload = resolvePipeFormat(trimmed) {
            return payload
        }

        if let payload = resolveURLFormat(trimmed) {
            return payload
        }

        if let payload = resolveJSONFormat(trimmed) {
            return payload
        }

        return JobSitePayload(
            rawValue: trimmed,
            siteCode: inferredSiteCode(from: trimmed),
            zone: "General",
            task: "Perform job-site walk-through",
            priority: .medium,
            safetyNote: "Standard PPE required",
            scannedAt: Date()
        )
    }

    private func resolvePipeFormat(_ rawValue: String) -> JobSitePayload? {
        guard rawValue.contains("|") else {
            return nil
        }

        var values: [String: String] = [:]
        for segment in rawValue.split(separator: "|") {
            let pair = segment.split(separator: ":", maxSplits: 1)
            guard pair.count == 2 else { continue }
            let key = pair[0].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let value = pair[1].trimmingCharacters(in: .whitespacesAndNewlines)
            values[key] = value
        }

        guard let site = values["site"] else {
            return nil
        }

        return JobSitePayload(
            rawValue: rawValue,
            siteCode: site,
            zone: values["zone"] ?? "General",
            task: values["task"] ?? "Run standard inspection",
            priority: parsePriority(values["priority"]),
            safetyNote: values["safety"] ?? "Standard PPE required",
            scannedAt: Date()
        )
    }

    private func resolveURLFormat(_ rawValue: String) -> JobSitePayload? {
        guard let components = URLComponents(string: rawValue) else {
            return nil
        }

        let queryItems = components.queryItems ?? []
        let site = value(for: ["site", "siteCode", "id"], in: queryItems)

        guard let site else {
            return nil
        }

        return JobSitePayload(
            rawValue: rawValue,
            siteCode: site,
            zone: value(for: ["zone", "area"], in: queryItems) ?? "General",
            task: value(for: ["task", "work", "job"], in: queryItems) ?? "Run standard inspection",
            priority: parsePriority(value(for: ["priority", "risk"], in: queryItems)),
            safetyNote: value(for: ["safety", "ppe"], in: queryItems) ?? "Standard PPE required",
            scannedAt: Date()
        )
    }

    private func resolveJSONFormat(_ rawValue: String) -> JobSitePayload? {
        guard let data = rawValue.data(using: .utf8),
              let jsonObject = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let site = jsonObject["site"] as? String else {
            return nil
        }

        let zone = (jsonObject["zone"] as? String) ?? "General"
        let task = (jsonObject["task"] as? String) ?? "Run standard inspection"
        let priorityValue = jsonObject["priority"] as? String
        let safety = (jsonObject["safety"] as? String) ?? "Standard PPE required"

        return JobSitePayload(
            rawValue: rawValue,
            siteCode: site,
            zone: zone,
            task: task,
            priority: parsePriority(priorityValue),
            safetyNote: safety,
            scannedAt: Date()
        )
    }

    private func parsePriority(_ rawValue: String?) -> ScanPriority {
        guard let rawValue = rawValue?.lowercased() else {
            return .medium
        }
        return ScanPriority(rawValue: rawValue) ?? .medium
    }

    private func value(for names: [String], in queryItems: [URLQueryItem]) -> String? {
        for name in names {
            if let found = queryItems.first(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame })?.value,
               !found.isEmpty {
                return found
            }
        }
        return nil
    }

    private func inferredSiteCode(from rawValue: String) -> String {
        let compact = rawValue.replacingOccurrences(of: " ", with: "")
        if compact.count >= 8 {
            return "SITE-\(compact.prefix(8).uppercased())"
        }
        return "SITE-UNKNOWN"
    }
}
