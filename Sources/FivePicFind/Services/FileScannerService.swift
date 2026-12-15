import Foundation

struct FileScannerService {
    /// Parse user input separated by commas, newlines, semicolons, or tabs.
    static func parseQueries(from rawInput: String) -> [String] {
        let separators = CharacterSet(charactersIn: ",\n\r;\t")
        var seen = Set<String>()
        var result: [String] = []

        for part in rawInput.components(separatedBy: separators) {
            let trimmed = part.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let key = trimmed.lowercased()
            if !seen.contains(key) {
                seen.insert(key)
                result.append(trimmed)
            }
        }
        return result
    }

    /// Normalize a query token by optionally stripping a trailing file extension (e.g. "IMG_1.jpg" -> "img_1").
    private static func normalizedToken(_ query: String, ignoreExtension: Bool) -> String {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard ignoreExtension else { return trimmed.lowercased() }

        let ns = trimmed as NSString
        let ext = ns.pathExtension
        // Strip extension if it looks like a short alphanumeric file extension (e.g., jpg, cr3, arw, nef, png)
        if !ext.isEmpty && ext.count <= 5 && ext.allSatisfy({ $0.isLetter || $0.isNumber }) {
            let stem = ns.deletingPathExtension
            if !stem.isEmpty {
                return stem.lowercased()
            }
        }
        return trimmed.lowercased()
    }

    /// Check if a file or folder name matches a query according to the selected strategy.
    private static func matches(
        fileName: String,
        baseName: String,
        query: String,
        strategy: MatchStrategy,
        ignoreInputExtension: Bool
    ) -> Bool {
        let fullLower = fileName.lowercased()
        let stemLower = baseName.lowercased()
        let rawQueryLower = query.lowercased()
        let token = normalizedToken(query, ignoreExtension: ignoreInputExtension)

        switch strategy {
        case .exact:
            return fullLower == rawQueryLower || stemLower == token

        case .contains:
            return fullLower.contains(rawQueryLower) || stemLower.contains(token)

        case .smart:
            // 1. Exact full filename or stem match
            if fullLower == rawQueryLower || stemLower == token {
                return true
            }
            // 2. Numeric or suffix code match (e.g. "6736" matches "IMG_6736", "DSC06736", "_MG_6736")
            if stemLower.hasSuffix(token) {
                let prefixLen = stemLower.count - token.count
                if prefixLen == 0 { return true }
                let idx = stemLower.index(stemLower.startIndex, offsetBy: prefixLen - 1)
                let boundaryChar = stemLower[idx]
                // Allow separator or leading zero before numeric code (e.g., DSC06736, IMG_6736, IMG-6736)
                if boundaryChar == "_" || boundaryChar == "-" || boundaryChar == " " || boundaryChar == "." || boundaryChar == "0" || !boundaryChar.isNumber {
                    return true
                }
            }
            // 3. Fallback: if token has >= 3 chars and contains letters/underscores (like "im_1", "img_2"), allow substring match
            if token.count >= 3 && token.contains(where: { $0.isLetter || $0 == "_" || $0 == "-" }) {
                if stemLower.contains(token) {
                    return true
                }
            }
            return false
        }
    }

    /// Scan source directory for matching photos or folders.
    static func scan(
        sourceURL: URL,
        queries: [String],
        mode: FilterMode,
        selectedExtensions: Set<String>,
        settings: AppSettings,
        onLog: @escaping @Sendable (String, ConsoleLogEntry.LogLevel) -> Void
    ) -> ScanSummary {
        let fm = FileManager.default
        let normalizedExts = Set(selectedExtensions.map { $0.lowercased() })
        let sourcePath = sourceURL.standardizedFileURL.path

        var matchedItems: [MatchedItem] = []
        var matchedQueryKeys = Set<String>()
        var scannedCount = 0
        var seenURLs = Set<URL>()

        let resourceKeys: [URLResourceKey] = [.isDirectoryKey, .fileSizeKey, .isRegularFileKey]
        let options: FileManager.DirectoryEnumerationOptions = settings.includeSubfolders
            ? [.skipsHiddenFiles]
            : [.skipsHiddenFiles, .skipsSubdirectoryDescendants]

        guard let enumerator = fm.enumerator(
            at: sourceURL,
            includingPropertiesForKeys: resourceKeys,
            options: options
        ) else {
            onLog("Không thể truy cập thư mục nguồn: \(sourcePath)", .error)
            return ScanSummary(matchedItems: [], missingQueries: queries, totalQueries: queries.count, scannedFilesCount: 0)
        }

        for case let itemURL as URL in enumerator {
            guard let values = try? itemURL.resourceValues(forKeys: Set(resourceKeys)) else { continue }
            let isDir = values.isDirectory ?? false

            if mode == .byPhoto {
                guard !isDir else { continue }
                scannedCount += 1

                let ext = itemURL.pathExtension.lowercased()
                if !normalizedExts.isEmpty && !normalizedExts.contains(ext) {
                    continue
                }

                let fileName = itemURL.lastPathComponent
                let baseName = itemURL.deletingPathExtension().lastPathComponent

                for query in queries {
                    if matches(
                        fileName: fileName,
                        baseName: baseName,
                        query: query,
                        strategy: settings.matchStrategy,
                        ignoreInputExtension: settings.ignoreInputExtension
                    ) {
                        matchedQueryKeys.insert(query.lowercased())
                        if !seenURLs.contains(itemURL) {
                            seenURLs.insert(itemURL)
                            let relPath = relativePath(of: itemURL, from: sourcePath)
                            let size = Int64(values.fileSize ?? 0)
                            matchedItems.append(
                                MatchedItem(
                                    url: itemURL,
                                    relativePath: relPath,
                                    matchedQuery: query,
                                    fileSize: size,
                                    isDirectory: false
                                )
                            )
                        }
                        break
                    }
                }
            } else {
                // Filter by Folder
                guard isDir else { continue }
                scannedCount += 1

                let folderName = itemURL.lastPathComponent
                for query in queries {
                    if matches(
                        fileName: folderName,
                        baseName: folderName,
                        query: query,
                        strategy: settings.matchStrategy,
                        ignoreInputExtension: false
                    ) {
                        matchedQueryKeys.insert(query.lowercased())
                        if !seenURLs.contains(itemURL) {
                            seenURLs.insert(itemURL)
                            let relPath = relativePath(of: itemURL, from: sourcePath)
                            let folderSize = calculateDirectorySize(url: itemURL)
                            matchedItems.append(
                                MatchedItem(
                                    url: itemURL,
                                    relativePath: relPath,
                                    matchedQuery: query,
                                    fileSize: folderSize,
                                    isDirectory: true
                                )
                            )
                        }
                        enumerator.skipDescendants()
                        break
                    }
                }
            }
        }

        matchedItems.sort { $0.fileName.localizedStandardCompare($1.fileName) == .orderedAscending }

        let missingQueries = queries.filter { !matchedQueryKeys.contains($0.lowercased()) }

        return ScanSummary(
            matchedItems: matchedItems,
            missingQueries: missingQueries,
            totalQueries: queries.count,
            scannedFilesCount: scannedCount
        )
    }

    /// Execute Copy or Move for selected matched items.
    static func executeTransfer(
        items: [MatchedItem],
        destinationURL: URL,
        action: TransferAction,
        settings: AppSettings,
        onProgress: @escaping @Sendable (Int, Int, String, ConsoleLogEntry.LogLevel) -> Void
    ) -> (success: Int, failed: Int) {
        let fm = FileManager.default
        var successCount = 0
        var failCount = 0
        let total = items.count

        // Ensure destination folder exists
        if !fm.fileExists(atPath: destinationURL.path) {
            do {
                try fm.createDirectory(at: destinationURL, withIntermediateDirectories: true)
            } catch {
                onProgress(0, total, "Không thể tạo thư mục đích: \(error.localizedDescription)", .error)
                return (0, total)
            }
        }

        for (index, item) in items.enumerated() {
            let targetURL: URL
            if settings.preserveFolderStructure {
                let targetParent = destinationURL.appendingPathComponent((item.relativePath as NSString).deletingLastPathComponent)
                try? fm.createDirectory(at: targetParent, withIntermediateDirectories: true)
                targetURL = destinationURL.appendingPathComponent(item.relativePath)
            } else {
                targetURL = destinationURL.appendingPathComponent(item.fileName)
            }

            let resolvedURL: URL?
            if fm.fileExists(atPath: targetURL.path) {
                switch settings.conflictResolution {
                case .skip:
                    onProgress(index + 1, total, "[BỎ QUA] Đã tồn tại: \(item.fileName)", .warning)
                    successCount += 1
                    continue
                case .overwrite:
                    do {
                        try fm.removeItem(at: targetURL)
                        resolvedURL = targetURL
                    } catch {
                        failCount += 1
                        onProgress(index + 1, total, "[LỖI] Không thể ghi đè \(item.fileName): \(error.localizedDescription)", .error)
                        continue
                    }
                case .rename:
                    resolvedURL = uniqueDestinationURL(for: targetURL, fileManager: fm)
                }
            } else {
                resolvedURL = targetURL
            }

            guard let finalDest = resolvedURL else { continue }

            do {
                switch action {
                case .copy:
                    try fm.copyItem(at: item.url, to: finalDest)
                    successCount += 1
                    onProgress(index + 1, total, "[OK] Copy: \(item.fileName)", .success)
                case .move:
                    try fm.moveItem(at: item.url, to: finalDest)
                    successCount += 1
                    onProgress(index + 1, total, "[OK] Di chuyển: \(item.fileName)", .success)
                }
            } catch {
                failCount += 1
                onProgress(index + 1, total, "[LỖI] \(item.fileName): \(error.localizedDescription)", .error)
            }
        }

        return (successCount, failCount)
    }

    private static func relativePath(of url: URL, from basePath: String) -> String {
        let full = url.standardizedFileURL.path
        if full.hasPrefix(basePath) {
            var rel = String(full.dropFirst(basePath.count))
            if rel.hasPrefix("/") { rel.removeFirst() }
            return rel
        }
        return url.lastPathComponent
    }

    private static func uniqueDestinationURL(for url: URL, fileManager: FileManager) -> URL {
        let folder = url.deletingLastPathComponent()
        let ext = url.pathExtension
        let stem = url.deletingPathExtension().lastPathComponent
        var counter = 1
        while true {
            let newName = ext.isEmpty ? "\(stem)_\(counter)" : "\(stem)_\(counter).\(ext)"
            let candidate = folder.appendingPathComponent(newName)
            if !fileManager.fileExists(atPath: candidate.path) {
                return candidate
            }
            counter += 1
        }
    }

    private static func calculateDirectorySize(url: URL) -> Int64 {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles]) else {
            return 0
        }
        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            if let size = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                total += Int64(size)
            }
        }
        return total
    }
}
