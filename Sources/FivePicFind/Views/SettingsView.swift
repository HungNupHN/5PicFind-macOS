import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: MainViewModel
    let cardBackground: Color
    let cardBorder: Color
    let accentBlue: Color

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Cài Đặt")
                        .font(.system(size: 24, weight: .heavy))
                    Text("Tuỳ chỉnh cách tìm kiếm và xử lý file trên macOS")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                VStack(alignment: .leading, spacing: 18) {
                    // Match Strategy
                    VStack(alignment: .leading, spacing: 6) {
                        Text("CHẾ ĐỘ KHỚP TÊN FILE")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)

                        Picker("", selection: $viewModel.settings.matchStrategy) {
                            ForEach(MatchStrategy.allCases) { strategy in
                                Text(strategy.rawValue).tag(strategy)
                            }
                        }
                        .pickerStyle(.radioGroup)
                        .labelsHidden()
                    }

                    Divider()

                    // Toggles
                    Toggle(isOn: $viewModel.settings.ignoreInputExtension) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Bỏ qua đuôi file trong danh sách khách gửi")
                                .font(.system(size: 13, weight: .semibold))
                            Text("VD: Khách gửi IMG_01.JPG nhưng bạn chọn lọc file CR3/ARW/NEF thì app vẫn tự động tìm đúng file RAW tương ứng.")
                                .font(.system(size: 11.5))
                                .foregroundColor(.secondary)
                        }
                    }

                    Toggle(isOn: $viewModel.settings.includeSubfolders) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Quét cả thư mục con trong Nguồn")
                                .font(.system(size: 13, weight: .semibold))
                            Text("Tìm ảnh ở tất cả các thư mục con bên trong thư mục gốc.")
                                .font(.system(size: 11.5))
                                .foregroundColor(.secondary)
                        }
                    }

                    Toggle(isOn: $viewModel.settings.preserveFolderStructure) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Giữ nguyên cấu trúc thư mục con khi Copy/Di chuyển")
                                .font(.system(size: 13, weight: .semibold))
                            Text("Tắt để gom toàn bộ ảnh đã chọn vào thẳng thư mục đích cho dễ kéo vào Lightroom / Capture One.")
                                .font(.system(size: 11.5))
                                .foregroundColor(.secondary)
                        }
                    }

                    Divider()

                    // Conflict Resolution
                    VStack(alignment: .leading, spacing: 6) {
                        Text("XỬ LÝ KHI TRÙNG TÊN FILE Ở THƯ MỤC ĐÍCH")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)

                        Picker("", selection: $viewModel.settings.conflictResolution) {
                            ForEach(ConflictResolution.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(.radioGroup)
                        .labelsHidden()
                    }
                }
                .padding(22)
                .background(cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(cardBorder, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .frame(maxWidth: 700)
            }
            .padding(.horizontal, 26)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
