# Đăng nhập Apple trên iOS

## Phần đã triển khai trong app

Nút Apple chỉ hiển thị trên iOS ở màn chào, đăng nhập và đăng ký.
App yêu cầu email và họ tên, nhận identity token và authorization code từ Apple,
rồi gọi backend để nhận phiên của ứng dụng. Hủy hộp thoại không hiển thị lỗi.
Debug, Release và Profile dùng Runner/RunnerProfile.entitlements.

## Hợp đồng API backend

Mã backend không nằm trong repository này. Người dùng xác nhận BE đã hoàn tất.
Ngày 16/11/2026 đã kiểm tra endpoint production: request rỗng trả HTTP 400
với message yêu cầu identityToken và authorizationCode; token/code giả trả HTTP 401
với message xác thực không hợp lệ hoặc hết hạn. Cấu trúc lỗi tương thích với app.
Chưa xác minh phản hồi thành công bằng thông tin Apple thật trên iPhone.

POST /api/auth/apple/ (theo base URL API đang cấu hình)

```json
{
  "identityToken": "Apple JWT",
  "authorizationCode": "single-use authorization code",
  "givenName": "An",
  "familyName": "Nguyễn"
}
```

Hai trường tên là tùy chọn: Apple chỉ trả tên trong lần cấp quyền đầu tiên.
Backend lưu tên lúc tạo tài khoản và không ghi đè bằng giá trị trống khi đăng nhập lại.
Email lấy từ token đã xác minh, không tin email do client tự khai báo.

Backend phải xác minh chữ ký bằng Apple JWKS, issuer https://appleid.apple.com,
audience com.tuvicuatoi.app, thời hạn token và dùng sub làm định danh Apple.
Đổi authorizationCode với Apple, xác minh token nhận lại cùng sub/audience;
không chỉ giải mã JWT. Code chỉ dùng một lần: từ chối dùng lại, không tự động
retry yêu cầu đăng nhập. Lưu refresh token mã hóa phía server để thu hồi quyền
khi xóa tài khoản, và xử lý trạng thái Apple thu hồi quyền.
Không tự gộp tài khoản có cùng email; liên kết phải có xác thực tài khoản hiện có.
Private key .p8 và client secret chỉ nằm trên backend, tuyệt đối không đưa vào app.
Luồng hiện dùng authorization code để chống sử dụng lại; chưa có API challenge nonce.

Phản hồi thành công giống /auth/google/:

```json
{
  "success": true,
  "token": "application-session-token",
  "user": {
    "id": "user-id",
    "email": "verified email or Apple relay address",
    "fullName": "Nguyễn An",
    "authProvider": "apple"
  }
}
```

Thất bại trả HTTP 400/401 với message tiếng Việt, không trả token/code vào log.

## Cấu hình và kiểm thử còn cần thực hiện

- Apple Developer: App ID com.tuvicuatoi.app bật Sign in with Apple, đúng team
  KMXZXQWPTD; cập nhật provisioning profile nếu không dùng automatic signing.
- Backend: cấu hình Team ID, Key ID và private key Sign in with Apple cho token exchange
  với client_id là Bundle ID của app iOS.
- Chạy flutter pub get, cài CocoaPods khi build, mở ios/Runner.xcworkspace.
- Kiểm thử trên iPhone: cấp quyền lần đầu, ẩn email, đăng nhập lại không có tên,
  hủy, lỗi mạng, đăng xuất, xóa tài khoản và thu hồi quyền Apple.
- Đã kiểm tra flutter analyze, 11 kiểm thử auth repository và build iOS Debug
  --no-codesign thành công. Đã nâng google_sign_in_ios lên ^6.4.0 để giải quyết
  xung đột GoogleSignIn/Firebase qua Swift Package Manager.
- Chưa kiểm thử build ký số hay đăng nhập thực trên thiết bị.

Tài liệu: https://pub.dev/packages/sign_in_with_apple
Apple: https://developer.apple.com/documentation/signinwithapplerestapi
