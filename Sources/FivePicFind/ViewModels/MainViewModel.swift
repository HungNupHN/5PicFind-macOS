import AppKit
import Foundation
import SwiftUI

@MainActor
final class MainViewModel: ObservableObject {
    // Navigation & Theme
    @Published var selectedTab: SidebarTab = .filter
    @Published var isDarkMode: Bool = false

    // Paths
    @Published var sourcePath: String = ""
    @Published var destinationPath: String = ""

    // Filter configuration
    @Published var filterMode: FilterMode = .byPhoto
    @Published var queryInput: String = ""
    @Published var selectedExtensions: Set<String> = []

    // Settings
    @Published var settings: AppSettings = AppSettings()

    // Status & Metrics
    @Published var status: AppStatus = .idle
    @Published var successCount: Int = 0
    @Published var errorCount: Int = 0
    @Published var notFoundCount: Int = 0
    @Published var isBusy: Bool = false
    @Published var progressValue: Double = 0.0

    // Scan results & review sheet
    @Published var scanSummary: ScanSummary = ScanSummary()
    @Published var showResultsSheet: Bool = false

    // Console Output
    @Published var logs: [ConsoleLogEntry] = []

    private let timeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df
    }()

    var parsedQueryCount: Int {
        FileScannerService.parseQueries(from: queryInput).count
    }

    var canScan: Bool {
        !isBusy && !sourcePath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && parsedQueryCount > 0
    }

    var hasScanResults: Bool {
        !scanSummary.matchedItems.isEmpty
    }

    // MARK: - Folder Pickers

    func pickSourceFolder() {
        if let url = openFolderPanel(title: "Chọn thư mục chứa ảnh gốc (Source)") {
            sourcePath = url.path
            appendLog("Đã chọn nguồn: \(url.path)", level: .info)
        }
    }

    func pickDestinationFolder() {
        if let url = openFolderPanel(title: "Chọn nơi lưu ảnh đã lọc (Destination)") {
            destinationPath = url.path
            appendLog("Đã chọn đích: \(url.path)", level: .info)
        }
    }

    private func openFolderPanel(title: String) -> URL? {
        let panel = NSOpenPanel()
        panel.title = title
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        return panel.runModal() == .OK ? panel.url : nil
    }

    func openDestinationInFinder() {
        guard !destinationPath.isEmpty else { return }
        let url = URL(fileURLWithPath: destinationPath)
        NSWorkspace.shared.open(url)
    }

    // MARK: - Extensions

    func toggleExtension(_ ext: String) {
        if selectedExtensions.contains(ext) {
            selectedExtensions.remove(ext)
        } else {
            selectedExtensions.insert(ext)
        }
    }

    func selectRawExtensions() {
        selectedExtensions.formUnion(ExtensionCatalog.rawSet)
        appendLog("Đã chọn tất cả định dạng RAW (\(ExtensionCatalog.rawSet.count) định dạng).", level: .info)
    }

    func clearExtensions() {
        selectedExtensions.removeAll()
        appendLog("Đã bỏ chọn tất cả định dạng (sẽ quét mọi loại file).", level: .info)
    }

    // MARK: - Scan & Transfer

    func startScan() {
        let trimmedSource = sourcePath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSource.isEmpty else {
            appendLog("Vui lòng chọn thư mục NGUỒN (Source) trước khi quét.", level: .error)
            return
        }

        let sourceURL = URL(fileURLWithPath: trimmedSource)
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: sourceURL.path, isDirectory: &isDir), isDir.boolValue else {
            appendLog("Thư mục nguồn không tồn tại: \(trimmedSource)", level: .error)
            return
        }

        let queries = FileScannerService.parseQueries(from: queryInput)
        guard !queries.isEmpty else {
            appendLog("Vui lòng nhập ít nhất 1 mã ảnh / tên file để tìm kiếm.", level: .error)
            return
        }

        isBusy = true
        status = .scanning
        successCount = 0
        errorCount = 0
        notFoundCount = 0
        progressValue = 0
        scanSummary = ScanSummary()

        let currentMode = filterMode
        let currentExts = selectedExtensions
        let currentSettings = settings

        appendLog("--- Bắt đầu quét (\(currentMode.rawValue)) ---", level: .info)
        appendLog("Số mã cần tìm: \(queries.count) | Định dạng: \(currentExts.isEmpty ? "Tất cả" : "\(currentExts.count) đã chọn")", level: .info)

        Task.detached(priority: .userInitiated) { [weak self] in
            let summary = FileScannerService.scan(
                sourceURL: sourceURL,
                queries: queries,
                mode: currentMode,
                selectedExtensions: currentExts,
                settings: currentSettings
            ) { msg, level in
                Task { @MainActor [weak self] in
                    self?.appendLog(msg, level: level)
                }
            }

            await MainActor.run { [weak self] in
                guard let self else { return }
                self.scanSummary = summary
                self.notFoundCount = summary.missingQueries.count
                self.isBusy = false
                self.status = .scanned

                self.appendLog("Đã quét \(summary.scannedFilesCount) mục trong thư mục nguồn.", level: .info)
                self.appendLog("Tìm thấy: \(summary.matchedItems.count) mục (\(summary.formattedSelectedSize))", level: summary.matchedItems.isEmpty ? .warning : .success)

                if !summary.missingQueries.isEmpty {
                    let preview = summary.missingQueries.prefix(8).joined(separator: ", ")
                    let suffix = summary.missingQueries.count > 8 ? " ... (+\(summary.missingQueries.count - 8))" : ""
                    self.appendLog("Không tìm thấy (\(summary.missingQueries.count)): \(preview)\(suffix)", level: .warning)
                }

                self.showResultsSheet = true
            }
        }
    }

    func executeTransfer(action: TransferAction) {
        let trimmedDest = destinationPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDest.isEmpty else {
            appendLog("Vui lòng chọn thư mục ĐÍCH (Destination) trước khi \(action.label.lowercased()).", level: .error)
            return
        }

        let selectedItems = scanSummary.matchedItems.filter(\.isSelected)
        guard !selectedItems.isEmpty else {
            appendLog("Không có file nào được chọn để \(action.label.lowercased()).", level: .warning)
            return
        }

        showResultsSheet = false
        isBusy = true
        status = action == .copy ? .copying : .moving
        successCount = 0
        errorCount = 0
        progressValue = 0

        let destURL = URL(fileURLWithPath: trimmedDest)
        let currentSettings = settings

        appendLog("--- Bắt đầu \(action.label) \(selectedItems.count) mục sang đích ---", level: .info)

        Task.detached(priority: .userInitiated) { [weak self] in
            let result = FileScannerService.executeTransfer(
                items: selectedItems,
                destinationURL: destURL,
                action: action,
                settings: currentSettings
            ) { current, total, msg, level in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.progressValue = total > 0 ? Double(current) / Double(total) : 0
                    self.appendLog(msg, level: level)
                }
            }

            await MainActor.run { [weak self] in
                guard let self else { return }
                self.successCount = result.success
                self.errorCount = result.failed
                self.isBusy = false
                self.progressValue = 1.0
                self.status = result.failed == 0 ? .completed : .error
                self.appendLog("Hoàn tất \(action.label)! Thành công: \(result.success) | Lỗi: \(result.failed)", level: result.failed == 0 ? .success : .warning)
            }
        }
    }

    // MARK: - Helpers

    func appendLog(_ message: String, level: ConsoleLogEntry.LogLevel) {
        let entry = ConsoleLogEntry(
            timestamp: timeFormatter.string(from: Date()),
            message: message,
            level: level
        )
        logs.append(entry)
        if logs.count > 500 {
            logs.removeFirst(logs.count - 500)
        }
    }

    func clearLogs() {
        logs.removeAll()
    }

    func pasteFromClipboard() {
        if let str = NSPasteboard.general.string(forType: .string) {
            if queryInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                queryInput = str
            } else {
                queryInput += ", " + str
            }
        }
    }

    func toggleAllScanItems(_ selected: Bool) {
        for i in scanSummary.matchedItems.indices {
            scanSummary.matchedItems[i].isSelected = selected
        }
    }
}
