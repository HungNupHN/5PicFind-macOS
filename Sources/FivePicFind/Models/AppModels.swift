import Foundation

enum SidebarTab: String, CaseIterable {
    case filter
    case settings
}

enum FilterMode: String, CaseIterable, Identifiable, Sendable {
    case byPhoto = "Lọc Theo Ảnh"
    case byFolder = "Lọc Folder"

    var id: String { rawValue }
}

enum MatchStrategy: String, CaseIterable, Identifiable, Sendable {
    case smart = "Thông minh (Khớp tên hoặc hậu tố)"
    case contains = "Chứa mã ảnh"
    case exact = "Khớp chính xác tên file"

    var id: String { rawValue }
}

enum ConflictResolution: String, CaseIterable, Identifiable, Sendable {
    case rename = "Tự động đổi tên (_1, _2)"
    case overwrite = "Ghi đè file cũ"
    case skip = "Bỏ qua file trùng"

    var id: String { rawValue }
}

enum TransferAction: Sendable {
    case copy
    case move

    var label: String {
        switch self {
        case .copy: return "Copy"
        case .move: return "Di chuyển"
        }
    }
}

enum AppStatus: String {
    case idle = "CHỜ"
    case scanning = "ĐANG QUÉT..."
    case scanned = "ĐÃ QUÉT XONG"
    case copying = "ĐANG COPY..."
    case moving = "ĐANG DI CHUYỂN..."
    case completed = "HOÀN TẤT"
    case error = "CÓ LỖI"
}

struct MatchedItem: Identifiable, Hashable, Sendable {
    let id = UUID()
    let url: URL
    let relativePath: String
    let matchedQuery: String
    let fileSize: Int64
    let isDirectory: Bool
    var isSelected: Bool = true

    var fileName: String {
        url.lastPathComponent
    }

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
    }
}

struct ScanSummary: Sendable {
    var matchedItems: [MatchedItem] = []
    var missingQueries: [String] = []
    var totalQueries: Int = 0
    var scannedFilesCount: Int = 0

    var totalSelectedSize: Int64 {
        matchedItems.filter(\.isSelected).reduce(0) { $0 + $1.fileSize }
    }

    var formattedSelectedSize: String {
        ByteCountFormatter.string(fromByteCount: totalSelectedSize, countStyle: .file)
    }
}

struct ConsoleLogEntry: Identifiable {
    let id = UUID()
    let timestamp: String
    let message: String
    let level: LogLevel

    enum LogLevel: Sendable {
        case info
        case success
        case warning
        case error
    }
}

struct ExtensionCatalog {
    static let rawExtensions: [String] = [
        "NEF", "NRW", "CR2", "CR3", "CRW", "ARW", "SR2", "SRF", "RAF", "ORF", "RAW",
        "RW2", "RWL", "DNG", "BRAW", "IIQ", "R3D", "GPR", "SRW", "X3F", "PEF", "PTX",
        "3FR", "FFF"
    ]

    static let allExtensions: [String] = [
        // Row 1
        "NEF", "NRW", "CR2", "CR3", "CRW", "ARW", "SR2", "SRF", "RAF", "ORF", "RAW",
        // Row 2
        "RW2", "RWL", "DNG", "BRAW", "IIQ", "R3D", "GPR", "SRW", "X3F", "PEF", "PTX",
        // Row 3
        "3FR", "FFF", "JPG", "JPEG", "PNG", "WEBP", "GIF", "HEIC", "TIFF", "MP4", "MOV",
        // Row 4
        "PDF", "ZIP", "RAR"
    ]

    static let rawSet: Set<String> = Set(rawExtensions)
}

struct AppSettings: Sendable {
    var matchStrategy: MatchStrategy = .smart
    var includeSubfolders: Bool = true
    var preserveFolderStructure: Bool = false
    var conflictResolution: ConflictResolution = .rename
    var ignoreInputExtension: Bool = true
}
