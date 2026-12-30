# Việc còn lại — hoàn thiện cuối dự án

Ghi chú ngày 28/12/2026, rà theo code hiện tại (nhánh `redesign-ui`). Mục đích: gom
những gì **chưa làm hoặc làm dở** để cuối dự án cùng hoàn thiện. Phần đã xong
không liệt kê lại, trừ khi còn điều kiện kèm theo.

Ký hiệu độ ưu tiên: **P1** nên làm trước khi ra bản thử · **P2** nên có ở bản chính
thức · **P3** làm sau cũng được.

> Quy ước chung: mọi thứ dưới đây "đã xong" đều mới được kiểm bằng dữ liệu giả
> (test + ảnh render). **Chưa chạy với máy chủ thật** và **chưa thử trên điện thoại
> thật** trừ khi có ghi khác. Việc chạy thật này là mục P1 số 1 ở phần 3.

---

## 1. Lá số Tử Vi

### 1.1 Chức năng chưa làm
| # | Việc | Ưu tiên | Ghi chú |
|---|---|---|---|
| 1 | **Nghe đọc luận giải** (nút loa ở thanh công cụ bài đọc) | P2 | Hiện báo "sắp có". Chưa thấy API đọc giọng cho luận giải Tử Vi (chỉ Giấc Mơ và Chỉ Tay có `tts`). Cần hỏi backend trước. |
| 2 | **Đổi góc diễn đạt** (nút ở cuối bài đọc) | P3 | Hiện báo "sắp có". Chưa có API tương ứng. Cần hỏi backend. |
| 3 | **Xuất PDF / chia sẻ ảnh lá số** | P2 | Chưa có nút hay luồng nào. Hai API `monetization/pdf-backgrounds` (xem nền) và `.../{id}/unlock` (mở nền) chưa dùng. Báo cáo cũ ghi PDF "bị loại khỏi luồng Mobile"; cần chốt lại với chủ dự án có muốn khôi phục không. `share_plus` đã có sẵn trong `pubspec.yaml`. |
| 4 | **Tìm kiếm luận giải** (`POST /luan/search`) | P3 | Chưa có API call, chưa có màn tìm kiếm. |
| 5 | **Tổ hợp sao ở chi tiết cung** (`POST /luan/to-hop`) | P3 | Chưa dùng. Cần xem dữ liệu có khác `luan/cung` và `luan/tam-phuong` không rồi mới thêm vào bảng Soi cung. |
| 6 | Tô nền **tam hợp / xung chiếu** khi chạm cung lần 1, chạm lần 2 mới mở bảng (spec TV-02) | P3 | Hiện chạm 1 lần là mở bảng luôn. |
| 7 | **Sửa lá số đã lưu** | P3 | Không thấy API cập nhật lá số; muốn đổi thì phải lập lại. Chỉ cần nếu sản phẩm đòi hỏi. |
| 8 | **Ghi nhận câu hỏi** (`POST /auth/record-question/`) | — | Cố ý không gọi: `/ai/chat/` đã tự ghi lượt dùng. Chỉ làm nếu backend yêu cầu. |

### 1.2 Giao diện còn theo kiểu cũ (chưa làm lại theo v15)
- Màn **kết quả lá số / Thiên Bàn** (`chart_result_page.dart`, `chart_palace_board.dart`, `chart_result_actions.dart`) và dải tổng quan tinh bàn.
- Màn **Lá số của tôi** (`my_charts_page.dart`) và **thẻ lá số đã lưu** (`saved_chart_card.dart`).
- Các **hộp thoại kiểu cũ** (`MysticNotificationDialog`): hỏi nạp Xu khi lập lá số (`horoscope_page.dart`), hỏi lưu lá số khi mở khóa (`interpretation_actions.dart`), xác nhận lưu có tốn Xu (`chart_save_guard.dart`).
- Dải **"Xem chỉ tay của …"** mới thêm đang theo kiểu cũ cho hợp màn hiện tại; khi màn lá số làm lại theo v15 thì đổi vẻ ngoài, giữ nguyên chức năng (`palm_chart_strip.dart`).
- Còn sót ở hồ sơ: chọn ảnh đại diện và cắt ảnh (`avatar_picker_sheet.dart`) vẫn giao diện tối cũ.

### 1.3 Làm dở / chưa kiểm chứng
- Mở lá số đã lưu mà `GET /charts/{id}/` lỗi thì app lấy `chart_data` từ danh sách `my-charts` làm dự phòng; **chưa biết nguyên nhân lỗi thật**.
- Tháng **nhuận** được quy sang dương lịch khi gửi `/chart/generate` (API không có cờ nhuận). Cần xác nhận cách này đúng với backend.
- `viewYear` (Năm xem Lưu Niên) không gửi lên máy chủ, chỉ dùng để chọn năm hạn hiển thị ở app.
- Chat AI vẫn gửi cả `chartData` vì chưa xác nhận máy chủ tự nạp theo `chartId`. Mic của chat là "sắp có" (chưa có API giọng nói). Chat liên trụ (AI-01) chưa làm vì API không hỗ trợ.
- Nhập mã giảm giá khi mở khóa luận giải chỉ nhập tay, chưa có danh sách "Túi Gấm" (`GET /monetization/vouchers/` hay `billing/coin-vouchers`).
- Mở khóa luận giải bằng Xu (đơn lẻ và bundle) **chưa gọi thật lần nào**.
- Nút Aa (chế độ đọc, cỡ chữ) ở bài đọc phụ thuộc hai mục "Sắp có" trong Cài Đặt.
- Chưa có test hợp đồng (contract test) cho 35 mục, mở khóa và `/tuvi/read` (đây là luồng có tiền).

---

## 2. Chỉ Tay (Tuệ Chỉ)

### 2.1 Chức năng chưa làm
| # | Việc | Ưu tiên | Ghi chú |
|---|---|---|---|
| 1 | **Thẻ Bùa (TC-07)** + **Xuất PDF** | P1/P2 | Nút "PDF / Thẻ" ở màn kết quả hiện báo "sắp có"; cờ `palmPdfAvailable=false`. Chưa có mẫu thiết kế Thẻ Bùa. `share_plus` đã có; dựng ảnh thẻ có thể dùng `RepaintBoundary`, không cần thêm thư viện. API `export-pdf` chưa dùng. |
| 2 | **Chia sẻ giọng đọc để mở khóa** | P2 | Nút ở màn Nghe AI hiện báo "sắp có". API `audio-share-start`, `audio-share-visit`, `audio-share-unlock` chưa dùng. |
| 3 | **Nghe nền** (tắt màn hình, sang app khác vẫn nghe, có điều khiển ở màn khóa) | P2 | Hiện chỉ tạm dừng khi app xuống nền. Cần thư viện `audio_service` (xin phép trước khi thêm). |
| 4 | **Thanh toán bằng tiền (VietQR)** | P2 (nếu bán bằng tiền) | Hiện chỉ mở khóa bằng Xu. API chưa dùng: `create-unlock-order`, `orders/{code}/status`, `validate-coupon`, `coupons/available`, `qr-png`. Cần chốt có bán bằng tiền thật không. |
| 5 | **Xem chỉ tay từ lá số** — làm xong dải; còn lại | P3 | Dải đã có ở màn lá số và thẻ lá số đã lưu. Chưa test luồng khách chưa đăng nhập bấm dải. |
| 6 | Các API phụ chưa dùng | P3 | `coin-wallet` (số dư Xu, hiện lấy chỗ khác), `scans/latest` (lần quét gần nhất cho trang chủ), `public-catalog-coupons`. |
| 7 | Kết quả mới nhất của Chỉ Tay ngay trên trang chủ | P3 | Chưa có. |

Không cần làm trên app: `vault-stats`, webhooks, `media`, `tts/stream`, `audio-share-meta`, `og`.

### 2.2 Nốt ruồi (đề xuất đã nêu, chờ quyết)
- Thêm chọn **tay thuận** (`dominant_hand`, server mặc định tay phải).
- Nâng giới hạn từ **5 lên 8 nốt** (server cho phép 8).
- Rút gọn dòng gợi ý "CHẠM LÊN ẢNH ĐỂ ĐẶT NỐT RUỒI · TỐI ĐA 5", đang xuống dòng ở màn 320 px.
- Chưa dùng `manual_region_id` và trường `color` cũ.

### 2.3 Hiệu năng / dọn code (từ đợt rà soát)
- Màn kết quả: `_Content` theo dõi chủ đề (theme) nên đổi tab dựng lại cả trang → tách ra để chỉ phần cần đổi mới dựng lại. (`palm_result_page.dart`)
- `palmResultUiProvider` dùng chung cho mọi lần quét, nên là `family` theo `scanId`.
- Chưa có **lưu đệm ảnh / âm thanh trên đĩa**; mở lại thì tải lại.
- Vài chỗ nhỏ: `ShaderMask`, bấm tạm dừng bị bỏ qua khi đang tải.
- **File dài hơn 300 dòng** cần tách: `palm_audio_provider.dart` (~600), `palm_chapter_card.dart` (364), `palm_result_page.dart` (360), `palm_scan_page.dart` (~340), `palm_repository.dart` (326), `palm_reading.dart` (321), `palm_mole.dart` (319), `palm_unlock_provider.dart` (317).

### 2.4 Chưa kiểm chứng với máy chủ thật
- Lời báo lỗi thật khi nhập sai mã ưu đãi; giá trị `discount_type`, `applicable_to`; mã từ `coin-vouchers` có dùng được ở `coin-quote` không (danh sách công khai hiện trả rỗng).
- Giọng đọc khi bài dài nhiều đoạn; độ trễ thật; hình dạng `mole_analysis` thật; `auspicious_tier` mẫu.
- Luồng mở khóa bằng Xu từ đầu đến cuối (**không bao giờ gọi `coin-checkout` bằng tài khoản thật khi thử**; dùng tài khoản thử, số Xu nhỏ).

### 2.5 Khác
- Hỗ trợ đọc màn hình (accessibility) mới làm sơ, chưa rà kỹ cả luồng.
- Thẻ lá số đã lưu và dải "Xem chỉ tay" đã đi cùng nhau, nhưng người xem được **nhớ lại** sau khi đưa từ lá số sang (xem ở thẻ người xem, bấm "Đổi" để về hồ sơ của mình).

---

## 3. Việc chung (ưu tiên cao)

1. **P1 — Chạy thật trên điện thoại với máy chủ thật** cho cả Lá số và Chỉ Tay. Gần như mọi mục "chưa kiểm chứng" ở trên chỉ giải quyết được bằng cách này.
2. **P1 — Máy chủ chập chờn:** ngày 28/12/2026 trang `tuvicuatoi.com` trả 502 lúc có lúc không, và có lần trả lỗi Cloudflare **1033** (đường hầm tới máy chủ gốc không kết nối được). App cần hiện lỗi mạng rõ ràng; bên backend cần kiểm tra.
3. **P2 — Nhãn nút bị cắt ở máy hẹp:** nút trang chủ "Thu âm giấc mơ" đã đổi thành "Ghi giấc mơ". Các nhãn khác của thẻ Hero ("Lắc 3 đồng xu", "Hỏi AI nhanh") và nhiều nút khác **chưa có lớp tự co chữ**; nên rà các nút nửa chiều rộng trên máy 360 dp với cỡ chữ lớn (đã gặp trên Joy4).
4. **P2 — Commit:** mọi thứ làm sau commit `bc6007e` **chưa commit** (So Sánh 2 Tay, Nghe AI/TTS, Nốt ruồi, mã ưu đãi, dọn ảnh sinh trắc, tạm dừng âm thanh khi xuống nền, hỏi xác nhận Nốt ruồi, dải "Xem chỉ tay" từ lá số, chỉnh giao diện). Build lại hẳn app (không hot reload) vì có `just_audio`.
5. **P3 — Tài liệu cũ:** `API_AUDIT_REPORT.md` đã lỗi thời một phần (vd. `monetization/feature-costs` nay đã dùng). Cần cập nhật hoặc bỏ khi chốt dự án.

---

## 4. Ngoài hai phần trên (thấy khi rà, để không quên)

Các chỗ đang báo **"sắp có / sắp ra mắt"** trong app:
- **Giấc Mơ**: ghi giấc mơ (trang chủ, thẻ Hero, màn Vận hạn), toàn bộ API `/v1/dream/*` (giải mã, nhật ký, chat, tts, thống kê) **chưa dùng**.
- **Phong Thủy** (Đo nhà): chưa có màn; lọc ở Kho Lưu Trữ báo "sắp ra mắt".
- **Kinh Dịch**: đã làm xong K0–K7 (xem `docs/ke-hoach-kinh-dich.md`). Còn lại, **chỉ có thể làm khi chạy thật**: thử với máy chủ và tài khoản thật (`entitlement`, `readings`, `interpret` 250 Xu, `purchase-pack5` 1.000 Xu — mới kiểm bằng bộ giả và mẫu thật của API công khai), đo độ mượt trên Joy 4 (mới rà bằng đọc mã, và đo trước / sau trên máy ảo ngày 29/12/2026: đã sửa đồng xu, hoa rơi, lưới 64 quẻ, vòng chờ AI, xem mục cuối `docs/ke-hoach-kinh-dich.md`), xác nhận lĩnh vực (`domain`) đổi lời luận giải ra sao. Chưa làm: hai thẻ liên kết cuối trang KD-02 / KD-04, tiêu đề "Sổ Quẻ & Ứng Nghiệm" + thống kê (máy chủ chưa có dữ liệu ứng nghiệm), nhãn "Thượng Cát / Trung Bình".
- **Trung tâm thông báo** (đầu trang chủ và Ví & Tôi): chưa có màn danh sách (API `/v1/notifications` có).
- **Túi Gấm Ưu Đãi** (Ví & Tôi, chân trang gói Xu); **Tiện ích màn hình chính** (widget).
- **Cài Đặt**: nhạc nền thiền, thông báo Giờ Hoàng Đạo (cần thông báo đẩy), chế độ đọc Giấy Dó / giấy ngà; cỡ chữ.
- **Khóa sinh trắc** (FaceID / vân tay) ở Mật khẩu & Bảo mật (cần `local_auth`).
- **Xem video nhận Xu** (cần SDK quảng cáo); mã QR mời chỉ chứa mã mời, chưa có deep link.
- API `/v1/analytics/journey` (thu hành trình ẩn danh) chưa dùng.
