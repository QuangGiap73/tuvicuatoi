# Kế hoạch làm phần Phong Thủy (Đo Nhà)

Soạn ngày 30/12/2026 từ: mô tả API mục 17 (`/api/schema/?format=json`), mã giao diện trang web
tuvicuatoi.com (chữ tiếng Việt và công thức chạy phía trình duyệt), ảnh chụp web ở khổ 390px
(5 tab, hai chế độ), đặc tả `PT-01…PT-05`, `BS-04`, `BS-08` và 5 ảnh thiết kế v15, cùng 3 lần
gọi thử API công khai (`analyze`, `luu-nien`, `tables`, dữ liệu mẫu cố định, không có thông tin cá nhân).

**Mục tiêu:** người dùng đo hướng nhà bằng la bàn điện thoại, thấy ngay 9 góc nhà tốt/xấu và 4
hướng hợp tuổi, đo từng phòng, đánh dấu lỗi bố cục, rồi (nếu muốn) mua bản tư vấn AI. Các bước đầu
**miễn phí, kể cả khách chưa đăng nhập**; chỉ tư vấn AI tốn Xu. Làm theo nếp Kinh Dịch / Chỉ Tay:
từng mốc nhỏ, mỗi mốc có test, ảnh xem trước và báo cáo bằng tiếng Việt.

> **Hướng đã chốt (30/12/2026, theo ý bạn): bám theo web và API** để người dùng có trải nghiệm đầy đủ
> và nhất quán với bản web: 5 phần như web, đủ hai công tắc, 5 phòng đúng API, la bàn cảm biến.
> Chỉ thêm những cải tiến không đổi cấu trúc (xem mục 3, điểm 1). Mục 6 còn vài việc nhỏ chờ bạn xác nhận.

---

## 1. Phạm vi

App có **5 phần giống hệt web** (thanh chuyển 5 mục, mỗi mục hai dòng chữ như web), kèm chip điểm
tổng hợp ở đầu ("77/100 · Nam") và hai công tắc dùng chung cho các phần: **Bắc trên ↔ Nam trên** và
**Phổ thông ↔ Chuyên sâu**.

| Phần | Nội dung (theo web) | Tham chiếu | Mốc |
|---|---|---|---|
| **1. La Kinh · Hướng nhà** | La Kinh 24 Sơn (xoay theo điện thoại hoặc kéo tay), nút "Đo hướng thực tế bằng la bàn điện thoại", thanh trượt + ô nhập độ + chip 8 hướng (Phổ thông: "Đông Bắc (45°)"; Chuyên sâu: kèm Sơn và "Kiêm"), năm xây / dọn vào ở, năm muốn xem, ngày sinh, giới tính, cảnh báo sát ranh giới hai hướng / Kiêm hướng, nút "Xem Bản Đồ 9 Góc Nhà →" | PT-01, web tab 1 | P2, P3 |
| **2. Bản đồ · 9 góc** | Hai ô tóm tắt (4 hướng hợp tuổi · Hướng ngôi nhà), lưới 3×3, chạm ô xem chi tiết (BS-08), "Gợi ý sắp xếp nhanh", nút "Đo La Bàn Từng Phòng Riêng →". Chuyên sâu: Sơn / Vận / Hướng tinh, Lưu niên, Bát Trạch, khối "Thông số học thuật & Thần sát năm", cách cục nhận diện, khuyến nghị phối hợp | PT-03, BS-08, web tab 2 | P4 |
| **3. Phòng · Đo riêng** | 5 thẻ phòng (khách, bếp, ngủ, bàn làm việc, bàn thờ) hiện "Chưa đo / Đã chốt"; cách đo từng phòng; la bàn mini; chỉnh tay; Chốt / Xóa số đo; thẻ xem trước (xếp loại, Du Niên, hợp tuổi, góc xoay gần nhất, mẹo); bảng tổng hợp "Đã đo n/5 phòng"; nút "Xem tư vấn chi tiết theo n phòng đã đo →" | PT-02, web tab 3 | P5 |
| **4. Lỗi · Nhà ở** | 12 lỗi bố cục tích chọn, lọc (Tất cả · Đã chọn · Cửa & Gió · Bếp & Nhà vệ sinh · Ngủ & Bàn), điểm "độ thoáng sáng", cách xử lý từng lỗi, nút "Nhận Tư Vấn Kiến Trúc Đời Thường →" | PT-03 (nửa dưới), web tab 4 | P6 |
| **5. Tư vấn · Nhà ở** | Chọn nhà đất / chung cư, số phòng đã đính kèm + "Đo phòng", biểu phí theo quyền lợi (miễn phí hội viên, từ combo, 300 Xu), nút Combo 5 lượt 1.200 Xu (-20%), báo thiếu Xu + "Nạp Xu ngay", ô hỏi + 6 gợi ý nhanh, "Nhận Tư Vấn Kiến Trúc Đời Thường", bài tư vấn 4 phần, cảnh báo thông số đổi so với lần trước, ghi chú "không dùng vật phẩm mê tín" | PT-04, BS-04, web tab 5 | P7 |
| Nối vào app | Trụ "Phong Thủy" ở trang chủ, bộ lọc "Đo Nhà" ở Kho Lưu Trữ / Sổ Mệnh | | P1, P8 |
| Lưu nhà trên máy + chia sẻ | Nhớ nhà đã đo (app hay bị tắt nền, khác web), xuất ảnh báo cáo | | P8 |

### Cố ý chưa làm ở bản đầu
- **Sổ nhiều ngôi nhà (PT-05):** web không có, API không có chỗ lưu. Bản đầu nhớ **một nhà**.
- **Cửa chính và WC thành phòng đo** (thiết kế v15 vẽ 7 phòng): API và web chỉ có 5.
- **Nhãn ưu tiên từng việc trong tư vấn** và 4 chip mục tiêu của v15: bài AI là văn bản 4 đoạn, như web.
- **Chat AI đính kèm nhà** (AI-01 liên trụ): API chat chưa hỗ trợ.
- **Đa ngôn ngữ en/ja/ko:** server hỗ trợ nhưng app đang chỉ tiếng Việt.

---

## 2. API sử dụng

Cùng hệ với Lá số / Kinh Dịch (`/api/...`), **dùng phiên đăng nhập hiện có**.

| API | Đăng nhập / Xu | Dùng ở | Ghi chú |
|---|---|---|---|
| `POST /phong-thuy/analyze` | **Không · miễn phí** | Bước 1, 2, 3, 4 | Lõi của chức năng. Xem "trường thật" bên dưới. Có lỗi 400 khi góc/năm/ngày sinh sai. |
| `GET /phong-thuy/luu-nien/{year}` | Không | Bước 2 (chế độ Chuyên sâu) | Chỉ cần khi người dùng đổi "Năm muốn xem" mà không muốn tính lại cả nhà. `analyze` đã có sẵn `luuNien`, nên **có thể bỏ** (xem mục 6). |
| `GET /phong-thuy/tables` | Không | Nhãn 24 Sơn / 9 cung | Thật sự chỉ trả `palaces`, `mountains24` dạng `{key, hanzi, label}` (khác tài liệu). Dùng cho chữ Hán và đa ngôn ngữ về sau. |
| `GET /phong-thuy/entitlement/` | Khách gọi được | Bước 4, BS-04 | Giá 300 Xu, combo 1.200 Xu, lượt miễn phí còn lại theo gói, `nextChargeSource` (`guest` / `unlimited` / `membership_free` / `pack_credit` / `coins`). Khách nhận `login_required`. |
| `POST /phong-thuy/advise/` | **Có · trừ Xu thật** | Bước 4 | Cần `facingDeg`, `buildYear`, `annualYear`, `birthDate`, `gender`, `propertyType`, `userFocus` (≤500; **web giới hạn 300**, cần hỏi lại backend), `measuredRooms[≤5]`, `loanDauIssueCodes`. Máy chủ tự hoàn Xu khi lỗi (`refunded: true`). Giới hạn 20 yêu cầu/phút/IP. |
| `POST /phong-thuy/purchase-pack5/` | **Có · trừ 1.200 Xu thật** | BS-04 | Mua gói 5 lượt. |

### Trường thật của `analyze` (đã gọi thử, giàu hơn tài liệu nhiều)
Yêu cầu: `facingDeg`, `buildYear`, `annualYear`, `birthDate` (YYYY-MM-DD), `gender` (`nam`/`nu`), `loanDauIssueCodes[]`; tùy chọn `explicitVan`, `forceTheQuai`, `solarTermMonthIndex`.

Phản hồi `data` (~12 KB):
- `huyenKhong`: `van`, `mode` (`HA_QUAI`/`THE_QUAI`), `trachQuai`, `trachGroup`, `patternCodes[]` + `patternDescriptions[]`,
  `compass` (`normalizedDeg`, `sittingDeg`, `facingMountain` / `sittingMountain` với `index`, `name`, `startDeg`, `endDeg`, `centerDeg`, `palace`, `palaceNumber`, `direction`, `mountainElement`, `yuanLong`, `sign`, `hanzi`, `lineStatus`, `khongVong`, `kiemMountain`, `offsetFromCenterDeg`, `boundaryDistanceDeg`),
  `shanEntry` / `xiangEntry` (`centerStar`, `forward`), **`palaces`** (9 cung: `vanStar`, `shanStar`, `xiangStar`, `annualStar`, `shanStatus`, `xiangStatus`, `isFacingPalace`, `isSittingPalace`, `palaceElement`, `direction`).
- `luuNien`: `solarYear`, `canChiYear`, `lapXuanVn`, `centerStar`, `annualStars`, `thaiTue`, `tuePha`, `tamSat`, `nguHoangPalace`, `nhiHacPalace`, `cuuTuPalace`, `nhatBachPalace`, `tuLucPalace`, `centerStarLabel`.
- `cungPhi` (chỉ khi có ngày sinh + giới tính): `cungPhiName`, `cungPhiElement`, `group`, `lapXuanCutApplied`, `kyCungNote`, **`duNienList[8]` và `duNienByPalace`** (mỗi mục: `duNien`, `isAuspicious`, `rank`, `starName`, `targetPalace`, `direction`, `summaryFriendly`, `summaryClassical`).
- `batTrachHouseMatch`, `loanDauIssues[]` (`code`, `title`, `severity`, `penaltyScore`, `classicalNote`, `environmentalPsychologyNote`, `mitigation`), `scores` (`loanDauScore`, `huyenKhongScore`, `batTrachScore`, `totalScore`), `conflictAdvice[]`, `localizedSummary`.

Mọi trường đọc **an toàn với giá trị thiếu** (đã gặp: `cungPhi` vắng khi không nhập ngày sinh; `kiemMountain`/`khongVong` là null).

### Quy tắc an toàn khi làm và thử (giữ nguyên như Kinh Dịch / Chỉ Tay)
- **Không bao giờ gọi `advise` hoặc `purchase-pack5` bằng tài khoản thật** từ máy tôi. Chỉ dùng bộ giả (fake) trong test.
- Chỉ gọi thật các API công khai (`analyze`, `luu-nien`, `tables`, `entitlement` ở dạng khách) với **dữ liệu mẫu cố định** (ví dụ sinh 1995-01-15, nam, hướng 180°); không dùng ngày sinh thật của người dùng.
- Ghi chú `userFocus` có thể mang thông tin riêng: **không ghi log**, không đưa vào số liệu phân tích.
- Không xin mật khẩu, không dán token vào nơi nào.

---

## 3. Kiến trúc và cấu trúc thư mục

Theo quy ước chung: file dưới ~300 dòng, widget trong `widgets/`, logic thuần trong `domain/`,
trạng thái trong `state/`, provider trong `providers/`, Riverpod 3, chữ qua `HeritageText`.

```
lib/features/phong_thuy/
  data/        phong_thuy_repository.dart       (Dio, ánh xạ lỗi, huỷ được)
               pt_house_store.dart              (nhớ nhà đã đo trên máy, JSON trong thư mục ứng dụng)
  domain/      pt_analysis.dart                 (mô hình phản hồi analyze, đọc an toàn)
               pt_mountains.dart                (24 Sơn: độ → Sơn / cung / hành / Nguyên Long; tra cục bộ)
               pt_grid_guidance.dart            (nhãn 9 góc: Tốt nhất / Tốt / Hợp học & làm / Yên tĩnh / Bình thường)
               pt_room_rating.dart              (đánh giá phòng: Rất tốt / Khá ổn / Nên điều chỉnh + gợi ý xoay)
               pt_room_meta.dart                (5 phòng: cách cầm máy, mẹo tốt / mẹo chỉnh)
               pt_loan_dau.dart                 (12 lỗi: tiêu đề, cổ học, đời thường, cách xử lý, điểm trừ)
               pt_entitlement.dart  pt_advice.dart  pt_error.dart  pt_house.dart
  state/       pt_house_state.dart  pt_analysis_state.dart  pt_advice_state.dart
  presentation/
    pages/     pt_hub_page.dart (khung 5 phần + chip điểm + hai công tắc)
    providers/ pt_house_provider  pt_analysis_provider  pt_compass_provider  pt_unlock_provider
    widgets/   compass/ grid/ rooms/ issues/ report/ unlock/
core/widgets/heritage/  (dùng lại khung, nút, chip, hoa rơi; thêm nếu cần: HeritageStepper)
```

**Điểm kiến trúc cần chốt ngay từ đầu**
1. **Bám cấu trúc web, chỉ bổ sung cải tiến nhỏ không đổi luồng:**
   - Web có 5 tab: app giữ nguyên 5 phần và thứ tự. Các nút "Xem Bản Đồ 9 Góc Nhà →", "Đo La Bàn Từng Phòng Riêng →", "Xem tư vấn chi tiết theo n phòng →", "Nhận Tư Vấn Kiến Trúc Đời Thường →" dẫn sang phần kế tiếp như web.
   - **Bỏ banner quảng cáo** phía trên (web có; app đã có nơi quảng bá riêng).
   - **Chế độ Chuyên sâu có chú giải** (S = Sơn tinh, V = Vận tinh, H = Hướng tinh, LN = Lưu niên) thay vì chữ viết tắt trơ trọi.
   - **Vùng kéo la bàn tách khỏi cuộn trang:** chỉ mặt la bàn nhận cử chỉ xoay; ngoài mặt la bàn luôn cuộn được (web hay xoay nhầm khi đang cuộn).
   - **Nhớ nhà đã đo trên máy** (web chỉ giữ trong trang).
   - Chip điểm ở đầu thêm dòng phụ "Đã đo n/5 phòng · n lỗi" để người dùng thấy mình đã làm tới đâu.
2. **Phân tích chạy khi "Khóa", không chạy khi đang kéo.** Kéo la bàn chỉ cập nhật chữ "180° · Tọa Tý Hướng Ngọ" bằng bảng 24 Sơn cục bộ (tức thì, không mạng). Chỉ khi bấm **Khóa hướng**, hoặc đổi năm / ngày sinh / giới tính / tích lỗi (chờ ~500 ms, huỷ yêu cầu cũ), mới gọi `analyze`. Điểm tổng hợp luôn hiển thị theo lần phân tích mới nhất, có dấu "đang cập nhật" khi chờ.
3. **Đánh giá phòng tính trên máy.** Web không gọi API cho từng phòng; nó tính từ `palaces` + `duNienByPalace` của `analyze` và bảng 24 Sơn. App làm y hệt: tức thì, miễn phí, chạy offline sau lần phân tích đầu. Công thức (đọc từ mã web, ghi tại `pt_room_rating.dart`):
   - Cung của phòng = cung của Sơn chứa độ đo; lấy sao Sơn / Vận / Hướng / Lưu niên của cung đó.
   - "Sao sáng" = Sơn hoặc Hướng tinh trùng số Vận, hoặc số Vận kế tiếp (`van % 9 + 1`); riêng bàn làm việc còn tính cặp 1 + 4.
   - "Sát nặng" = Ngũ Hoàng (số 5) ở Lưu niên, Sơn hoặc Hướng.
   - Hợp tuổi = cung đó thuộc `duNienByPalace` với `isAuspicious`; chưa nhập ngày sinh thì chỉ dựa vào sao.
   - Bảng xếp loại khác nhau cho phòng khách, bàn làm việc, và các phòng còn lại (đã đọc đủ).
   - Gợi ý xoay: tìm hướng cát gần nhất theo độ lệch (≤10° "chỉnh nhẹ", lớn hơn "xoay sang … lệch ~N° về bên phải/trái").
   - **Đối chiếu độc lập:** ví dụ trong mô tả `advise` (bếp 225° "Rất tốt", phòng ngủ 180° "Nên điều chỉnh", chủ nhà sinh 1994 Càn) phải ra cùng kết quả; đây là phép kiểm duy nhất không cần tốn Xu.
4. **Bảng 24 Sơn cục bộ.** `tables` không có độ, nên bảng (Sơn, độ bắt đầu / giữa / kết thúc, cung, hành, Nguyên Long, hướng) được **sinh từ chính `analyze`** (gọi 24 lần ở tâm mỗi Sơn + vài góc sát ranh, lưu vào `test/fixtures/phong_thuy/`) rồi viết thành hằng số; test đối chiếu lại mọi độ 0–359.5 (bước 0,5°) với dữ liệu mẫu, và nhắc cập nhật nếu server đổi.
5. **Nhãn 9 góc cũng là công thức phía web** (đã đọc): quiet nếu có sao 5 → "Nên giữ yên tĩnh"; Sơn hoặc Hướng bằng số Vận → "Góc tốt nhất"; bằng Vận kế → "Góc tốt"; có cặp 1 và 4 → "Hợp học & làm"; còn lại "Bình thường". Thứ tự ô: Bắc trên (Càn Khảm Cấn / Đoài Trung Chấn / Khôn Ly Tốn) hoặc Nam trên (đảo lại).
6. **Văn bản tĩnh:** 12 lỗi, mẹo 5 phòng, 6 gợi ý hỏi nhanh, chú giải trạng thái sao (Đương vượng, Sinh khí, Tiến khí, Thoái khí, Suy khí, Tử/Sát) và tên 9 sao đến từ chữ có sẵn trên web, đặt trong `domain/` làm hằng số có kiểu. **Tôi không tự viết nội dung phong thủy**; mỗi chỗ chép từ web có ghi nguồn trong file.
7. **La bàn: hiệu năng là ưu tiên số một** (bài học đã có): mặt la bàn tĩnh (24 Sơn, 8 quái, vòng độ) **vẽ một lần ra `ui.Image` bằng `Picture.toImageSync`**, quay bằng `Transform.rotate` trong `RepaintBoundary` riêng; chỉ kim và chữ độ ở tâm vẽ lại. Cảm biến lọc làm mượt (trung bình tròn), giới hạn ~30 lần/giây bằng `Timer`, đẩy qua `ValueNotifier` nên **không dựng lại cả màn**; đạt "ổn định" khi dao động nhỏ trong ~1 giây thì mới cho Khóa (haptic nhẹ).
8. **Phân quyền:** khách vãng lai làm hết bước 1–3 và xem điểm (vì `analyze` công khai); khi bấm **Nhận tư vấn** mới mời đăng nhập. Đổi tài khoản thì xóa trạng thái tư vấn; nhà đã đo là dữ liệu của máy, giữ lại.
9. **Mua tư vấn:** theo nếp Kinh Dịch: đọc `entitlement` trước, hiện đúng nguồn trừ (`unlimited` / `membership_free` / `pack_credit` / `coins`), khóa nút khi đang chạy, không bấm hai lần, nói rõ "đã hoàn Xu" khi `refunded`. Dùng lại `showUnlockConfirmSheet` chung (BS-04).
10. **Dữ liệu cá nhân:** ngày sinh và giới tính **điền sẵn từ hồ sơ ngày sinh** (`core/birth`) nhưng hiển thị rõ để sửa được, và nói ngắn gọn "dùng để tính Cung Phi / 4 hướng hợp tuổi". Không gửi gì khi người dùng chưa vào bước phân tích.
11. **Hình ảnh theo web, đúng hệ thiết kế của app:** nền giấy dó, đỏ son và vàng đồng (cùng bảng màu "Mặt Đọc Di Sản" với phần còn lại của app), la bàn kem–đồng phẳng như web, khung / nút / chip lấy từ `core/widgets/heritage`. Không dùng nền tối gỗ gụ của PT-01 / PT-02 trong v15 (v15 và web khác nhau; đã chọn theo web). Hai công tắc ở đầu mọi phần; Phổ thông mặc định.

---

## 4. Các mốc

Kích cỡ: **S** nhỏ · **M** vừa · **L** lớn.

| Mốc | Việc | Cỡ | Xong khi |
|---|---|---|---|
| **P0** Hợp đồng dữ liệu | Lưu mẫu thật (`analyze` có / không ngày sinh, vài hướng và năm, 24 Sơn, `luu-nien`, `tables`, `entitlement` khách) vào `test/fixtures/phong_thuy/`; mô hình `PtAnalysis`, `PtEntitlement`, `PtAdvice`; ánh xạ lỗi (400/401/402/413/422/429/502, `refunded`); bảng 24 Sơn; công thức nhãn 9 góc và đánh giá phòng; hằng số văn bản (12 lỗi, 5 phòng, gợi ý, chú giải sao) | M | Test đọc JSON thật qua; 24 Sơn khớp server ở mọi độ; hai ví dụ `advise` cho cùng xếp loại |
| **P1** Khung | Repository + provider + `PtHubPage` (thanh 5 phần, chip điểm, hai công tắc, nội dung tạm), route `/phong-thuy`, nối trụ Phong Thủy ở trang chủ | S | Bấm từ trang chủ vào được, chuyển 5 phần được |
| **P2** Phần 1: La Kinh (kéo tay) | La bàn `CustomPainter` (mặt bake sẵn), kéo xoay + thanh trượt + ô độ + chip 8 hướng, Bắc/Nam trên, form hồ sơ nhà, cảnh báo sát ranh / Kiêm, gọi `analyze`, trạng thái chờ / lỗi / mất mạng | L | Kéo mượt; thấy "Tọa X · Hướng Y, Vận N" và điểm |
| **P4** Phần 2: 9 góc | Tóm tắt 4 hướng hợp tuổi, lưới 3×3, chi tiết ô (BS-08), gợi ý nhanh; Chuyên sâu có chú giải và khối Thần sát năm, cách cục, khuyến nghị | M | Chạm ô ra đúng chi tiết; số liệu khớp `analyze` |
| **P3** Cảm biến la bàn | Thư viện cảm biến (chọn và thử ở P0 / emulator), làm mượt, ngưỡng ổn định, gợi ý hiệu chuẩn (hình số 8) và đặt máy ngang, dự phòng khi không có la bàn, haptic khi chốt | M | Quay theo máy; máy không cảm biến vẫn dùng bằng tay |
| **P5** Phần 3: Đo phòng | 5 thẻ phòng, hướng dẫn cầm máy, la bàn mini (dùng lại cảm biến), Chốt / Xóa, thẻ xem trước theo góc đang chọn, bảng tổng hợp | L | Đo 5 phòng ra đúng xếp loại, gợi ý xoay, mẹo |
| **P6** Phần 4: 12 lỗi | Danh sách tích chọn, lọc, điểm độ thoáng sáng (từ `loanDauIssues` / `scores`), cách xử lý, nút sang phần 5 | S | Tích lỗi thì điểm cập nhật đúng |
| **P7** Phần 5: Tư vấn AI | Nhà đất / chung cư, biểu phí theo `entitlement`, mua combo, ô hỏi + gợi ý nhanh, `advise`, tách bài 4 phần, `refunded`, giới hạn nhịp, báo thông số đã đổi | L | Luồng mua và hiển thị chạy với bộ giả; không bấm đúp |
| **P8** Nhớ nhà + chia sẻ | Lưu nhà trên máy, nối "Đo Nhà" ở Kho Lưu Trữ / Sổ Mệnh, xuất ảnh báo cáo bằng `share_plus` | M | Thoát app mở lại còn nhà; chia sẻ ra ảnh |
| **P9** Hoàn thiện | Rà giật / nóng máy (la bàn, lưới, danh sách lỗi), màn hẹp 288/320/360 và chữ lớn, giảm chuyển động, đọc màn hình, dọn file dài, cập nhật `docs/viec-con-lai-cuoi-du-an.md` | S | Phân tích sạch, test qua, có báo cáo hiệu năng |

**Thứ tự đề xuất:** P0 → P1 → P2 → P4 → P3 → P5 → P6 → P7 → P8 → P9.
Lý do: P0–P4 cho một vòng khép kín *không cần cảm biến*: nhập hướng, khóa, thấy 9 góc và 4 hướng hợp tuổi.
Cảm biến (P3) làm ngay sau đó để thử riêng, vì là phần rủi ro thiết bị cao nhất. P5 dùng lại la bàn và cảm biến.
P7 làm sau cùng trong nhóm chức năng vì có Xu thật.

**Cách báo cáo mỗi mốc** (như Kinh Dịch): phân tích sạch, test qua, ảnh render tạm của từng màn ở 390 và 320 px, đặt cạnh ảnh web cùng phần để so, lời tóm tắt tiếng Việt, và nói rõ **chưa thử máy thật / máy chủ thật** (đặc biệt la bàn cảm biến, tư vấn AI).

---

## 5. Kiểm thử

- **Logic thuần:** bảng 24 Sơn đối chiếu server ở bước 0,5° và các ranh giới 7,5° / 352,5°; Vận từ năm xây (Tam Nguyên Cửu Vận); xếp loại 9 góc và 5 phòng (mọi tổ hợp có / không ngày sinh, có / không sao 5); gợi ý xoay (≤10° và >10°, hai phía); tách bài tư vấn 4 phần (có và không có đánh số); đọc JSON mẫu thật, kể cả vắng `cungPhi`.
- **Repository:** `http_mock_adapter`, mỗi route một adapter; các mã lỗi 400/401/402/413/422/429/502 và `refunded`.
- **Luồng mua:** bộ giả đếm số lần gọi `advise` / `purchase-pack5`, kiểm không bấm đúp, không gọi khi đang chạy, khách bấm thì được mời đăng nhập.
- **Trạng thái:** kéo la bàn không gọi mạng; đổi nhiều ô liên tiếp chỉ gọi `analyze` một lần (gộp), yêu cầu cũ bị huỷ; test đếm số lần dựng lại widget như đã làm cho thư viện 64 quẻ.
- **Widget:** từng bước ở 288 / 360 / 412 px không tràn; chữ lớn; trợ năng.
- **Không** có test nào gọi mạng thật.

---

## 6. Quyết định

**Đã chốt theo ý bạn (bám web và API):**
- Hình ảnh và cấu trúc theo web: 5 phần, hai công tắc, Bắc/Nam trên, Phổ thông/Chuyên sâu.
- Có cảm biến la bàn (kèm dự phòng kéo tay).
- Đánh giá phòng tính trên máy theo công thức web.
- Đúng 5 phòng như web và API.

**Còn lại, mặc định đề xuất (đổi được):**

| # | Câu hỏi | Mặc định nếu bạn không đổi |
|---|---|---|
| 1 | Lưu nhiều nhà (PT-05)? | **Bản đầu một nhà**; nhiều nhà để sau |
| 2 | Dùng `GET luu-nien/{year}` hay đọc `luuNien` trong `analyze`? | **Đọc trong `analyze`** (đã đủ), bỏ API riêng |
| 3 | Tự điền ngày sinh / giới tính từ hồ sơ? | **Có**, hiển thị rõ và sửa được |
| 4 | Giới hạn ô hỏi: 300 (web) hay 500 (tài liệu API)? | **300** cho đến khi backend xác nhận |
| 5 | Bài tư vấn: chữ thường hay có định dạng? | Cần xem **một bài thật** (bạn chạy trên tài khoản thử); trong lúc chờ, tách 4 phần có tiêu đề theo cách web |
| 6 | Banner quảng cáo ở đầu trang web: bỏ trong app? | **Bỏ** |

## 7. Rủi ro

- **Cảm biến la bàn:** điện thoại tầm thấp (như Joy 4) có thể thiếu từ kế hoặc nhiễu mạnh; emulator chỉ giả lập được. Cần dự phòng kéo tay và lời nhắc hiệu chuẩn; **chưa thể xác nhận độ chính xác nếu không thử máy thật**.
- **Công thức đánh giá phòng do tôi cài lại** từ mã web; nếu web đổi, app lệch. Chỉ có hai ví dụ trong tài liệu để đối chiếu. Nên có người am hiểu phong thủy duyệt trước khi phát hành.
- **Chữ giải thích sao, Du Niên, lỗi, mẹo phòng** lấy từ server / web, nhưng **bảng nhãn 9 góc và xếp loại phòng** là công thức, cần duyệt cùng chuyên gia.
- **Tài liệu API lệch thực tế** (`analyze` và `tables` trả khác mô tả, `userFocus` 300 so với 500): dựa vào mẫu thật, đọc lỏng, có test; cần hỏi backend để cập nhật tài liệu.
- **Hiệu năng la bàn trên máy yếu:** nếu vẫn nặng, hạ tần số cảm biến, bỏ chữ trong vòng quay, hoặc dùng mặt la bàn đơn giản khi bật giảm chuyển động.
- **Hình dạng bài tư vấn AI chưa biết chắc** (chuỗi `advice_for_homeowner`; web tách bằng cách tìm "1. Tiêu đề: nội dung"); gọi mới tốn Xu.
- **Máy chủ chập chờn** (502 đã gặp ở Kinh Dịch): `analyze` cần mạng; cần lời báo rõ và nút thử lại; có thể giữ kết quả lần trước để xem tạm.
- **Chưa kiểm chứng với tài khoản thật:** `entitlement` (đã đăng nhập), `advise`, `purchase-pack5`.

---

## Tiến độ

Chưa bắt đầu code. Khảo sát xong ngày 30/12/2026; hướng "bám web và API" đã chốt cùng ngày. Chờ bạn xác nhận 6 việc nhỏ ở mục 6 (hoặc cứ để mặc định) rồi bắt đầu P0.
