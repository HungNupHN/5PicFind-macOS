# 5PicFind for macOS

Phiên bản **native macOS (SwiftUI)** siêu nhẹ của app lọc ảnh studio **5PicFind** — không cần Electron, dung lượng chỉ khoảng **~2–3 MB**, mở tức thì, tốn rất ít RAM.

## Tính năng chính
- **Giao diện y hệt bản Windows**: Có đủ thanh sidebar (Sáng/Tối, Lọc ảnh, Cài đặt), chọn thư mục Nguồn / Đích (hỗ trợ kéo-thả folder trực tiếp), `Cấu Hình Lọc`, `Trạng Thái`, `Console Output`, và `Mẹo Xử Lý`.
- **Nhập danh sách mã ảnh linh hoạt**: Hỗ trợ phân tách bằng dấu phẩy `,`, xuống dòng, chấm phẩy `;` (VD: `im_1.jpg, img_2.cr3, 6736, 6739`).
- **Tự động nhận diện thông minh cho Studio**: Nếu khách chọn từ file `.JPG` (VD: `IMG_6736.JPG`) nhưng bạn chỉ chọn lọc định dạng RAW (`CR3`, `ARW`, `NEF`...), app tự bỏ qua đuôi `.JPG` ở đầu vào và tìm đúng file RAW gốc tương ứng.
- **Đủ 36 định dạng file** (24 định dạng RAW + JPG/PNG/HEIC/TIFF/MP4/MOV/PDF/ZIP/RAR) kèm nút nhanh **Chọn RAW** và **Bỏ chọn**.
- **2 chế độ**: `Lọc Theo Ảnh` và `Lọc Folder`.
- **Quy trình an toàn 2 bước**: Nhấn **QUÉT TÌM KIẾM** trước → Xem lại danh sách file tìm thấy & danh sách mã không tìm thấy → Chọn **Copy** hoặc **Di chuyển**.

---

## Cách build thành file `5PicFind.app` trên máy Mac

Yêu cầu: macOS 13 (Ventura) trở lên. Không cần cài full Xcode, chỉ cần Command Line Tools (`xcode-select --install`).

1. Copy thư mục `5PicFind-macOS` sang máy Mac.
2. Mở **Terminal** tại thư mục đó và chạy:
   ```bash
   chmod +x build_app.sh
   ./build_app.sh
   ```
3. Sau vài giây, file app sẽ nằm tại `dist/5PicFind.app`.
4. Kéo `dist/5PicFind.app` vào thư mục **Applications** để dùng như mọi app macOS khác!

### Hoặc build tự động trên GitHub (không cần cài gì trên Mac)
Push thư mục này lên một repo GitHub → vào tab **Actions** → chạy workflow **Build 5PicFind macOS App** → tải file `5PicFind-macOS-Universal.zip` (chạy được trên cả chip Apple Silicon M1/M2/M3/M4 và Intel).
