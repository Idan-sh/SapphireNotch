//
//  BrowserDownloadPolicy.swift
//  Sapphire
//

import Foundation
import SQLite3

enum DownloadMonitorPublishPolicy {
    /// Publish when the set of partial files changes, including when the last one disappears.
    static func shouldPublish(activeFileURLs: Set<URL>, publishedFileURLs: Set<URL>, progressChanged: Bool) -> Bool {
        if activeFileURLs != publishedFileURLs { return true }
        return progressChanged
    }
}

enum DownloadFileName {
    static func displayName(forPartialURL url: URL, targetPath: String?) -> String {
        let fallback = strippedPartialName(url)
        guard let targetPath, !targetPath.isEmpty else { return fallback }
        let targetURL = URL(fileURLWithPath: targetPath)
        let targetName = targetURL.lastPathComponent
        let targetBase = strippedPartialName(targetURL)
        guard isUnconfirmedPlaceholder(fallback), !isUnconfirmedPlaceholder(targetBase), !targetName.isEmpty else {
            return fallback
        }
        if ["crdownload", "part", "download"].contains(targetURL.pathExtension.lowercased()) {
            return targetBase
        }
        return targetName
    }

    static func isUnconfirmedPlaceholder(_ name: String) -> Bool {
        let parts = name.split(separator: " ", maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2 else { return false }
        return parts[0].caseInsensitiveCompare("Unconfirmed") == .orderedSame && parts[1].allSatisfy(\.isNumber) && !parts[1].isEmpty
    }

    private static func strippedPartialName(_ url: URL) -> String {
        let fileNameWithExt = url.lastPathComponent
        guard !url.pathExtension.isEmpty else { return fileNameWithExt }
        let ext = "." + url.pathExtension
        guard let range = fileNameWithExt.range(of: ext, options: [.caseInsensitive, .backwards]) else {
            return fileNameWithExt
        }
        return String(fileNameWithExt[..<range.lowerBound])
    }
}

struct ChromiumDownloadSnapshot: Equatable {
    var totalBytes: Int64
    var targetPath: String?
    var targetFileName: String?
    var isComplete: Bool
}

enum ChromiumHistoryDatabase {
    static func readOnlyURI(forDatabasePath path: String) -> String {
        URL(fileURLWithPath: path).absoluteString + "?immutable=1"
    }

    static func snapshot(inDatabaseAt databasePath: String, partialURL: URL) -> ChromiumDownloadSnapshot? {
        let uri = readOnlyURI(forDatabasePath: databasePath)
        var database: OpaquePointer?
        let openResult = sqlite3_open_v2(uri, &database, SQLITE_OPEN_READONLY | SQLITE_OPEN_URI, nil)
        guard openResult == SQLITE_OK else {
            sqlite3_close(database)
            return nil
        }
        defer { sqlite3_close(database) }

        let partialPath = partialURL.path
        let basePath = partialURL.deletingPathExtension().path
        let query = """
            SELECT total_bytes, target_path, state FROM downloads
            WHERE current_path = ?
               OR (state = 0 AND (target_path = ? OR target_path = ? OR current_path = ?))
            ORDER BY start_time DESC LIMIT 1
            """
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(database, query, -1, &statement, nil) == SQLITE_OK else { return nil }
        defer { sqlite3_finalize(statement) }

        let bindValues = [partialPath, partialPath, basePath, basePath]
        var index = 1
        for value in bindValues {
            value.withCString { path in
                sqlite3_bind_text(statement, Int32(index), path, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
            }
            index += 1
        }

        guard sqlite3_step(statement) == SQLITE_ROW else { return nil }
        let totalBytes = sqlite3_column_int64(statement, 0)
        let targetPath: String? = {
            guard let bytes = sqlite3_column_text(statement, 1) else { return nil }
            let value = String(cString: bytes)
            return value.isEmpty ? nil : value
        }()
        let state = sqlite3_column_int(statement, 2)
        let targetFileName = targetPath.map { URL(fileURLWithPath: $0).lastPathComponent }
        return ChromiumDownloadSnapshot(
            totalBytes: totalBytes,
            targetPath: targetPath,
            targetFileName: targetFileName,
            isComplete: state == 1
        )
    }
}

struct TrackedBrowserDownload: Equatable {
    var currentPath: String
    var targetPath: String
    var receivedBytes: Int64
    var totalBytes: Int64
    var state: Int
    var endTime: Int64
}

enum BrowserDownloadLocator {
    static let finishedFileMatchWindow: TimeInterval = 30

    static func chromeTimestamp(for date: Date) -> Int64 {
        Int64((date.timeIntervalSince1970 + 11_644_473_600) * 1_000_000)
    }

    static func matchesVisibleFile(_ filePath: String, download: TrackedBrowserDownload, now: Date) -> Bool {
        guard !filePath.isEmpty else { return false }
        let pathMatches = filePath == download.currentPath || filePath == download.targetPath
        guard pathMatches else { return false }
        if download.state == 0 { return true }
        guard download.state == 1, download.endTime > 0 else { return false }
        let endedAt = Date(timeIntervalSince1970: Double(download.endTime) / 1_000_000 - 11_644_473_600)
        return now.timeIntervalSince(endedAt) <= finishedFileMatchWindow && now >= endedAt
    }
}
