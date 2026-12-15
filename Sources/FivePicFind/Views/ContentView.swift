import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @ObservedObject var viewModel: MainViewModel

    private var accentBlue: Color { Color(red: 0.10, green: 0.17, blue: 0.94) }
    private var tipPurpleStart: Color { Color(red: 0.36, green: 0.14, blue: 0.92) }
    private var tipPurpleEnd: Color { Color(red: 0.28, green: 0.10, blue: 0.80) }

    private var pageBackground: Color {
        viewModel.isDarkMode
            ? Color(red: 0.08, green: 0.09, blue: 0.12)
            : Color(red: 0.945, green: 0.955, blue: 0.97)
    }

    private var cardBackground: Color {
        viewModel.isDarkMode
            ? Color(red: 0.12, green: 0.135, blue: 0.175)
            : Color.white
    }

    private var cardBorder: Color {
        viewModel.isDarkMode
            ? Color.white.opacity(0.08)
            : Color.black.opacity(0.07)
    }

    private var inputBackground: Color {
        viewModel.isDarkMode
            ? Color(red: 0.09, green: 0.10, blue: 0.13)
            : Color(red: 0.96, green: 0.965, blue: 0.975)
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebarView

            Divider()
                .opacity(0.4)

            Group {
                if viewModel.selectedTab == .filter {
                    mainDashboardView
                } else {
                    SettingsView(viewModel: viewModel, cardBackground: cardBackground, cardBorder: cardBorder, accentBlue: accentBlue)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(pageBackground)
        }
        .sheet(isPresented: $viewModel.showResultsSheet) {
            ScanResultSheet(viewModel: viewModel, accentBlue: accentBlue)
        }
    }

    // MARK: - Left Sidebar

    private var sidebarView: some View {
        VStack(spacing: 16) {
            // Theme Toggle Button (matches top blue sun button in screenshot)
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.isDarkMode.toggle()
                }
            } label: {
                Image(systemName: viewModel.isDarkMode ? "moon.fill" : "sun.max.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(accentBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: accentBlue.opacity(0.3), radius: 6, y: 2)
            }
            .buttonStyle(.plain)
            .help(viewModel.isDarkMode ? "Chuyển sang giao diện Sáng" : "Chuyển sang giao diện Tối")
            .padding(.top, 20)

            // Dashboard / Filter Icon
            sidebarIconButton(
                systemName: "square.grid.2x2",
                isActive: viewModel.selectedTab == .filter,
                tooltip: "Lọc ảnh"
            ) {
                viewModel.selectedTab = .filter
            }

            // Settings Icon
            sidebarIconButton(
                systemName: "gearshape",
                isActive: viewModel.selectedTab == .settings,
                tooltip: "Cài đặt"
            ) {
                viewModel.selectedTab = .settings
            }

            Spacer()
        }
        .frame(width: 62)
        .background(cardBackground)
    }

    private func sidebarIconButton(
        systemName: String,
        isActive: Bool,
        tooltip: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(isActive ? accentBlue : .secondary)
                .frame(width: 38, height: 38)
                .background(isActive ? accentBlue.opacity(0.12) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .help(tooltip)
    }

    // MARK: - Main Dashboard

    private var mainDashboardView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Header
                VStack(alignment: .leading, spacing: 2) {
                    Text("5PicFind")
                        .font(.system(size: 24, weight: .heavy, design: .default))
                    Text("Power By ATIN PRODUCTION")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 4)

                // 2-Column Layout
                HStack(alignment: .top, spacing: 18) {
                    // LEFT COLUMN (~66%)
                    VStack(spacing: 16) {
                        folderSelectionCard
                        filterConfigCard
                    }
                    .frame(maxWidth: .infinity)

                    // RIGHT COLUMN (~34%)
                    VStack(spacing: 14) {
                        statusCard
                        consoleOutputCard
                        actionButtonsSection
                        tipCard
                    }
                    .frame(width: 320)
                }
            }
            .padding(.horizontal, 26)
            .padding(.vertical, 20)
        }
    }

    // MARK: - Folder Selection Card

    private var folderSelectionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Source
            VStack(alignment: .leading, spacing: 7) {
                Text("NGUỒN (SOURCE)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)

                HStack(spacing: 10) {
                    TextField("Chọn thư mục chứa ảnh gốc...", text: $viewModel.sourcePath)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                        .padding(.horizontal, 12)
                        .frame(height: 38)
                        .background(inputBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(cardBorder, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                            handleFolderDrop(providers: providers) { path in
                                viewModel.sourcePath = path
                            }
                        }

                    Button {
                        viewModel.pickSourceFolder()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "folder")
                                .font(.system(size: 12, weight: .semibold))
                            Text("CHỌN")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundColor(.primary)
                        .frame(width: 96, height: 38)
                        .background(viewModel.isDarkMode ? Color.white.opacity(0.08) : Color(red: 0.93, green: 0.94, blue: 0.96))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(cardBorder, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }

            // Destination
            VStack(alignment: .leading, spacing: 7) {
                Text("ĐÍCH (DESTINATION)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)

                HStack(spacing: 10) {
                    TextField("Chọn nơi lưu ảnh đã lọc...", text: $viewModel.destinationPath)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                        .padding(.horizontal, 12)
                        .frame(height: 38)
                        .background(inputBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(cardBorder, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                            handleFolderDrop(providers: providers) { path in
                                viewModel.destinationPath = path
                            }
                        }

                    Button {
                        viewModel.pickDestinationFolder()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "folder.fill")
                                .font(.system(size: 12, weight: .semibold))
                            Text("CHỌN")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(width: 96, height: 38)
                        .background(accentBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .shadow(color: accentBlue.opacity(0.25), radius: 4, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(20)
        .background(cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(cardBorder, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: Color.black.opacity(viewModel.isDarkMode ? 0.2 : 0.03), radius: 8, y: 2)
    }

    // MARK: - Filter Configuration Card

    private var filterConfigCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Card Header + Mode Switcher
            HStack {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(accentBlue)
                        .frame(width: 3.5, height: 18)
                    Text("Cấu Hình Lọc")
                        .font(.system(size: 15, weight: .bold))
                }

                Spacer()

                // Segmented Control: Lọc Theo Ảnh | Lọc Folder
                HStack(spacing: 4) {
                    modeSegmentButton(mode: .byPhoto, icon: "photo")
                    modeSegmentButton(mode: .byFolder, icon: "folder")
                }
                .padding(3)
                .background(inputBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(cardBorder, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 9))
            }

            // Danh sách mã ảnh
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(viewModel.filterMode == .byPhoto ? "DANH SÁCH MÃ ẢNH" : "DANH SÁCH TÊN FOLDER")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)

                    if viewModel.parsedQueryCount > 0 {
                        Text("\(viewModel.parsedQueryCount) mã")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(accentBlue)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(accentBlue.opacity(0.12))
                            .clipShape(Capsule())
                    }

                    Spacer()

                    Button("Dán") {
                        viewModel.pasteFromClipboard()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(accentBlue)

                    if !viewModel.queryInput.isEmpty {
                        Text("•")
                            .foregroundColor(.secondary)
                            .font(.system(size: 10))
                        Button("Xoá") {
                            viewModel.queryInput = ""
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.red)
                    }
                }

                ZStack(alignment: .topLeading) {
                    TextEditor(text: $viewModel.queryInput)
                        .font(.system(size: 13, design: .monospaced))
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .frame(minHeight: 110, maxHeight: 150)

                    if viewModel.queryInput.isEmpty {
                        Text("Nhập mã ảnh (VD: 6736, 6739 hoặc im_1.jpg, img_2.cr3)...")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary.opacity(0.7))
                            .padding(.horizontal, 13)
                            .padding(.vertical, 12)
                            .allowsHitTesting(false)
                    }
                }
                .background(inputBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(cardBorder, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            // Extensions Picker (shown when filtering by photo)
            if viewModel.filterMode == .byPhoto {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("ĐỊNH DẠNG FILE (EXTENSIONS)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)

                        if !viewModel.selectedExtensions.isEmpty {
                            Text("(\(viewModel.selectedExtensions.count) đã chọn)")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(accentBlue)
                        } else {
                            Text("(Trống = Tất cả)")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary.opacity(0.75))
                        }

                        Spacer()

                        Button("Chọn RAW") {
                            viewModel.selectRawExtensions()
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(accentBlue)

                        Button("Bỏ chọn") {
                            viewModel.clearExtensions()
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(.red)
                        .padding(.leading, 10)
                    }

                    let columns = Array(repeating: GridItem(.flexible(minimum: 46), spacing: 6), count: 11)
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 7) {
                        ForEach(ExtensionCatalog.allExtensions, id: \.self) { ext in
                            extensionChip(ext)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(cardBorder, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: Color.black.opacity(viewModel.isDarkMode ? 0.2 : 0.03), radius: 8, y: 2)
    }

    private func modeSegmentButton(mode: FilterMode, icon: String) -> some View {
        let isActive = viewModel.filterMode == mode
        return Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                viewModel.filterMode = mode
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(mode.rawValue)
                    .font(.system(size: 11.5, weight: .semibold))
            }
            .foregroundColor(isActive ? accentBlue : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isActive ? cardBackground : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 7))
            .shadow(color: isActive ? Color.black.opacity(0.06) : .clear, radius: 3, y: 1)
        }
        .buttonStyle(.plain)
    }

    private func extensionChip(_ ext: String) -> some View {
        let isSelected = viewModel.selectedExtensions.contains(ext)
        return Button {
            viewModel.toggleExtension(ext)
        } label: {
            Text(ext)
                .font(.system(size: 10.5, weight: .bold))
                .foregroundColor(isSelected ? .white : .primary.opacity(0.8))
                .frame(maxWidth: .infinity)
                .frame(height: 27)
                .background(isSelected ? accentBlue : inputBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isSelected ? accentBlue : cardBorder, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Right Column: Status Card

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "terminal")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)
                    .frame(width: 24, height: 24)
                    .background(inputBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 6))

                Text("TRẠNG THÁI:")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)

                Text(viewModel.status.rawValue)
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundColor(statusColor)

                Spacer()
            }

            if viewModel.isBusy {
                if viewModel.progressValue > 0 {
                    ProgressView(value: viewModel.progressValue)
                        .progressViewStyle(.linear)
                        .tint(accentBlue)
                } else {
                    ProgressView()
                        .progressViewStyle(.linear)
                        .tint(accentBlue)
                }
            }

            HStack(spacing: 0) {
                metricBox(title: "THÀNH CÔNG", value: viewModel.successCount, color: Color(red: 0.10, green: 0.68, blue: 0.35))
                metricBox(title: "LỖI", value: viewModel.errorCount, color: Color(red: 0.88, green: 0.22, blue: 0.22))
                metricBox(title: "KHÔNG THẤY", value: viewModel.notFoundCount, color: Color(red: 0.90, green: 0.42, blue: 0.12))
            }
        }
        .padding(16)
        .background(cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(cardBorder, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: Color.black.opacity(viewModel.isDarkMode ? 0.2 : 0.03), radius: 8, y: 2)
    }

    private var statusColor: Color {
        switch viewModel.status {
        case .idle: return .primary
        case .scanning, .copying, .moving: return accentBlue
        case .scanned, .completed: return Color(red: 0.10, green: 0.68, blue: 0.35)
        case .error: return .red
        }
    }

    private func metricBox(title: String, value: Int, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 9.5, weight: .bold))
                .foregroundColor(.secondary)
            Text("\(value)")
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Right Column: Console Output

    private var consoleOutputCard: some View {
        VStack(spacing: 0) {
            // macOS Terminal Title Bar
            HStack(spacing: 6) {
                Circle().fill(Color(red: 1.0, green: 0.37, blue: 0.34)).frame(width: 9, height: 9)
                Circle().fill(Color(red: 1.0, green: 0.74, blue: 0.18)).frame(width: 9, height: 9)
                Circle().fill(Color(red: 0.15, green: 0.79, blue: 0.25)).frame(width: 9, height: 9)

                Text("Console Output")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.7))
                    .padding(.leading, 6)

                Spacer()

                if !viewModel.logs.isEmpty {
                    Button {
                        viewModel.clearLogs()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 10))
                            .foregroundColor(Color.white.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                    .help("Xoá log")
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color(red: 0.11, green: 0.12, blue: 0.15))

            // Log Body
            ZStack {
                Color(red: 0.06, green: 0.065, blue: 0.085)

                if viewModel.logs.isEmpty {
                    Text("Waiting for action...")
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.32))
                } else {
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 4) {
                                ForEach(viewModel.logs) { entry in
                                    HStack(alignment: .top, spacing: 6) {
                                        Text("[\(entry.timestamp)]")
                                            .foregroundColor(Color.white.opacity(0.4))
                                        Text(entry.message)
                                            .foregroundColor(logColor(entry.level))
                                            .textSelection(.enabled)
                                    }
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .id(entry.id)
                                }
                            }
                            .padding(10)
                        }
                        .onChange(of: viewModel.logs.count) { _ in
                            if let lastId = viewModel.logs.last?.id {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                }
            }
            .frame(height: 185)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.black.opacity(0.25), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.14), radius: 8, y: 3)
    }

    private func logColor(_ level: ConsoleLogEntry.LogLevel) -> Color {
        switch level {
        case .info: return Color.white.opacity(0.85)
        case .success: return Color(red: 0.30, green: 0.88, blue: 0.50)
        case .warning: return Color(red: 1.0, green: 0.78, blue: 0.25)
        case .error: return Color(red: 1.0, green: 0.42, blue: 0.42)
        }
    }

    // MARK: - Right Column: Action Buttons

    private var actionButtonsSection: some View {
        VStack(spacing: 8) {
            Button {
                viewModel.startScan()
            } label: {
                HStack(spacing: 8) {
                    if viewModel.isBusy {
                        ProgressView()
                            .controlSize(.small)
                            .tint(.white)
                    } else {
                        Image(systemName: "viewfinder")
                            .font(.system(size: 14, weight: .bold))
                    }
                    Text(viewModel.isBusy ? "ĐANG XỬ LÝ..." : "QUÉT TÌM KIẾM")
                        .font(.system(size: 13, weight: .heavy))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(viewModel.isBusy ? accentBlue.opacity(0.6) : accentBlue)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .shadow(color: accentBlue.opacity(0.32), radius: 8, y: 3)
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isBusy)

            if viewModel.hasScanResults && !viewModel.isBusy {
                Button {
                    viewModel.showResultsSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "checklist")
                            .font(.system(size: 12, weight: .semibold))
                        Text("XEM KẾT QUẢ (\(viewModel.scanSummary.matchedItems.count) MỤC)")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(accentBlue)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(accentBlue.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9)
                            .stroke(accentBlue.opacity(0.35), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                }
                .buttonStyle(.plain)
            }

            if viewModel.status == .completed && !viewModel.destinationPath.isEmpty {
                Button {
                    viewModel.openDestinationInFinder()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "folder.badge.person.crop")
                        Text("Mở thư mục đích trong Finder")
                            .font(.system(size: 11.5, weight: .semibold))
                    }
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 32)
                    .background(cardBackground)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(cardBorder, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Right Column: Tip Card

    private var tipCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("MẸO XỬ LÝ")
                .font(.system(size: 11, weight: .heavy))
                .foregroundColor(.white.opacity(0.9))

            Text("Hệ thống sẽ ")
                .foregroundColor(.white.opacity(0.9))
            + Text("QUÉT")
                .fontWeight(.heavy)
                .foregroundColor(.white)
            + Text(" và tìm kiếm file trước. Bạn có thể xem lại danh sách kết quả rồi mới quyết định Copy hoặc Di chuyển.")
                .foregroundColor(.white.opacity(0.9))
        }
        .font(.system(size: 12))
        .lineSpacing(3)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [tipPurpleStart, tipPurpleEnd],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: tipPurpleStart.opacity(0.28), radius: 8, y: 3)
    }

    // MARK: - Drag & Drop Folder Support

    private func handleFolderDrop(providers: [NSItemProvider], onPath: @escaping (String) -> Void) -> Bool {
        guard let provider = providers.first else { return false }
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue {
                DispatchQueue.main.async {
                    onPath(url.path)
                }
            }
        }
        return true
    }
}
