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

### P0 Hợp đồng dữ liệu ✅ xong (2026-12-30)

Chưa có màn hình; toàn bộ là logic thuần + test. **68 test mới đều qua, `dart analyze lib test` sạch.**
Chưa chạy trên máy thật và chưa gọi API có đăng nhập / tốn Xu (`advise`, `purchase-pack5`).

**Mẫu thật** (`test/fixtures/phong_thuy/`, 171 KB, lấy từ API công khai, dữ liệu mẫu cố định: sinh 1995-01-15, hướng 180° …):
8 mẫu `analyze` (đủ thông tin · không ngày sinh · nữ Vận 9 · Kiêm · Không Vong · Thế Quái · hướng Bắc · khớp ví dụ trong tài liệu), lỗi 400, 24 Sơn ở tâm, 48 điểm sát ranh (±0,3°),
Vận theo 9 mốc năm, `luu-nien/2026`, `tables`, `entitlement` khách. Tổng khoảng 100 lần gọi API công khai, cách nhau 250 ms.

**Mã mới** (`lib/features/phong_thuy/domain/`, mỗi file < 300 dòng):
| File | Nội dung |
|---|---|
| `pt_mountains.dart` | Bảng 24 Sơn (tên, chữ Hán, cung, hành, Nguyên Long, dấu, sao thay) |
| `pt_compass.dart` | `PtCompassReading.at(độ)`: Sơn hướng / tọa, lệch tâm, Kiêm, Không Vong, khuyến nghị Thế Quái; `ptVanForYear` |
| `pt_huyen_khong.dart` · `pt_luu_nien.dart` · `pt_cung_phi.dart` · `pt_analysis.dart` | Mô hình phản hồi `analyze` (9 cung, Lưu niên, Cung Phi + 8 Du Niên, lỗi Loan Đầu, 4 điểm), đọc an toàn khi thiếu |
| `pt_stars.dart` | 9 sao, trạng thái sao, độ tâm 8 cung, thứ tự ô lưới Bắc / Nam trên |
| `pt_grid_guidance.dart` | Nhãn 9 góc (Yên tĩnh · Tốt nhất · Tốt · Hợp học & làm · Bình thường) |
| `pt_room_rating.dart` · `pt_room_meta.dart` | Đánh giá phòng, gợi ý xoay, mẹo; chữ 5 phòng |
| `pt_loan_dau.dart` | 12 lỗi (chữ, mức độ, điểm trừ, nhóm lọc) và điểm "độ thoáng sáng" |
| `pt_request.dart` | Thông số gửi `analyze` / `advise` (bỏ trường trống, cắt ghi chú 300, tối đa 5 phòng) |
| `pt_entitlement.dart` · `pt_advice.dart` · `pt_advice_texts.dart` · `pt_error.dart` | Quyền lợi và Xu, tách bài tư vấn 4 phần, 6 gợi ý nhanh, ánh xạ lỗi 400/401/402/413/422/429/50x + `refunded` |

**Đã đối chiếu với máy chủ (đều khớp):**
- Bảng 24 Sơn ở 24 tâm; đọc la bàn tại chỗ ở 48 điểm sát ranh và 8 mẫu `analyze` (Sơn, lệch tâm, khoảng cách ranh, Kiêm, Không Vong, Thế Quái).
- Vận theo năm xây ở 9 mốc (1864, 1883, 1884, 2003, 2004, 2023, 2024, 2043, 2044).
- Điểm Loan Đầu tự tính = điểm máy chủ ở cả 8 mẫu; điểm tổng = 40% Loan Đầu + 35% Huyền Không + 25% Bát Trạch (hoặc 50/50 khi chưa có ngày sinh); điểm Bát Trạch theo hạng Du Niên (96 · 90 · 86 · 78 · 62 · 54 · 44 · 35).
- Điểm trừ, mức độ và chữ của từng lỗi Loan Đầu khớp phản hồi máy chủ.
- Phòng bếp 225° "Rất tốt (Diên Niên)" và phòng ngủ 180° "Nên điều chỉnh (Tuyệt Mệnh)" khớp `evaluatedRooms` trong ví dụ của tài liệu `advise`; gợi ý xoay "Tây Nam (~225°, lệch 45° về bên phải)" trùng điều thấy trên web.

**Phát hiện đổi hướng kế hoạch**
1. **Bản web chứa cả bộ máy tính** (la bàn, Vận, Cung Phi, điểm, xếp loại phòng) chạy trong trình duyệt. Vì vậy công thức không phải đoán: đã cài lại đúng và đối chiếu bằng test ở trên. Bảng 24 Sơn **không** cần sinh từ nhiều lần gọi nữa ngoài lần kiểm này.
2. **Đọc la bàn tại chỗ có đủ Kiêm / Không Vong**, nên cảnh báo "sát ranh giữa hai hướng" hiện tức thì khi kéo, không cần mạng.
3. **Lệch tài liệu API** (đọc theo mẫu thật, không theo tài liệu): `analyze` trả nhiều trường hơn nhiều; `tables` chỉ có `palaces` / `mountains24` dạng `{key, hanzi, label}`; `kiemMountain` là **chuỗi**, không phải đối tượng; khách nhận `nextChargeSource: "login_required"` (tài liệu ghi `guest`); `POST /luu-nien` không cần dùng vì `analyze` đã có `luuNien`.
4. **Một chỗ chưa xác nhận được:** ví dụ trong tài liệu `advise` ghi phòng khách 180° "Khá ổn", nhưng công thức của web cho "Nên điều chỉnh" (cung Ly có Ngũ Hoàng trong Lưu niên 2026). `evaluatedRooms` của chính ví dụ đó chỉ có bếp và phòng ngủ nên lời văn có thể viết tay. App theo công thức web; chỉ biết chắc bên nào đúng nếu gọi `advise` (tốn Xu) hoặc hỏi backend. Đã ghi chú trong test.

**Việc kế tiếp:** P1 (khung, route, repository, chuyển 5 phần, nối trang chủ). Cần bạn quyết cảm biến la bàn (thư viện) trước P3, chưa gấp.

### P1 Khung trang + route + repository ✅ xong (2026-12-30)

Bấm "Phong Thủy" ở 5 trụ cột trang chủ mở trang mới; chuyển được 5 phần, hai công tắc hoạt động. Nội dung từng phần còn là khung tạm (mô tả + nút sang phần kế) cho tới P2–P7.
Chưa chạy trên máy thật / máy ảo; chưa gọi API thật (repository chỉ kiểm bằng bộ giả của Dio).

| File | Nội dung |
|---|---|
| `data/phong_thuy_repository.dart` | `analyze`, `entitlement`, `advise` (**300 Xu**, timeout 90 s), `purchasePack5` (**1.200 Xu**); lỗi mạng/HTTP/`success:false` → `PtException`. Cố ý không có `luu-nien` / `tables` |
| `state/pt_hub_state.dart` + `presentation/providers/pt_hub_provider.dart` | 5 phần (`?part=la-kinh · ban-do · phong · loi · tu-van`), `PtViewMode`, `PtOrientation`; công tắc dùng chung cho mọi phần, mất khi rời trang |
| `widgets/pt_part_nav.dart` | Thanh 5 phần: đủ chỗ thì chia đều một hàng, màn hẹp / chữ lớn thì trượt ngang (ô rộng theo cỡ chữ, tự cuộn tới ô đang chọn) |
| `widgets/pt_toggles.dart` · `pt_view_toggles.dart` | Bắc trên / Nam trên (phần 1–2) và Phổ thông / Chuyên sâu (phần 1–3); phần 4–5 không có công tắc |
| `widgets/pt_hub_header.dart` | Dòng nhỏ + tiêu đề phần theo chế độ xem + chip điểm "77/100 · Nam" (ẩn tới khi có kết quả, P2) |
| `widgets/pt_part_placeholder.dart` | Khung tạm + nút "Xem Bản Đồ 9 Góc Nhà →" … như web |
| `pages/pt_hub_page.dart` | Trang: tự cuộn lên đầu khi đổi phần; nút Quay lại về phần mở đầu trước rồi mới rời trang |
| `app_router.dart`, `home_pillars.dart` | Route `/phong-thuy?part=…`, nối trụ cột Phong Thủy |

Test mới: `pt_repository_test.dart` (11) + `pt_hub_page_test.dart` (≈17: công tắc theo phần, giữ chế độ khi đổi phần, quay lại, `?part=`, chữ 1× và 1,6× ở 288/320/360/412 px, nhãn đọc màn hình) + 1 test trang chủ.
Lỗi tìm ra nhờ test: thanh trượt cao cố định 52 px bị tràn khi chữ lớn → cao theo cỡ chữ; tên phần bị cắt "…" ở màn 390 → thu chữ vừa ô.
Việc kế tiếp: P2 (vẽ La Kinh, nhập năm xây / xem / ngày sinh, gọi `analyze`, chip điểm thật).

### P2a La Kinh kéo tay ✅ xong (2026-12-30, theo ảnh La Kinh trên web người dùng gửi)

Phần 1 "La Kinh · Hướng nhà" đã có la bàn dùng được; **chưa có** form hồ sơ nhà (năm xây / năm xem / ngày sinh / giới tính) và chưa gọi `analyze` → đó là P2b.
Chưa thử trên máy thật; ảnh xem thử dựng bằng test ở 390 / 320 px.

- **La bàn** (`presentation/painters/`, `widgets/pt_compass_dial.dart`): vòng độ 360° (vạch 5°, số mỗi 30°) → 24 Sơn → 8 quái (ba vạch + tên) → tâm tối "HƯỚNG NHÀ · 134,5° · Mặt tiền … · Lưng nhà …". Sơn hướng tô đỏ son, Sơn tọa tô xanh rêu, hai quái chứa chúng tô nhạt hồng / xanh; kim đỏ chỉ mặt tiền. Chữ B·BẮC / Đ·ĐÔNG / N·NAM / T·TÂY quanh mặt.
- **Hiệu năng:** mặt tĩnh (vòng, tên Sơn, quái) nằm trong `RepaintBoundary` riêng, chỉ vẽ một lần cho mỗi cỡ + chiều; kéo chỉ vẽ lại lớp phủ (2 nan Sơn, 2 quái, kim) và chữ ở tâm. Rung nhẹ (`selectionClick`) mỗi khi kéo qua ranh sang Sơn khác. Chưa đo trên máy thật.
- **Điều khiển ngoài mặt:** thanh trượt 0–359,9°, ô nhập độ (nhận dấu phẩy / chấm, số sai thì trả lại), 8 chip hướng (lưới 2 cột; chữ lớn thì 1 cột). Chuyên sâu: chip kèm Sơn, tâm ghi "Tọa Càn · Hướng Tốn", chú giải "Thước đồng 360°".
- **Bắc trên / Nam trên:** cả mặt la bàn quay nửa vòng (chữ vẫn đọc xuôi), chạm đúng độ ở cả hai chiều.
- **Cảnh báo** theo đúng lời web: sát ranh giữa hai hướng (Không Vong), hơi lệch sang góc bên cạnh (Kiêm), Chuyên sâu có tên Sơn kiêm và số độ lệch.
- **Trợ năng:** la bàn là một điều khiển có nhãn, vuốt lên / xuống chỉnh ±1°.
- **Quyết định:** bỏ chữ Hán khỏi mặt la bàn vì font `Signs` của app không có chữ Hán của 24 Sơn (đã kiểm bằng bảng cmap); nếu muốn hiện chữ Hán cần thêm font CJK (nặng) hoặc dựa vào font hệ thống (không chắc có trên máy thấp).
- **Chưa có so với web:** hộp "đo bằng la bàn điện thoại" (P3).

Test mới: `pt_lakinh_test.dart` (27) — định dạng độ, hình học hai chiều, cảnh báo, chạm / kéo / chip / ô nhập / trợ năng, không tràn ở 288 / 360 / 412 px chữ 1× và 1,6×.

### P2b Hồ sơ nhà + gọi analyze + chip điểm ✅ xong (2026-12-30)

Phần 1 giờ đầy đủ như web: la bàn → thanh độ / chip → **năm xây, năm xem, ngày sinh, giới tính** (+ chế độ tinh bàn ở Chuyên sâu) → dòng trạng thái "Vận 8 · Hạ Quái". Chip "76/100 · Nam" hiện ở đầu trang mọi phần khi đã có kết quả.
Chưa chạy trên máy thật / máy chủ thật (test chỉ dùng bộ giả `FakePtRepository` trả mẫu `analyze_full`).

- **Gọi `analyze` tự động** (miễn phí, công khai): khi mở trang và mỗi khi số đo / hồ sơ đổi; gộp thay đổi dồn dập (chờ 500 ms sau lần chỉnh cuối), hủy lần gọi cũ, bỏ kết quả đến muộn, không gọi lại nếu thông số không đổi. Đang tính vẫn giữ kết quả cũ; lỗi thì bỏ kết quả cũ, báo lỗi + "Thử lại", la bàn vẫn dùng được.
- **Hồ sơ**: mặc định xây = năm nay − 5, xem = năm nay. Đã đăng nhập thì điền sẵn ngày sinh + giới tính từ hồ sơ bản mệnh (chỉ khi có đủ cả hai và người dùng chưa tự nhập). Ô năm có − / + và gõ trực tiếp, báo lỗi ngoài khoảng máy chủ nhận (xây 1864–2083, xem 1900–2199) và không đổi hồ sơ. Chọn ngày sinh bằng bảng bánh xe có sẵn của app; có nút "Xóa". Mới nhập một trong hai (ngày sinh / giới tính) thì nhắc nhập nốt.
- **Bài học**: `trachQuai` của máy chủ đã có chữ "trạch" ("Khảm trạch") nên không nối thêm.
- **Lỗi đã tránh**: trạng thái số đo / hồ sơ là `autoDispose` nên bị mất khi đổi phần; nay `ptAnalysisProvider` giữ sống chúng suốt thời gian ở trang.
- **Cần nhớ khi viết test**: mọi test chạm trang Phong Thủy phải ghi đè `phongThuyRepositoryProvider` bằng `FakePtRepository` và `ptAnalyzeDebounceProvider` = 0, nếu không sẽ gọi mạng thật.

File mới: `state/pt_profile_state.dart`, `state/pt_analysis_state.dart`, `providers/pt_analysis_provider.dart`, `widgets/pt_year_field.dart`, `pt_house_form.dart`, `pt_analysis_status.dart`. Test mới: `pt_analysis_flow_test.dart` (17), `pt_house_form_test.dart` (≈18), bộ giả `pt_fake_repository.dart`.
Việc kế tiếp: P4 Bản Đồ 9 Góc (đọc kết quả `analyze` đã có).

**P2b — chỉnh lại theo mẫu gọn của người dùng (2026-12-30):**
- Hàng độ: `[−] thanh trượt [+] [ô độ]` (− / + đổi 1°, vòng qua 0°/360°).
- 8 chip hướng viết tắt trên **một hàng** (B · ĐB · Đ · ĐN · N · TN · T · TB), nhãn đọc màn hình là tên đầy đủ "Đông Bắc (45°)". Chuyên sâu hoặc chữ lớn: xếp 4 × 2, mỗi chip hai dòng ("ĐB" / "Cấn 45°").
- Hồ sơ nhà: đủ ngày sinh + giới tính (điền sẵn từ tài khoản hoặc vừa nhập) thì thu gọn thành thẻ "15/01/1995, Nam · Xây 2021, xem cho năm 2026 · Sửa". Bấm Sửa mở form, bấm Xong thu lại; đang nhập thì form không tự đóng khi vừa chọn xong giới tính. Chế độ tinh bàn (Chuyên sâu) luôn hiện dưới thẻ.

**P2b — bảng "Thông tin nhà" (2026-12-30, theo ảnh minh họa của người dùng):** form nhập không còn nằm giữa trang. Trang chỉ có **thẻ tóm tắt** ("15/01/1995, Nam · Xây 2021, xem cho năm 2026 · Sửa"; khách chưa khai thì "Nhập ngày sinh để xem hướng hợp tuổi · Nhập"). Bấm thẻ mở bảng từ dưới lên (`widgets/pt_house_sheet.dart`, kiểu giấy cổ + viền vàng của app): tiêu đề + ✕, ngày sinh (+ "Lấy từ hồ sơ" khi đã đăng nhập và hồ sơ có đủ), giới tính, năm xây / năm muốn xem, nút đỏ son "Lưu và xem bản đồ".
- Bảng sửa trên **bản nháp**: chỉ khi Lưu mới ghi hồ sơ (một lần gọi phân tích duy nhất) rồi sang phần Bản Đồ 9 Góc; ✕ / vuốt xuống thì bỏ nháp.
- Nút Lưu tắt khi mới khai một trong hai (ngày sinh / giới tính) và có dòng nhắc; không khai gia chủ nào thì vẫn lưu được (chỉ năm).
- Hẹp (< 330 px) hoặc chữ lớn: hai ô năm xếp dọc.
- Chế độ tinh bàn (Chuyên sâu) vẫn nằm dưới thẻ, đổi ngay không qua bảng.

**P2b — chỉnh kiểu dáng bảng "Thông tin nhà" lần 2 (2026-12-30, theo ảnh minh họa):** nhãn viết hoa chữ đầu ("Ngày sinh của bạn", "Giới tính", "Năm xây, dọn vào ở", "Năm muốn xem"); ô ngày sinh là ô bo tròn thường (giá trị căn trái, icon lịch bên phải); giới tính là **hai nút rời** (Nam đỏ son đặc, Nữ ngà viền vàng); ô năm là ô bo tròn số căn trái, bên phải có cặp mũi tên tăng / giảm một năm (có nhãn trợ năng), bỏ nút − / +. Kiểm bằng ảnh dựng thử 390 px và 320 px (320 px hai ô năm xếp dọc).

### P3 Cảm biến la bàn điện thoại ✅ xong phần code (2026-12-30) — CHƯA thử máy thật
Người dùng báo la bàn chưa xoay theo hướng điện thoại: đúng, trước đó chỉ kéo tay (P3 chưa làm). Nay có thẻ **"Đo hướng thực tế bằng la bàn điện thoại"** dưới mặt La Kinh.
- **Thư viện:** `flutter_compass ^0.8.1` (Android: rotation-vector, dự phòng gia tốc + từ kế, có bù nghiêng; iOS: CLHeading). Không cần quyền Android. Đã dựng thử `flutter build apk --debug` thành công.
- **Cách dùng:** đứng ở cửa chính, quay mặt ra ngoài, cầm máy nằm ngang, đầu máy chỉ ra phía mặt tiền → bấm "Bật la bàn điện thoại" → cả mặt La Kinh xoay để hướng đo luôn ở đỉnh 12h (chữ ở tâm đứng yên) → bấm **Khóa hướng** (rung nhẹ, chốt chính xác 0,1°) hoặc **Dừng**. Kéo tay / thanh trượt / chip / ô độ thì tự thôi theo máy; chạm lên mặt la bàn khi đang đo bị bỏ qua.
- **Làm mượt + ổn định:** trung bình tròn (không nhảy qua 0°/360°); chỉ cập nhật số đo khi lệch ≥ 1° nên la bàn không rung và `analyze` không bị gọi theo nhiễu; "ổn định" = 1 giây gần nhất dao động ≤ 2° (chỉ để báo, vẫn Khóa được bất cứ lúc nào); hệ điều hành báo sai số ≥ 25° thì nhắc vẽ hình số 8.
- **Dự phòng:** máy không có la bàn / sau 4 giây không có mẫu / luồng lỗi → báo "Máy chưa đọc được la bàn…", nút "Thử lại", vẫn dùng tay. Tự tắt cảm biến khi rời phần La Kinh hoặc app xuống nền.
- **Hiệu năng:** giới hạn ~25 mẫu/giây ngay ở nguồn; mặt la bàn xoay bằng `AnimatedRotation` (chỉ đổi ma trận, không vẽ lại mặt); mặt tĩnh và lớp phủ vẫn trong `RepaintBoundary` riêng.
- **Lưu ý:** hướng đọc là Bắc **từ** (chưa hiệu chỉnh độ lệch từ ~ −1° đến −2° ở Việt Nam, giống cách web đo); độ chính xác phụ thuộc cảm biến máy (Joy 4 chưa kiểm).
- File mới: `data/pt_heading_source.dart`, `domain/pt_heading_filter.dart`, `state/pt_sensor_state.dart`, `providers/pt_sensor_provider.dart`, `widgets/pt_sensor_card.dart`; sửa `pt_compass_dial.dart`, `pt_part_lakinh.dart`. Test: `pt_sensor_test.dart` (16, dùng nguồn hướng giả).

**P2b — hai ô năm theo ảnh mới (2026-12-30):** ô trơn bo góc, số căn trái, **bỏ mũi tên tăng / giảm**; chạm vào ô là chọn cả số để gõ đè; hai ô cạnh nhau (chỉ xếp dọc khi rất hẹp < 270 px hoặc chữ lớn). Sửa lỗi ô bị **xám đen trên máy thật**: theme tối `MysticTheme.dark` tự tô nền mọi ô nhập, phải đặt `filled: false` (hoặc tự đặt `fillColor`) cho ô nhập trên nền giấy; đã có test dựng đúng theme này. Ảnh dựng thử từ nay dùng `MysticTheme.dark`.

### P4 Bản Đồ 9 Góc ✅ xong phần code (2026-12-30)
Phần 2 thay khung tạm bằng màn thật, theo bản web trên điện thoại: hai ô tóm tắt (4 hướng hợp tuổi · Hướng ngôi nhà; Chuyên sâu: Gia chủ & Mệnh lý · Vận, Tọa/Hướng) → lưới 3×3 (Bắc trên / Nam trên) → khối chi tiết ngay dưới lưới (mặc định cung mặt tiền, chạm ô khác thì đổi) → Chuyên sâu thêm "Thông Số Học Thuật & Thần Sát Năm" → "Gợi Ý Sắp Xếp Nhanh" / "Khuyến Nghị Phối Hợp Không Gian" → nút "Đo La Bàn Từng Phòng Riêng →".
- **Chọn theo web:** chi tiết hiện **ngay dưới lưới**, không dùng bottom sheet BS-08 của v15.
- **Gợi ý sắp xếp tự tính theo web** (`ptMapAdvice`), không dùng `conflictAdvice` của máy chủ (chữ máy chủ khác và không chia theo chế độ xem). Chữ chép nguyên từ web.
- **Khác web (nhỏ):** chưa nhập ngày sinh thì chạm ô tóm tắt để mở bảng "Thông tin nhà" (web chỉ nhắc "ở bước 1"); chú giải S/V/H/LN viết rõ; Sơn / Hướng tinh tô đỏ khi **đương vượng** (web điện thoại tô đỏ số 9 cố định, web máy tính tô theo trạng thái).
- File mới: `domain/pt_map_advice.dart`, `pt_map_texts.dart`, `providers/pt_map_provider.dart`, `widgets/pt_part_map.dart`, `pt_map_summary.dart`, `pt_map_grid.dart`, `pt_map_detail.dart`, `pt_map_notes.dart`. Test: `pt_map_test.dart` (luật gợi ý, lưới, chi tiết, hai chế độ, khách, đang tải / lỗi, không tràn 288–412 px × 1,0 / 1,6).
- Chưa thử trên máy thật / máy chủ thật.
Việc kế tiếp: P5 Đo từng phòng (dùng lại cảm biến la bàn).

### P5 Đo từng phòng ✅ xong phần code (2026-12-30)
Phần 3 thay khung tạm bằng màn thật, theo bản web trên điện thoại: tiêu đề + "Đã đo n/5 phòng" → 5 ô chọn phòng (bàn thờ cả hàng) → "Cách đo …" (bếp, bàn làm việc có lời nhắc nhiễu từ) → la bàn nhỏ (chạm / kéo, bước 0,5°) → thẻ đo bằng điện thoại → chỉnh tay (ô độ, thanh trượt, 8 hướng) → "Chốt hướng cho …" / "Xóa số đo" → thẻ đánh giá → bảng tổng hợp + "Xem tư vấn chi tiết theo n phòng đã đo →".
- **Đo phòng không đổi hướng nhà:** phòng chưa đo hiện theo hướng nhà; số chốt giữ khi đổi phần, rời trang thì mất (lưu lâu dài là P8).
- **Đánh giá tính tại máy** bằng `ptEvaluateRoom` (P0), không gọi thêm API. Số đã chốt có sẵn dạng `measuredRooms` (`ptRoomsProvider`.`measurements`) cho P7.
- **Cảm biến:** `ptRoomSensorProvider` riêng (cùng bộ lọc với hướng nhà); đổi phòng, chỉnh tay, đổi phần, app xuống nền đều tự tắt. Khác web (nhỏ): khi đang đo có nút "Chốt hướng" ngay trong thẻ cảm biến để khỏi phải cuộn; chạm lên la bàn khi đang đo bị bỏ qua (giống La Kinh).
- **Thêm so với web:** chưa có ngày sinh thì có dòng "Thêm ngày sinh để xem hợp tuổi →"; bấm một dòng ở bảng tổng hợp thì mở phòng đó và cuộn lên chỗ đo.
- File mới: `state/pt_rooms_state.dart`, `providers/pt_rooms_provider.dart`, `painters/pt_room_dial_painter.dart`, `widgets/pt_part_rooms.dart`, `pt_room_{selector,measure,dial,result,badges,summary}.dart`; tách `pt_chips.dart`, `pt_degree_field.dart`; sửa `pt_sensor_card.dart`, `pt_sensor_provider.dart`. Test: `pt_rooms_test.dart`.
- Chưa thử trên máy thật / máy chủ thật.
Việc kế tiếp: P6 12 lỗi không gian (loan đầu).

### P6 12 lỗi không gian ✅ xong phần code (2026-12-30)
Phần 4 thay khung tạm bằng màn thật, theo bản web trên điện thoại: tiêu đề (đổi theo Phổ thông / Chuyên sâu) → chip lọc (Tất cả · Đã chọn · Cửa & Gió 4 · Bếp & Nhà vệ sinh 3 · Ngủ & Bàn 5) → khung điểm độ thoáng sáng → 12 thẻ tích chọn (tích thì hiện "Cách xử lý") → nút "Nhận Tư Vấn Kiến Trúc Đời Thường →".
- **Điểm tính ngay tại máy** (`ptLoanDauScore`, trùng công thức máy chủ) nên mất mạng vẫn chấm được. Mã lỗi đã tích gửi kèm `analyze` (`loanDauIssueCodes`), nên điểm chung ở đầu trang và gợi ý ở Bản Đồ 9 Góc tính theo. Lỗi đã tích giữ khi đổi phần, rời trang thì mất (lưu lâu dài là P8).
- **Khác web (nhỏ):** chip lọc xuống dòng thay vì cuộn ngang; thẻ đã tích ghi thêm "Trừ N điểm thoáng sáng"; có thanh minh họa điểm và dòng nhắc điểm ngay trên nút cuối trang; khung điểm giữ nguyên chiều cao để danh sách không nhảy khi tích.
- **Sửa lỗi có sẵn:** đổi thông số rồi đổi lại trong lúc chờ 0,5 giây thì lần gọi cũ vẫn chạy và đè kết quả sai; nay bỏ lần gọi đang chờ (có test).
- File mới: `providers/pt_loan_dau_provider.dart`, `widgets/pt_part_issues.dart`, `pt_issue_header.dart`, `pt_issue_card.dart`. Test: `pt_issues_test.dart`.
- Chưa thử trên máy thật / máy chủ thật.
Việc kế tiếp: P7 Tư vấn AI (tốn 300 Xu mỗi lượt: chỉ chạy bộ giả trong test, không gọi thật).

### P7 Tư vấn AI ✅ xong phần code (2026-12-30) — CHƯA gọi `advise` / `purchase-pack5` thật
Phần 5 thay khung tạm bằng màn thật: tiêu đề → **Thông tin gửi kèm** (4 dòng bấm được: hướng nhà, số đo phòng, lỗi bố cục, gia chủ) → biểu phí theo quyền lợi + nút Combo → Nhà mặt đất / Căn hộ chung cư → ô hỏi 300 ký tự + 6 gợi ý (2 cột) → nút nhận tư vấn → bài 4 phần + "Sao chép bài tư vấn".
- **Luồng trả phí:** chưa đăng nhập thì sang đăng nhập rồi quay lại đúng phần này; đã đăng nhập thì hiện bảng xác nhận (giá, số dư còn lại, thông số gửi đi) và **chỉ trừ Xu khi bấm nút chính**. Thiếu Xu thì dẫn sang nạp. Một lần chỉ một yêu cầu; mất mạng / quá giờ thì **không tự gửi lại**, báo có thể đã trừ Xu và đọc lại số dư.
- **Giữ dữ liệu trong phiên app** (khác P5 / P6 trước đây): hướng nhà, hồ sơ, số đo phòng, lỗi đã tích, ghi chú và bài tư vấn còn nguyên khi rời trang rồi vào lại, hoặc đi đăng nhập. Đăng xuất / đổi tài khoản thì xoá hết (`pt_account_scope.dart`). Tắt app thì mất (lưu lâu dài là P8).
- **Đăng nhập phải dùng `context.go`:** đã thử bằng router thật, mở chồng bằng `push` thì lúc đang đăng nhập router đẩy về màn chờ rồi về trang chủ.
- **Sửa bảng xác nhận dùng chung** (`heritage_confirm_sheet.dart`): chữ to hoặc máy thấp thì nội dung cuộn, hai nút luôn trong màn (trước đó tràn, không bấm được).
- Khách cũng đọc được biểu phí (`entitlement` công khai).
- File mới: `providers/pt_account_scope.dart`, `pt_advisor_provider.dart`, `pt_entitlement_provider.dart`, `state/pt_advisor_state.dart`, `pt_entitlement_state.dart`, `presentation/pt_advisor_actions.dart`, `widgets/pt_part_advisor.dart`, `pt_advisor_{card,context,pricing,form,submit}.dart`, `pt_advice_view.dart`. Xoá `pt_part_placeholder.dart`. Test: `pt_advisor_test.dart` (bộ giả `FakePtWalletRepository`).
- **Chưa biết chắc:** định dạng một bài tư vấn thật (app tách theo dòng trống + "1. Tiêu đề: nội dung" như web); giới hạn ô hỏi 300 (web) hay 500 (tài liệu API). Cần bạn chạy thử một lượt thật (300 Xu) nếu muốn kiểm.
Việc kế tiếp: P8 lưu nhà + liên kết Kho Lưu Trữ / Sổ Mệnh + ảnh chia sẻ.
