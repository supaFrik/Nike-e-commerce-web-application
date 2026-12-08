# Feature Specification: Category Product Management (Quản lý Sản phẩm theo Danh mục)

## 1. Overview & User Value
- **Mục tiêu:** Cung cấp khả năng trực quan cho quản trị viên xem, thêm và gỡ/chuyển sản phẩm thuộc về một danh mục cụ thể ngay từ trang Quản lý Danh mục (`/admin/category/list`).
- **Giá trị người dùng:**
  - **PM:** Tối ưu hóa phân loại catalog, phát hiện nhanh các danh mục bị rỗng hoặc danh mục quá nhiều sản phẩm, tăng tính linh hoạt khi tái cơ cấu bộ sưu tập Nike.
  - **Dev/Operations:** Đảm bảo toàn vẹn dữ liệu (ràng buộc `category_id NOT NULL`), tránh tình trạng sản phẩm mồ côi (orphaned products) bằng luồng chuyển tiếp danh mục (reassignment) an toàn.

## 2. Functional Requirements (EARS Format)
- **FR-01 (Ubiquitous):** Hệ thống sẽ luôn hiển thị số lượng sản phẩm liên kết (`productCount`) của từng danh mục trên bảng danh mục.
- **FR-02 (Event-driven):** Khi người quản trị nhấp vào số lượng sản phẩm hoặc nút "Xem sản phẩm" của một danh mục, hệ thống sẽ mở **Category Product Inspector Sheet** (`max-w-2xl`) trượt từ bên phải hiển thị danh sách các sản phẩm đang thuộc danh mục đó.
- **FR-03 (State-driven):** Khi Category Product Inspector Sheet đang mở, hệ thống sẽ hiển thị mã SKU, ảnh thumbnail, tên sản phẩm, giá bán, tồn kho và nút thao tác "Chuyển danh mục" cho từng sản phẩm.
- **FR-04 (Event-driven):** Khi người quản trị nhấp "Chuyển danh mục" trên một sản phẩm, hệ thống sẽ hiển thị **Reassign Category Dialog** yêu cầu chọn danh mục mới từ danh sách các danh mục còn lại.
- **FR-05 (Event-driven):** Khi người quản trị xác nhận chuyển danh mục, hệ thống sẽ cập nhật `category_id` của sản phẩm đó sang danh mục mới, cập nhật lại số lượng sản phẩm của cả 2 danh mục liên quan và thông báo thành công qua Toast.
- **FR-06 (Event-driven):** Khi người quản trị nhấp "+ Gán sản phẩm vào danh mục", hệ thống sẽ hiển thị **Assign Products Dialog** cho phép tìm kiếm và chọn các sản phẩm từ các danh mục khác để chuyển sang danh mục hiện tại.
- **FR-07 (Optional feature):** Khi người quản trị nhấp "Mở trong Kho sản phẩm ↗", hệ thống sẽ chuyển hướng sang `/admin/product/list?category={id}` với bộ lọc danh mục đã được kích hoạt sẵn.

## 3. Non-functional Requirements
- **NFR-01 (Data Integrity):** Cột `category_id` trong bảng `product` là `NOT NULL`. Tuyệt đối không cho phép gỡ sản phẩm mà không gán vào một danh mục hợp lệ khác.
- **NFR-02 (Performance):** Truy vấn danh sách sản phẩm theo danh mục (`GET /admin/api/categories/{id}/products`) phải phản hồi dưới 200ms.
- **NFR-03 (UX Responsiveness):** Sheet và Dialog phải tuân thủ chuẩn Shadcn UI (`ring-1 ring-foreground/10`, backdrop scrim, khóa cuộn trang nền và hỗ trợ phím `Escape`).

## 4. Acceptance Criteria (Given / When / Then)
- **AC-01 (Xem danh sách sản phẩm trong danh mục):**
  - **Given** người quản trị đang ở trang `/admin/category/list`,
  - **When** nhấp vào nút "62 sản phẩm" của danh mục "Women",
  - **Then** Sheet bên phải trượt mở hiển thị đúng danh sách 62 sản phẩm của danh mục "Women" kèm ảnh và giá.
- **AC-02 (Chuyển sản phẩm sang danh mục khác):**
  - **Given** Sheet danh mục "Women" đang mở,
  - **When** người quản trị bấm "Chuyển danh mục" cho sản phẩm "Nike Air Force 1", chọn danh mục đích "Unisex" và bấm "Xác nhận",
  - **Then** sản phẩm được chuyển sang "Unisex", biến mất khỏi danh sách của "Women", và số đếm của "Women" giảm 1, số đếm của "Unisex" tăng 1.
- **AC-03 (Gán sản phẩm từ danh mục khác):**
  - **Given** người quản trị đang mở Sheet danh mục "Men",
  - **When** nhấp "+ Gán sản phẩm vào danh mục", tìm kiếm "Pegasus 40", tích chọn và lưu,
  - **Then** sản phẩm được cập nhật `category_id` sang "Men" và hiển thị ngay lập tức trong bảng.

## 5. Error Handling
| Mã lỗi / Tình huống | Nguyên nhân | Hành vi xử lý của hệ thống |
|---|---|---|
| `CATEGORY_NOT_FOUND` | ID danh mục không tồn tại | Trả về HTTP 404, hiển thị Toast lỗi "Không tìm thấy danh mục được yêu cầu". |
| `PRODUCT_NOT_FOUND` | Sản phẩm cần chuyển không tồn tại | Trả về HTTP 404, thông báo "Sản phẩm không tồn tại". |
| `SAME_CATEGORY_REASSIGN` | Chọn danh mục đích trùng danh mục hiện tại | Hiển thị cảnh báo inline "Sản phẩm đã thuộc danh mục này rồi". |
| `EMPTY_PRODUCT_SELECTION` | Bấm lưu gán sản phẩm nhưng chưa tích chọn sản phẩm nào | Hiển thị Toast cảnh báo "Vui lòng chọn ít nhất một sản phẩm". |

## 6. Implementation Checklist
- [ ] Tạo endpoint REST `GET /admin/api/categories/{id}/products` trả về danh sách sản phẩm theo danh mục.
- [ ] Tạo endpoint REST `PUT /admin/api/categories/{targetId}/assign-products` nhận mảng `productIds`.
- [ ] Bổ sung Sheet `<aside class="av2-drawer" id="categoryProductsDrawer">` trên `/admin/category/list`.
- [ ] Bổ sung Dialog `<div class="av2-modal-backdrop" id="reassignCategoryDialog">` chọn danh mục đích.
- [ ] Viết JS controller trong `categories.js` để kết nối API và cập nhật DOM theo thời gian thực.
