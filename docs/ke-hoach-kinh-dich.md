# Kế hoạch làm phần Kinh Dịch

Soạn ngày 28/12/2026 từ: đặc tả `KD-01…KD-05`, `BS-04`, `BS-06` trong bộ thiết kế v15,
6 ảnh thiết kế, mô tả API (`/api/schema/?format=json`) và 2 lần gọi thử API công khai
(`cast`, `hexagrams`, dữ liệu mẫu cố định, không có thông tin cá nhân).

**Mục tiêu:** người dùng gieo một quẻ, đọc lá quẻ đầy đủ, mua luận giải AI nếu muốn, lưu vào sổ
và xem lại; có thư viện 64 quẻ để tra cứu. Làm theo đúng nếp đã dùng cho Chỉ Tay:
từng mốc nhỏ, mỗi mốc có test, ảnh xem trước và báo cáo bằng tiếng Việt.

---

## 1. Phạm vi

### Trong phạm vi
| Màn | Nội dung | Mốc |
|---|---|---|
| **KD-01** Phòng gieo quẻ | Câu hỏi, 3 đồng xu, Mai Hoa (giờ / số), cỏ thi, bảng 6 hào đang lập | K2, K6 |
| **KD-02** Lá quẻ & luận giải | Quẻ Bản → Biến, Nạp Giáp 6 hào, Chu Hy, luận giải AI có phí, lưu sổ | K3 |
| **KD-03** Thư viện 64 quẻ | Tìm kiếm, lọc 8 cung, lưới 2 cột ↔ ma trận 8×8 | K4 |
| **KD-04** Chi tiết quẻ | 6 hào bật/tắt hào động, Kinh Văn, Nạp Giáp tĩnh | K4 |
| **KD-05** Sổ quẻ | Danh sách đã lưu, lọc, xem lại, xóa | K5 |
| **BS-04** Xác nhận mở khóa | Giá, số dư, combo 5 lượt | K3 (dùng lại hộp xác nhận chung) |
| **BS-06** Chia sẻ | Xuất ảnh lá quẻ | K6 |
| Nối vào app | Ô Kinh Dịch + nút "Gieo quẻ" ở trang chủ, bộ lọc "Sổ Quẻ" ở Kho Lưu Trữ, hồ sơ Sổ Mệnh | K1, K5 |

### Cố ý chưa làm ở bản đầu (chờ quyết định, xem mục 6)
- **Ứng nghiệm** (đánh dấu "đã ứng / chờ ứng", thống kê 89%): API không có trường lưu.
- **Nhãn "Thượng Cát / Trung Bình"** trên thẻ quẻ: danh sách 64 quẻ không có.
- **"Độ rõ câu hỏi: 92%"**: không có nguồn dữ liệu, tránh làm số giả.
- Chat AI đính kèm quẻ (AI-01 liên trụ): API chat chưa hỗ trợ.

---

## 2. API sử dụng

Cùng hệ với Lá số (`/api/...`), **dùng phiên đăng nhập hiện có**, không cần JWT `v1` như Chỉ Tay.

| API | Đăng nhập | Dùng ở | Ghi chú |
|---|---|---|---|
| `POST /kinh-dich/cast` | Không | KD-01, KD-04 | Trả ~27 KB: lịch (Tứ Trụ, tiết khí, Tuần Không), bảng Lục Hào, Hỗ/Biến/Thác/Tông, Chu Hy, nội dung 3 quẻ. **Đã gọi thử, hình dạng xác nhận.** |
| `GET /kinh-dich/hexagrams` | Không | KD-03 | 64 quẻ, ~36 KB. Có `bits`, `upperTrigram`, `lowerTrigram`, `palace.palaceName`. |
| `GET /kinh-dich/hexagrams/{id}` | Không | KD-04 | Có `guaci`, `tuanci`, `daxiang`, 6 `lines`, `staticNapGiap`, `relatedIds`. |
| `GET /kinh-dich/entitlement/` | Có | KD-02, BS-04 | Giá lượt (250 Xu), combo (1.000 Xu), lượt miễn phí còn lại, `nextChargeSource`. |
| `POST /kinh-dich/interpret/` | Có | KD-02 | **Trừ Xu thật.** Cần `question` (3–500), `domain` (hoặc `auto`), `gender` tùy chọn, và tham số quẻ. Máy chủ tự hoàn Xu khi lỗi (`refunded: true`). |
| `POST /kinh-dich/purchase-pack5/` | Có | BS-04 | **Trừ 1.000 Xu thật.** |
| `GET, POST /kinh-dich/readings/` | Có | KD-02, KD-05 | Danh sách (lọc `domain`, `method`, `q`, phân trang) và lưu / cập nhật. Tối đa 250 KB mỗi lần lưu. |
| `GET /kinh-dich/readings/{id}/` | Có | KD-05 | Xem lại quẻ đã lưu (có `readingPayload`, `interpretation`). |
| `DELETE /kinh-dich/readings/{id}/` | Có | KD-05 | Có bản `POST .../delete/` dự phòng cho proxy. |

Không dùng: `auth/spend-coins` (trùng việc với `interpret`, dễ trừ Xu hai lần), `auth/record-question`.

### Quy tắc an toàn khi làm và thử (giữ nguyên như Chỉ Tay)
- **Không bao giờ gọi `interpret` hoặc `purchase-pack5` bằng tài khoản thật** từ máy tôi. Chỉ dùng bộ giả (fake) trong test.
- Chỉ gọi thật 2 API công khai (`cast`, `hexagrams*`) với dữ liệu mẫu cố định.
- Câu hỏi của người dùng có thể mang thông tin riêng: **không ghi log câu hỏi**, không đưa vào số liệu phân tích.
- Không xin mật khẩu, không dán token vào nơi nào.

---

## 3. Kiến trúc và cấu trúc thư mục

Theo quy ước chung: file dưới ~300 dòng, widget trong `widgets/`, logic thuần trong `domain/`,
trạng thái trong `state/`, provider trong `providers/`, Riverpod 3, chữ qua `HeritageText`.

```
lib/features/kinh_dich/
  data/        kinh_dich_repository.dart        (Dio, ánh xạ lỗi, huỷ được)
               hexagram_cache.dart               (lưu 64 quẻ trên máy, có hạn dùng)
  domain/      kd_hexagram.dart                  (quẻ + bits, tra theo bits)
               kd_cast.dart                      (kết quả lập quẻ: lịch, bảng Lục Hào, Chu Hy)
               kd_coin_toss.dart                 (tung đồng xu thuần, inject Random)
               kd_yarrow.dart                    (xác suất cỏ thi 6/7/8/9, thuần)
               kd_trigram.dart                   (8 quái, ma trận 8×8, 8 cung)
               kd_entitlement.dart  kd_reading.dart  kd_error.dart
  state/       kd_cast_state.dart  kd_result_state.dart  kd_library_state.dart  kd_journal_state.dart
  presentation/
    pages/     kd_hub_page.dart (3 tab: Gieo quẻ · 64 quẻ · Sổ quẻ)
               kd_result_page.dart  kd_hexagram_page.dart
    providers/ kd_cast_provider  kd_unlock_provider  kd_library_provider  kd_journal_provider
    widgets/   cast/ result/ library/ journal/ unlock/ share/
core/widgets/heritage/  hexagram_glyph.dart  (vẽ 6 hào bằng CustomPainter, dùng chung)
```

**Điểm kiến trúc cần chốt ngay từ đầu**
1. **Quẻ là dữ liệu thuần:** `bits` đọc từ **hào 1 lên hào 6** (đã đối chiếu với quẻ #14: hào 5 là âm). Từ `bits` suy ra quẻ biến bằng cách đảo bit hào động rồi tra trong 64 quẻ, **không cần gọi máy chủ**. Dùng cho KD-04 (bật/tắt hào động tức thì) và vẽ ma trận 8×8.
2. **Tung đồng xu / cỏ thi chạy trên máy** (logic thuần, test được), rồi gửi 6 hào lên `cast` để lấy bảng Nạp Giáp. Cảm giác gieo mượt, kết quả vẫn do máy chủ tính chuẩn. Xác suất đúng cổ pháp (đồng xu: 6=1/8, 7=3/8, 8=3/8, 9=1/8; cỏ thi: 6=1/16, 7=5/16, 8=7/16, 9=3/16), **không dùng ngẫu nhiên "cho vui"**.
3. **Lá quẻ hiển thị từ một mô hình duy nhất** (`KdCast`), dù đến từ gieo mới, từ KD-04 hay từ sổ quẻ (`readingPayload`). Màn KD-02 một bản dùng cho cả ba.
4. **Phân quyền:** khách vãng lai gieo và xem lá quẻ miễn phí (vì `cast` công khai); chỉ khi bấm *Luận giải* hoặc *Lưu sổ* mới yêu cầu đăng nhập. Phiên đổi tài khoản thì xóa sạch trạng thái luận giải / sổ quẻ.
5. **Mua luận giải:** theo nếp Chỉ Tay: đọc `entitlement` trước, hiện đúng nguồn trừ phí (`unlimited` / `membership_free` / `pack_credit` / `coins`), khóa nút khi đang chạy, không cho bấm hai lần, mất mạng giữa chừng thì đọc lại `entitlement` để biết đã bị trừ chưa.
6. **Hiệu năng:** đồng xu và cỏ thi dùng `AnimationController` + `Transform` (không vẽ lại cả màn), có chế độ giảm chuyển động, 64 quẻ lưu máy để mở lại tức thì, danh sách sổ quẻ dựng lười có phân trang.

---

## 4. Các mốc

Kích cỡ: **S** nhỏ · **M** vừa · **L** lớn.

| Mốc | Việc | Cỡ | Xong khi |
|---|---|---|---|
| **K0** Hợp đồng dữ liệu ✅ xong (2026-12-28) | Lưu mẫu thật (`cast`, 64 quẻ, quẻ #14) vào `test/fixtures/kinh_dich/`; viết mô hình `KdHexagram`, `KdCast`, `KdEntitlement`, `KdReading`; ánh xạ lỗi (401/402/413/422/429/502, `refunded`); test đọc JSON | S | Đọc đủ mẫu thật, test qua |
| **K1** Khung ✅ xong (2026-12-28) | Repository + provider + `KdHubPage` 3 tab (nội dung tạm), route, nối trang chủ ("Gieo quẻ Kinh Dịch", ô Kinh Dịch) | S | Bấm từ trang chủ vào được trang Kinh Dịch |
| **K2** Gieo 3 đồng xu (KD-01) ✅ xong (2026-12-28) | Ô câu hỏi (3–500, đếm ký tự), `kd_coin_toss`, hiệu ứng đồng xu, bảng 6 hào có ○ / ×, "Gieo nhanh 6 hào", gọi `cast`, trạng thái chờ / lỗi / mất mạng | M | Gieo đủ 6 hào ra lá quẻ thật; test xác suất, trạng thái, màn hẹp |
| **K3** Lá quẻ + luận giải (KD-02, BS-04) ✅ xong (2026-12-28) | Đầu thẻ (Tứ Trụ, Không Vong), Bản → Biến, 2 tab (Chu Hy · Bảng Nạp Giáp, chạm hào xem chi tiết); `entitlement`, hộp xác nhận, `interpret`, mua combo; hiển thị bài luận; Lưu sổ | **L** | Luồng khóa → xác nhận → luận giải → lưu đủ ở bản giả; mọi nhánh lỗi có lời báo, nhánh hoàn Xu nói rõ "đã hoàn" |
| **K5** Sổ quẻ (KD-05) ✅ xong (2026-12-28) | Danh sách + lọc lĩnh vực / phương pháp + tìm, xem lại (dùng KD-02), xóa có xác nhận, nối Kho Lưu Trữ và Sổ Mệnh (bật `Pillar.kinhDich`) | M | Gieo → lưu → thấy ở sổ và ở Kho Lưu Trữ → xem lại → xóa |
| **K4** Thư viện 64 quẻ (KD-03, KD-04) ✅ xong (2026-12-28) | Lưu máy 64 quẻ, tìm không dấu, lọc 8 cung, lưới ↔ ma trận 8×8, chi tiết, bật/tắt hào động tức thì, "Lập lá quẻ từ cấu hình này" | M | Tra được offline; ma trận đúng với 64 quẻ |
| **K6** Mai Hoa, cỏ thi, chia sẻ ✅ xong (2026-12-28) | Mai Hoa theo giờ (giờ âm lịch lấy từ `LunarDate` có sẵn) và theo số; cỏ thi (18 bước, xác suất đúng); xuất ảnh lá quẻ qua `share_plus` (đã có), dùng chung bộ dựng ảnh với Thẻ Bùa Chỉ Tay | M | Cả 3 phương pháp ra lá quẻ; ảnh xuất đẹp ở 9:16 |
| **K7** Hoàn thiện ✅ xong (2026-12-29) | Rà giật / nóng máy, màn hẹp 288/320/360 và chữ lớn (đã gặp trên Joy4), giảm chuyển động, đọc màn hình, dọn file dài, cập nhật `docs/viec-con-lai-cuoi-du-an.md` | S | Phân tích sạch, toàn bộ test qua, không file > 300 dòng |

**Thứ tự đề xuất:** K0 → K1 → K2 → K3 → K5 → K4 → K6 → K7.
Lý do: K0–K3 cho một vòng khép kín (gieo, đọc, mua, lưu). K5 đóng vòng đó (xem lại được thứ đã lưu).
K4 và K6 là mở rộng nên làm sau.

**Cách báo cáo mỗi mốc** (như Chỉ Tay): phân tích sạch, test qua, ảnh render tạm của từng màn
ở 390 và 320 px, lời tóm tắt tiếng Việt, và nói rõ **chưa thử máy thật / máy chủ thật**.

---

## 5. Kiểm thử

- **Logic thuần:** xác suất đồng xu và cỏ thi (hạt giống cố định, vài chục nghìn lần), suy quẻ biến từ `bits` đối chiếu cả 64 quẻ với danh sách thật, ma trận 8×8, tìm không dấu, đọc JSON từ mẫu thật.
- **Repository:** `http_mock_adapter`, mỗi route một adapter; các mã lỗi 401/402/413/422/429/502 và `refunded`.
- **Luồng mua:** bộ giả đếm số lần gọi `interpret` / `purchase`, kiểm không bấm đúp, không gọi khi đang chạy.
- **Widget:** từng màn ở 288 / 360 / 412 px, không tràn; chữ lớn; khách vãng lai bấm luận giải thì được mời đăng nhập.
- **Không** có test nào gọi mạng thật.

---

## 6. Cần bạn quyết (mặc định đề xuất đã ghi)

| # | Câu hỏi | Mặc định nếu bạn không đổi |
|---|---|---|
| 1 | Khách chưa đăng nhập có được gieo và xem lá quẻ miễn phí không? | **Có**; đăng nhập khi luận giải hoặc lưu |
| 2 | **Ứng nghiệm:** bỏ / lưu trên máy / nhờ backend thêm trường? | **Bỏ ở bản đầu**; sổ quẻ chỉ có "đã luận giải" |
| 3 | Nhãn "Thượng Cát / Trung Bình" trên thẻ quẻ: bỏ hay nhờ backend? | **Bỏ**, thẻ dùng `motto` (châm ngôn) có sẵn |
| 4 | Bài luận giải là chữ thường hay có định dạng (in đậm, danh sách)? | Cần xem **một bài thật** do bạn dán lên (qua tài khoản thử của bạn); trong lúc chờ, hiển thị chữ thường có đoạn rõ ràng |
| 5 | Có làm cả 3 phương pháp gieo ngay, hay chỉ 3 đồng xu trước? | **3 đồng xu trước** (K2), hai cách kia ở K6 |

## 7. Rủi ro

- **Hình dạng bài luận giải chưa biết** (chuỗi `interpretation`, không biết có Markdown không) vì gọi mới được tính Xu. Cần một mẫu thật.
- **Máy chủ chập chờn** (502, Cloudflare 1033 đã gặp ngày 28/12): gieo quẻ cần mạng; cần lời báo rõ và nút thử lại.
- **Luận giải bị giới hạn 10 lượt/phút/IP** và từ chối câu hỏi ngoài phạm vi: có lời báo riêng, nhớ nói "đã hoàn Xu" khi `refunded`.
- **Câu hỏi nhạy cảm** gửi sang AI: nên có dòng thông báo ngắn ở ô câu hỏi.
- **Kích thước lưu:** mỗi quẻ lưu khoảng 27 KB, giới hạn 250 KB, còn dư nhiều.
- Chưa kiểm chứng với tài khoản thật: `entitlement`, `readings`, `interpret`, `purchase-pack5`.


## Tiến độ

- **K0 xong (2026-12-28):** 13 mô hình trong `lib/features/kinh_dich/domain/`, đọc JSON dùng chung `lib/core/json/json_read.dart`, 9 mẫu thật trong `test/fixtures/kinh_dich/` (6 lá quẻ, 64 quẻ, quẻ #1, #14), 71 bài kiểm tra trong `test/features/kinh_dich/`. Toàn bộ 1.040 bài qua, `dart analyze` sạch. Suy bản/biến/hỗ/thác/tông trên máy khớp máy chủ cả 6 mẫu. **Chưa kiểm chứng với máy chủ thật:** `entitlement`, `readings`, `interpret`, `purchase-pack5` (chỉ dựng theo OpenAPI, test ghi rõ).
- **K1 xong (2026-12-28):** `KinhDichRepository` (đủ 10 API, lỗi → `KdException`, hủy được, không ghi log câu hỏi), `kdHexagramIndexProvider` (64 quẻ tải một lần/phiên), `KdHubPage` 3 tab (Gieo Quẻ · 64 Quẻ · Sổ Quẻ, nội dung tạm), route `/kinh-dich?tab=gieo|thu-vien|so` (không bắt đăng nhập), nối ô Kinh Dịch ở 5 trụ cột và nút "Lắc 3 đồng xu" ở trang chủ. 36 test mới; toàn bộ 1.074 test qua. Còn lại: lưu 64 quẻ trên đĩa (K4).
- **K2 xong (2026-12-28):** Phòng Gieo Quẻ nền tối (câu hỏi tùy chọn 0–500 ký tự, thanh chọn cách gieo, 3 đồng xu xoay + nảy, bảng 6 hào ○/×, "Gieo nhanh 6 hào", "Gieo lại từ đầu"), logic thuần `kd_coin_toss.dart` (xác suất 1/8–3/8–3/8–1/8 đã kiểm tra), `KdCastController` (chống bấm đúp, hủy khi rời trang, xóa nháp khi đổi tài khoản), gọi `cast` kèm giờ gieo, `KdResultPage` bản tạm (đầu lá quẻ + Quái từ + cách đọc Chu Hy). Widget dùng chung mới: `HexagramGlyph`/`YaoBar` (core), `AiLauncherHidden`. 62 test mới; toàn bộ 1.102 test qua. Câu hỏi để trống vẫn gieo được; K3 sẽ bắt nhập (3–500 ký tự) khi luận giải hoặc lưu. Mai Hoa / Cỏ Thi báo "sắp ra mắt" ở mốc này (đã làm ở K6).
- **K3 xong (2026-12-28):** Màn "Lá Quẻ & Luận Giải": đầu thẻ + Bản→Biến, 2 tab (Chu Hy với ĐỌC CHÍNH/THAM KHẢO · Bảng Nạp Giáp 6 hào, chạm hào mở chi tiết), khối luận giải AI (khóa / đang chạy / xong / lỗi), bảng xác nhận BS-04 (giá theo nguồn trừ, số dư, combo 5 lượt), mua combo, Lưu/Cập nhật Sổ Quẻ (upsert cùng id), chặn thoát khi bài luận trả phí chưa lưu. An toàn Xu: chỉ trừ khi bấm nút chính; một yêu cầu mỗi lúc; mất mạng thì đọc lại số dư và KHÔNG tự gửi lại; mua combo không tự luận giải. Khách đăng nhập giữ nguyên lá quẻ. "Xuất PNG" mới là biểu tượng báo sắp ra mắt (K6). Thêm `bottomBar` cho `HeritageScaffold` để thông báo nổi không che nút. 46 test mới; toàn bộ 1.148 test qua. Chưa thử với máy chủ / tài khoản thật (chỉ bộ giả).
- **K5 xong (2026-12-28):** Tab "Sổ Quẻ" thật: thẻ quẻ (ngày âm/dương, huy hiệu "Đã luận giải", hình quẻ, Bản → Biến, câu hỏi, cách gieo), tìm kiếm chạy ở máy chủ (chờ ngừng gõ), chip lọc lĩnh vực / cách gieo kèm số quẻ (ẩn khi chỉ có một loại), cuộn tới cuối tải thêm (20 quẻ/trang, không trùng, lỗi thì có nút thử lại), kéo để làm mới. Chạm thẻ mở lại ở màn Lá Quẻ & Luận Giải (bài luận đã lưu hiện sẵn, hiện "Đã lưu", thoát không bị hỏi; quẻ 3 đồng xu / cỏ thi chưa có bài luận vẫn luận giải được và "Cập nhật" đúng id cũ; Mai Hoa chỉ xem lại). Xóa có xác nhận, chỉ bỏ khỏi danh sách sau khi máy chủ xác nhận (quẻ đã mất nơi khác coi như xóa xong). Nối vào Kho Lưu Trữ (chip "Sổ Quẻ", mục Tất cả) và hồ sơ Sổ Mệnh (`Pillar.kinhDich` bật, tiến độ x/5). Lưu quẻ mới thì sổ tự làm mới. Chưa có: đánh dấu "đã ứng nghiệm" và ghi chú cá nhân (máy chủ chưa có trường tương ứng ngoài `summaryNote`). 47 test mới; toàn bộ 1.193 test qua. Chỉ thử bằng bộ giả.
- **K4 xong (2026-12-28):** Tab "64 Quẻ" thật: lưu máy 64 quẻ (tệp trong thư mục dữ liệu app, còn tươi 14 ngày thì mở không cần mạng, quá hạn mà mất mạng vẫn dùng bản cũ, bản thiếu quẻ bị bỏ), tìm không dấu / theo số (#14), chip 8 cung, lưới 2 cột (1 cột khi màn hẹp hoặc chữ lớn) ↔ ma trận 8×8 (cột Thượng quái, hàng Hạ quái; ô không khớp bộ lọc mờ đi), "Hiển thị N / 64". Chi tiết quẻ (`/kinh-dich/hexagram/:id`): 6 hào chạm để bật/tắt "động", quẻ đích tính ngay trên máy (không gọi mạng), tab Kinh Văn (Quái từ, hào từ tiêu điểm của hào đang động, Thoán/Đại Tượng, sáu hào từ) và tab Nạp Giáp tĩnh (Thế/Ứng, tô hào động), liên kết Hỗ · Thác · Tông, thanh đáy "Lập lá quẻ từ cấu hình này" (một lệnh `cast` công khai, miễn phí, không đăng nhập; mở KD-02; lỗi thì báo và ở lại). Kinh văn từng quẻ lưu máy sau lần mở đầu. Hai provider thư viện tắt tự thử lại ngầm (lỗi hiện ra, bấm "Thử lại"). Chưa có: nhãn "Thượng Cát / Trung Bình" của thiết kế (máy chủ không có dữ liệu). 41 test mới; toàn bộ 1.237 test qua. Chỉ thử bằng bộ giả và mẫu thật, chưa thử trên máy thật.
- **Chỉnh sau K4 (2026-12-28):** rà giật lag bằng cách đọc mã (chưa đo trên máy thật): đồng xu lưu sẵn mặt trước/sau và chữ đã dàn, ma trận 64 quẻ chỉ một lớp vẽ, trang dài (Lá Quẻ, Chi tiết quẻ) dựng lười từng khối. Ba tab đầu trang đổi thành 3 nút sen như thiết kế (Gieo Quẻ · 64 Quẻ · Sổ Quẻ; 64 Quẻ và Sổ Quẻ là màn riêng, nút quay lại về Gieo Quẻ). Trang Lá Quẻ và Chi tiết quẻ bỏ tab, xếp các phần nối nhau có tiêu đề hoa sen như KD-02 / KD-04.
- **K6 xong (2026-12-28):** Phòng Gieo Quẻ có đủ 3 cách. **Mai Hoa** theo giờ (giờ và ngày âm lịch lấy lúc bấm nút, máy chủ tính quẻ) và theo số (hai số bắt buộc, số thứ ba tùy chọn để tính hào động; chỉ nhận chữ số). **Cỏ Thi** 49 cọng, ba lần chia bó cho mỗi hào, xác suất đúng 1/16 · 5/16 · 7/16 · 3/16 (kiểm bằng liệt kê và mẫu 40.000 lần), hiệu ứng ba nhịp ~2 giây (chia bó ba lần → gần xong mới rút một que ra giơ lên → hào hiện to rồi tan, hào nở vào bảng 6 hào; chạm sân khấu để bỏ qua; file kd_yarrow_stage.dart), giảm chuyển động thì ghi ngay, có lời giải thích phép tính (bỏ 5 + 4 + 4 cọng, còn 36 ÷ 4 = 9…). Mỗi cách giữ bản nháp riêng khi đổi qua lại. Mai Hoa ẩn bảng 6 hào (lệch nhẹ so với ảnh thiết kế vì máy chủ tính hào, không có gì để hiện). **Xuất ảnh lá quẻ (BS-06):** nút chia sẻ ở lá quẻ mở bảng xem trước thẻ 9:16 (1080×1920), câu hỏi mặc định KHÔNG đưa vào ảnh (công tắc "Kèm câu hỏi"), ảnh không đổi theo cỡ chữ hệ thống, chia sẻ qua `shareImageProvider` (test dùng bản giả, không mở bảng chia sẻ thật); `lib/core/share/share_image.dart` dùng lại được cho Thẻ Bùa Chỉ Tay. Chỉ thử bằng bộ giả, ảnh xem thử dựng trong môi trường test (mũi tên, ○/×, chữ Hán không hiện trong ảnh test), chưa thử trên máy thật. 34 test mới; toàn bộ 1.276 test qua.
- **K7 xong (2026-12-29):** Rà trợ năng bằng bộ quy chuẩn của Flutter (vùng chạm tối thiểu 48×48 và nhãn đọc màn hình) cho phòng gieo cả 3 cách, lá quẻ (khách / đã đăng nhập), bảng xác nhận luận giải, thư viện, chi tiết quẻ, sổ quẻ, bảng chia sẻ; sửa các chỗ chưa đạt (nút chia sẻ, liên kết "Gieo nhanh", ô câu hỏi, ô lĩnh vực: 44 → 48px). Màu chữ phòng gieo đạt chuẩn tương phản. Hào vừa ghi được đọc to bằng vùng đọc trực tiếp (hiệu ứng tung / chia bó không có trong cây đọc). Hàng nút tab cân hai bên (đo lại hoa văn thật 46px thay vì ước 58px), lưới lĩnh vực 2 cột. Mọi hiệu ứng có nhánh giảm chuyển động. Màn hẹp 288/320/412px + chữ 1,6× đã có test từng màn. Mọi file `lib/` dưới 300 dòng (lớn nhất 268); file test phòng gieo tách thành `kd_cast_room_harness / kd_cast_room_test / kd_cast_room_modes_test`. Chưa đo trên máy thật.
- **Lá quẻ chia 3 tab (2026-12-29, theo ý người dùng, thay cho bản xếp nối nhau):** Lời quẻ (Chu Hy bản nghĩa + lời nhắc sang luận giải) · Lục Hào (bảng Nạp Giáp) · Luận giải (AI, có phí). Đầu thẻ (ngày, Bản → Biến, câu hỏi) nằm đầu cuộn của mỗi tab; thanh tab ghim phía trên. Chỉ dựng tab đang xem, vị trí cuộn từng tab được nhớ (PageStorageKey). Mở từ Sổ Quẻ kèm bài luận thì vào thẳng tab Luận giải; tab có chấm đỏ khi đã có bài luận. Bắt đầu luận giải thì tự sang tab Luận giải (nút luận giải vốn nằm trong tab này nên thực tế người dùng đã ở đó). Nhãn rút gọn "Lục Hào" / "Luận giải" để vừa một hàng ở màn 360px. File mới: kd_result_tab_provider.dart, widgets/result/kd_result_body.dart. 1.312 test qua.
- **Bảng Lục Hào dễ đọc hơn (2026-12-29):** tiêu đề cột "LỤC THÚ" (tách khỏi "LỤC THÂN"), ô Lục Thân hai dòng (Lục Thân đậm; Can Chi · Hành, hành tô màu ngũ hành), cột Vị dùng nhãn Thế / Ứng / KV, chú giải dưới bảng, mũi tên ở mỗi hàng và dòng "Chạm vào một hào…", nút "Cách đọc" mở bảng giải nghĩa (nội dung do Claude soạn, **cần người rành Kinh Dịch duyệt lại**). Màn hẹp (<290px trong khung) hoặc chữ lớn hơn 1,2× thì xếp tầng từng hàng. File: kd_board_table / kd_board_row / kd_board_guide_sheet / kd_element_color.
- **Bổ sung theo bản web (2026-12-29, sau khi so ảnh web `tuvicuatoi.com/kinh-dich`):** máy chủ đã trả đủ dữ liệu, app chỉ cần dựng giao diện. (1) **Trang gieo:** nút gập "Gợi ý cách hỏi" dưới ô câu hỏi (3 ý: việc cụ thể / thời điểm / điều muốn biết, ví dụ Nên–Tránh, 3 câu hỏi mẫu chạm để điền); **gập sẵn** để nút gieo không bị đẩy xuống màn nhỏ. (2) **Đầu lá quẻ:** 3 quẻ Bản · Hỗ · Biến cạnh nhau (Hỗ vẽ nhỏ, nhạt; quẻ tĩnh chỉ Bản + Hỗ), họ (cung) và câu tượng; khối gập "Chi tiết lập quẻ" (giờ dương/âm theo giờ Việt Nam, Tứ Trụ, tiết khí, nhật thần, nguyệt lệnh, Tuần Không, Nguyệt Phá, Nhật Xung) và bảng "Các từ này nghĩa là gì?". (3) **Tab Lục Hào:** công tắc "Quẻ chủ | Quẻ biến" (Lục Thân quẻ biến tính theo cung quẻ chủ, lấy từ `bianFull`; Thế/Ứng theo chính quẻ biến; không Phục Thần; hàng chỉ để xem), nhãn quan hệ hào biến (Hồi đầu sinh…), Phục Thần nằm dòng riêng dưới hào, nút mở bảng **Trường Sinh & Thần Sát** (mỗi hào: Chủ / Hỗ / Biến, vượng suy, Trường Sinh ngày–tháng, sao). (4) **Quẻ Hỗ chuyển sang tab Lời quẻ** (Hỗ thuộc cách đọc Mai Hoa, không thuộc bảng Lục Hào): thẻ có hình quẻ, quái từ, lời tổng quan và liên kết "Xem bảng Nạp Giáp của quẻ Hỗ" (Lục Thân theo cung của chính quẻ Hỗ). Mới: `kd_cast_facts.dart`, `kd_board_views.dart`, `kd_question_hints.dart` (domain); `kd_result_view_provider.dart`; widgets `kd_cast_details / kd_header_hexagram / kd_terms_sheet / kd_board_grid / kd_board_parts / kd_board_view_switch / kd_states_sheet / kd_ho_card / kd_ho_sheet`, `cast/kd_question_hints.dart`. `KdSideLine` đọc thêm vượng suy, Trường Sinh, thần sát; `KdBoardLine.bianFull`; `KdCast.benMotto/bianMotto`. **Cần người rành Kinh Dịch duyệt:** lời giải nghĩa thuật ngữ, cách tính Lục Thân quẻ hỗ (theo cung riêng) so với quẻ biến (theo cung quẻ chủ), câu mô tả "diễn biến ẩn" / "xu hướng về sau". Thể–Dụng (Mai Hoa) làm sau, xem mục cuối tài liệu. 1.362 test qua; chỉ thử bằng bộ giả và ảnh dựng trong môi trường test.

- **Hoàn thiện giao diện sau bản web (2026-12-29, theo ảnh người dùng gửi):** (1) **Đầu lá quẻ** là ba thẻ riêng cạnh nhau "CHỦ #14 / HỖ #43 / BIẾN #38" (tên quẻ, hình quẻ có ○/× cho hào động, "Họ Càn · Kim"); quẻ tĩnh còn hai thẻ TĨNH + HỖ; chữ to hoặc máy hẹp thì xếp dọc từng thẻ. Câu tượng của hai quẻ không còn hiện ở đầu lá quẻ (dữ liệu `benMotto`/`bianMotto` vẫn được đọc). (2) **Công tắc Quẻ chủ / Quẻ biến** trong tab Lục Hào đổi sang kiểu web: nền be bo tròn, ô đang chọn trắng ngà nổi có viền vàng và bóng nhẹ, chữ mực đậm; ô không chọn chữ xám nâu. (3) **Đồng xu** vẽ lại theo ảnh mẫu: mặt lưng vàng sáng, hai bên lỗ vuông là nét chữ Mãn cách điệu mảnh (không phải chữ Mãn thật) kèm hai cung nhỏ trên và dưới lỗ; mặt chữ nền nâu sẫm với 乾 隆 通 寶 vàng nổi; lỗ vuông **thủng thật** (nhìn xuyên ra nền) có khung nổi. Dương (3 điểm) = mặt lưng, Âm (2 điểm) = mặt Càn Long; chú thích dưới mỗi đồng thành hai dòng "Dương · 3đ" / "Mặt lưng" và "Âm · 2đ" / "Càn Long". Chữ Hán trên đồng dựa vào font hệ thống của máy (Signs.ttf không có 乾隆通寶); chưa thử trên máy thật Joy 4. Nét chữ Mãn, hai cung nhỏ, khung và lỗ vuông được đo lại từ ảnh một đồng xu mặt lưng do người dùng gửi (phóng 16 lần): cột trái giống chữ "þ" có gạch ngang xuyên qua, cột phải là hai nét cong chữ C bên trái thân; nét nổi nhẹ, ánh sáng từ trên-trái. File: `cast/kd_coin_side.dart` (enum hai mặt), `kd_coin_painter.dart` (thân, vành, chữ), `kd_coin_frame.dart` (khung và lỗ vuông), `kd_coin_marks.dart` (toạ độ nét Mãn), `kd_coin_face.dart` (widget + hiệu ứng lật). Test: `kd_coin_face_test.dart` (mặt kết quả, lỗ thủng thật, chữ Mãn nằm gọn giữa khung lỗ và vành).

- **Rà giật / lag / nóng máy toàn bộ Kinh Dịch (2026-12-29, người dùng yêu cầu):** dựng một bộ đo tạm (đã xóa khỏi dự án) chạy bản *profile* trên máy ảo Android 16 (3 GB RAM) với dữ liệu giả: 25 kịch bản qua phòng gieo cả 3 cách, lá quẻ 3 tab, Lục Hào, bảng Trạng thái, chờ luận giải AI (giả 6 giây), 64 Quẻ lưới / ma trận, Sổ Quẻ, chi tiết quẻ. Đo số khung hình khi **đứng yên**, thời gian dựng / vẽ (p50, p90, lớn nhất) và CPU của tiến trình; đo thêm lần 2 để loại nhiễu (máy ảo thiếu RAM, phải dùng swap, làm lần đo đầu của trang chi tiết quẻ chậm gấp 4–10 lần so với lần sau cho cùng mã). **Số của máy ảo chỉ để so trước / sau, không phải số của Joy 4** (máy ảo có "sàn" vẽ ~14 ms mỗi khung).
  - **Đồng xu (nặng nhất, đã sửa):** mỗi khung vẽ lại cả mặt đồng xu bằng vector (2 lớp mờ, ~100 nét, chữ Hán) × 3 đồng. Nay mỗi mặt được nướng thành ảnh một lần (`kd_coin_sprites.dart`, `Picture.toImageSync`), lúc tung chỉ lật ảnh (`kd_coin_flight.dart`, tư thế ở `kd_coin_pose.dart`); đứng yên vẫn vẽ vector nên nét vẫn căng; mỗi đồng một lớp vẽ riêng. **Vẽ p50 45 → 15 ms, p90 79 → 22 ms, lớn nhất 156 → 45 ms.**
  - **Hoa rơi:** `Ticker` đòi khung ở mọi nhịp 60 Hz và engine gửi lại cả cảnh dù bỏ qua việc vẽ, nên bản "30 khung/giây" thực ra ra 46–50 khung/giây. Đổi sang `Timer` 33 ms (chỉ có khung khi hoa thật sự dịch), dừng khi màn bị che / app xuống nền / hết đợt 14 giây / bật giảm chuyển động. Lá quẻ đứng yên có hoa: **46 → 30 khung/giây, vẽ p50 15 → 3,4 ms**; hết đợt hoa: 0 khung. Hai màn danh sách dài (Sổ Quẻ, 64 Quẻ) **bỏ hoa rơi** (`showPetals: false` ở `kd_hub_page.dart`; muốn bật lại chỉ đổi một dòng): đứng yên 47 → 0 khung/giây. Lá quẻ và chi tiết quẻ vẫn có hoa (đợt 14 giây, đo được khoảng 0,4 lõi CPU trên máy ảo trong lúc hoa rơi).
  - **Lưới 64 Quẻ khi cuộn:** lưới nằm trong `SliverLayoutBuilder` nên hàm dựng chạy lại ở **mọi khung cuộn** và dựng lại mọi thẻ đang hiện (đếm được 120 thẻ trong 12 khung). Nay `LayoutBuilder` bọc ngoài vùng cuộn, bỏ lớp vẽ thừa trên từng thẻ: **dựng p50 6,9 → 1,4 ms, p90 16 → 3,2 ms, vẽ p90 35 → 18 ms**. Có bài test đếm số thẻ bị dựng lại (≤ 4 trong 12 khung cuộn) để không tái phát.
  - **Chờ luận giải AI (đến ~1 phút):** `CircularProgressIndicator` chạy 60 khung/giây suốt thời gian chờ. Nay `HeritageSpinner` (12 nhịp, 12 khung/giây, dừng khi ẩn / nền / giảm chuyển động), dùng ở cả 5 chỗ chờ của Kinh Dịch: **23 → 11 khung/giây, vẽ p50 21 → 5 ms**.
  - **Cỏ thi, bảng 6 hào:** hiệu ứng nở và nảy làm "bẩn" cả lớp vẽ của khung chứa nó; bọc `RepaintBoundary` riêng cho phần hoạt hình.
  - **Đo thấy ổn:** phòng gieo đứng yên, Mai Hoa, Sổ Quẻ, lá quẻ sau đợt hoa đều 0 khung; cuộn lá quẻ, Lục Hào, Sổ Quẻ, chi tiết quẻ vẽ p50 ≈ 14,5–15 ms (bằng "sàn" máy ảo), p90 ≈ 17–18 ms.
  - **Còn lại, chưa xử lý:** (1) chuyển trang về phòng gieo vẽ nặng hơn các trang khác (p50 ~21–27 ms ở 13–15 khung đầu; do nền phòng gieo cộng hiệu ứng chuyển trang chung của app); (2) lần mở đầu tiên tab 64 Quẻ có một khung dựng ~37 ms / vẽ ~150 ms (tải ảnh khung, bố cục chữ lần đầu), chỉ một lần mỗi phiên; (3) lần đo đầu thấy mở lá quẻ có một khung dựng 219 ms nhưng **không tái hiện** ở hai lần đo sau (lớn nhất 25 ms, lần mở thứ hai 8 ms); nghi do máy ảo vừa khởi động lại; (4) chữ Hán: lần bố cục đầu sau khi máy mới bật có thể ~120 ms (đọc font hệ thống từ đĩa), lần sau ~2 ms; nếu thêm màn nhiều chữ Hán thì nhúng font con; (5) **chưa đo trên Joy 4** và chưa xem đồng xu mới trên máy thật.
  - Test mới: `kd_coin_face_test.dart` (tư thế, ảnh nướng, vẽ thay thế khi không nướng được), `heritage_spinner_test.dart`, `falling_petals_test.dart`, `kd_library_tab_test.dart` (đếm số thẻ dựng lại), `kd_hub_page_test.dart` (hai màn danh sách không có hoa). Toàn bộ 1.391 test qua, `dart analyze` sạch, mọi file `lib/` dưới 300 dòng (`falling_petals.dart` 292).

- **Thẻ Thể – Dụng (Mai Hoa) (2026-12-30, người dùng chọn làm trước trong danh sách trường API chưa hiển thị):** tab Lời quẻ có thêm mục "THỂ · DỤNG (MAI HOA)" ngay sau quẻ Hỗ, chỉ hiện khi máy chủ phân được Thể – Dụng (`tiYong.applicable`; quẻ tĩnh hoặc cả hai quái đều động thì không hiện gì). Gồm ô Thể và ô Dụng (hình 3 hào, quái, hành, vượng suy) và 4 giai đoạn Đầu sự · Bản quái, Giữa chừng · Hỗ hạ quái, Giữa chừng · Hỗ thượng quái, Kết cục · Biến quái. Mỗi giai đoạn có Dụng lúc đó (quái, hành, vượng suy), quan hệ (Dụng sinh Thể / Tỷ hòa / Thể khắc Dụng / Thể sinh Dụng / Dụng khắc Thể), một câu giải nghĩa, nhãn kết luận của máy chủ (Đại Cát, Tiểu Cát, Thứ Cát, Tiểu Hung…) tô màu theo dấu điểm số, và dòng tóm tắt "X lúc đầu, Y lúc kết". Mô hình `KdTiYong` tách sang `domain/kd_ti_yong.dart` và đọc thêm quái, hành, vượng suy của Thể / Dụng / từng giai đoạn; mã quan hệ lạ thì hiện nguyên mã. Widget: `kd_ti_yong_card.dart`, `kd_ti_yong_stage_tile.dart`. **Cần người rành Kinh Dịch duyệt:** năm câu giải nghĩa quan hệ (do Claude soạn) và cách đặt tên giai đoạn (Bản = đầu sự, Hỗ = giữa chừng, Biến = kết cục). Máy chủ không trả kết luận tổng hợp nên app không tự tính thêm. Test: `kd_ti_yong_test.dart` (đọc mẫu thật cả 5 loại lá quẻ, mã lạ, hiện / ẩn đúng, màn 288–412px, trợ năng).

## Làm lại ba thẻ quẻ ở đầu lá quẻ (Chủ · Hỗ · Biến) — 2026-12-30

Vấn đề thấy trên màn ~360px: tên quẻ bị bẻ 3 dòng lệch nhau, dòng "Họ …" xuống dòng không đều, thẻ cao ~235px, thẻ Chủ không nổi hơn hai thẻ kia, dấu ○/× nhỏ và lệch tâm.

- `KdHexagram.nameLines` (domain): tên Hán Việt chia theo nghĩa — hai quái (thượng, hạ) một dòng, tên riêng một dòng ("Thủy Hỏa" / "Ký Tế"); tên hai chữ ("Thuần Càn") giữ một dòng. Có test cho cả 64 quẻ.
- `kd_header_hexagram.dart`: mỗi tên được `FittedBox(scaleDown)` nên thẻ hẹp thì thu chữ chứ không bẻ thêm dòng; "Họ Khảm · Thủy" luôn một dòng; thẻ Chủ viền/nền đỏ đậm hơn; khoảng cách giữa các thẻ 8 → 6; thẻ thấp còn ~185px.
- `HexagramGlyph(alignMarks: true)`: khi quẻ có hào động, mọi hào chừa chỗ cho dấu ○/× nên các vạch dài bằng nhau; dấu ○/× to hơn (bán kính .42h → .5h) và nằm ngoài vạch.
- Bố cục hàng ngang (màn rất hẹp, ≤ ~330px) giữ nguyên tên đầy đủ một dòng.
- Đã xem bằng ảnh dựng thử ở 320/360/412px; CHƯA thử trên máy thật.
