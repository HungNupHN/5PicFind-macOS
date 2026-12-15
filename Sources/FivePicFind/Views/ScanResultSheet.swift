import SwiftUI

struct ScanResultSheet: View {
    @ObservedObject var viewModel: MainViewModel
    let accentBlue: Color
    @State private var selectedTab: Int = 0
    @Environment(\.dismiss) private var dismiss

    private var selectedCount: Int {
        viewModel.scanSummary.matchedItems.filter(\.isSelected).count
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Kết Quả Quét")
                        .font(.system(size: 18, weight: .bold))
                    Text("Tìm thấy \(viewModel.scanSummary.matchedItems.count) mục (\(viewModel.scanSummary.formattedSelectedSize)) • Không thấy: \(viewModel.scanSummary.missingQueries.count)")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(18)

            Divider()

            // Tabs
            HStack(spacing: 12) {
                tabButton(title: "Tìm thấy (\(viewModel.scanSummary.matchedItems.count))", index: 0)
                tabButton(title: "Không tìm thấy (\(viewModel.scanSummary.missingQueries.count))", index: 1)

                Spacer()

                if selectedTab == 0 && !viewModel.scanSummary.matchedItems.isEmpty {
                    Button("Chọn tất cả") {
                        viewModel.toggleAllScanItems(true)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(accentBlue)

                    Button("Bỏ chọn") {
                        viewModel.toggleAllScanItems(false)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(.red)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)

            Divider()

            // Content List
            if selectedTab == 0 {
                if viewModel.scanSummary.matchedItems.isEmpty {
                    emptyStateView(icon: "doc.text.magnifyingglass", text: "Không tìm thấy file nào khớp với danh sách mã ảnh.")
                } else {
                    List {
                        ForEach($viewModel.scanSummary.matchedItems) { $item in
                            HStack(spacing: 10) {
                                Toggle("", isOn: $item.isSelected)
                                    .toggleStyle(.checkbox)
                                    .labelsHidden()

                                Image(systemName: item.isDirectory ? "folder.fill" : "photo")
                                    .foregroundColor(item.isDirectory ? .orange : accentBlue)
                                    .frame(width: 18)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.fileName)
                                        .font(.system(size: 13, weight: .semibold))
                                    Text(item.relativePath)
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }

                                Spacer()

                                Text("Mã: \(item.matchedQuery)")
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(Color.secondary.opacity(0.12))
                                    .clipShape(Capsule())

                                Text(item.formattedSize)
                                    .font(.system(size: 11.5, design: .monospaced))
                                    .foregroundColor(.secondary)
                                    .frame(width: 72, alignment: .trailing)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                    .listStyle(.inset)
                }
            } else {
                if viewModel.scanSummary.missingQueries.isEmpty {
                    emptyStateView(icon: "checkmark.seal.fill", text: "Tuyệt vời! Tất cả mã ảnh đều được tìm thấy.")
                } else {
                    List {
                        ForEach(viewModel.scanSummary.missingQueries, id: \.self) { missing in
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.orange)
                                Text(missing)
                                    .font(.system(size: 13, design: .monospaced))
                                    .textSelection(.enabled)
                                Spacer()
                            }
                        }
                    }
                    .listStyle(.inset)
                }
            }

            Divider()

            // Footer Actions
            HStack(spacing: 10) {
                if viewModel.destinationPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundColor(.orange)
                        Text("Chưa chọn thư mục ĐÍCH!")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.orange)
                        Button("Chọn ngay") {
                            viewModel.pickDestinationFolder()
                        }
                        .font(.system(size: 12, weight: .bold))
                    }
                } else {
                    Text("Đích: \(viewModel.destinationPath)")
                        .font(.system(size: 11.5))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer()

                Button("Đóng") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button {
                    viewModel.executeTransfer(action: .move)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.right.doc.on.clipboard")
                        Text("Di chuyển (\(selectedCount))")
                    }
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .disabled(selectedCount == 0 || viewModel.destinationPath.isEmpty)

                Button {
                    viewModel.executeTransfer(action: .copy)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "doc.on.doc.fill")
                        Text("Copy (\(selectedCount))")
                    }
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(accentBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .disabled(selectedCount == 0 || viewModel.destinationPath.isEmpty)
            }
            .padding(16)
        }
        .frame(width: 720, height: 520)
    }

    private func tabButton(title: String, index: Int) -> some View {
        let active = selectedTab == index
        return Button {
            selectedTab = index
        } label: {
            Text(title)
                .font(.system(size: 12.5, weight: active ? .bold : .medium))
                .foregroundColor(active ? accentBlue : .secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(active ? accentBlue.opacity(0.12) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 7))
        }
        .buttonStyle(.plain)
    }

    private func emptyStateView(icon: String, text: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 36))
                .foregroundColor(.secondary.opacity(0.6))
            Text(text)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
