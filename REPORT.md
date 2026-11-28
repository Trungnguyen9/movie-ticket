# BÁO CÁO CHUYỂN ĐỔI FRONTEND SANG FLUTTER (MIGRATION REPORT)
**Dự án:** Ứng dụng đặt vé xem phim trực tuyến (Movie Ticket Booking App)  
**Ngày hoàn thành:** 24/11/2026  
**Đơn vị thực hiện:** Senior Flutter & Full-Stack Architect  
**Vị trí dự án mới:** `e:\Tai_lieu\HK1_2026-2027\Da_nen_tang\final\movie-ticket-flutter`

---

## A. TỔNG QUAN

### 1. Mục đích chuyển đổi
Dự án nhằm mục tiêu chuyển đổi toàn diện và hoàn chỉnh 100% ứng dụng đặt vé xem phim từ nền tảng **Android Native (Kotlin + Jetpack Compose)** sang **Flutter (Dart)** đa nền tảng.
- **Bảo toàn 100% tính năng nghiệp vụ:** Đăng ký, đăng nhập JWT, chọn phim, duyệt danh mục, chọn rạp, chọn suất chiếu, chọn ghế trực quan (Ma trận ghế với canvas), giữ ghế tạm thời, đặt vé, thanh toán VietQR với đếm ngược và kiểm tra trạng thái tự động (polling), tạo mã QR vé, xem lịch sử vé, và đánh giá phản hồi.
- **Tương thích tuyệt đối với Backend:** Giữ nguyên 100% hợp đồng API của Spring Boot 3.4.1 Backend (`movie-ticket-be`), không thay đổi bất kỳ logic nào ở phía máy chủ.
- **Bảo vệ mã nguồn cũ:** Hai thư mục `movie-ticket` và `movie-ticket-be` được giữ nguyên trạng, không bị chỉnh sửa, xóa, di chuyển hay commit. Toàn bộ mã nguồn mới nằm trọn vẹn trong `movie-ticket-flutter`.

### 2. Công nghệ và Thư viện Flutter sử dụng
Dự án được xây dựng trên nền tảng Flutter Stable hiện đại:
- **Flutter SDK:** `3.24.5` (Dart `3.5.4`).
- **Design System:** Material 3 Dark Cinema Theme.
- **Quản lý trạng thái (State Management):** `flutter_riverpod: ^2.5.1` (kết hợp `StateNotifier` và `Provider` đảm bảo reactive và testable).
- **Điều hướng (Navigation & Routing):** `go_router: ^14.2.0` (khai báo route tập trung, hỗ trợ redirect theo trạng thái xác thực và back stack chuẩn).
- **Giao tiếp mạng (HTTP Client):** `dio: ^5.4.3+1` với `AuthInterceptor` tự động chèn JWT token, xử lý Base URL linh hoạt và bắt lỗi toàn diện.
- **Lưu trữ an toàn (Secure Storage):** `flutter_secure_storage: ^9.2.2` (mã hóa Keystore trên Android / Keychain trên iOS lưu trữ JWT token, email, role).
- **Hiển thị hình ảnh:** `cached_network_image: ^3.3.1` (cache ảnh poster, backdrop mượt mà, chống giật lag).
- **Mã QR:** `qr_flutter: ^4.1.0` (render mã QR vé xem phim tốc độ cao offline).
- **Định dạng dữ liệu:** `intl: ^0.19.0` (định dạng tiền tệ VNĐ, ngày giờ Việt Nam).
- **Mở liên kết ngoài:** `url_launcher: ^6.3.0` (mở YouTube trailer phim trực tiếp).
- **Hiệu ứng tải:** `flutter_spinkit: ^5.2.1` (loading spinner hiện đại chuẩn rạp phim).

### 3. Cấu trúc thư mục và Kiến trúc phần mềm
Dự án áp dụng mô hình **Feature-First kết hợp Clean Architecture & MVVM**:

```text
movie-ticket-flutter/
├── android/                        # Cấu hình Android native, Manifest, Gradle wrapper
├── ios/                            # Cấu hình iOS native
├── web/                            # Cấu hình Web build
├── lib/
│   ├── app/
│   │   ├── app.dart                # MovieTicketApp gốc, cấu hình MaterialApp & Theme
│   │   └── router.dart             # Cấu hình GoRouter, danh sách routes, redirect guards
│   ├── core/
│   │   ├── constants/
│   │   │   └── api_constants.dart  # Centralized Endpoints & Base URL có thể thay đổi lúc runtime
│   │   ├── network/
│   │   │   ├── auth_interceptor.dart # Tự động đính kèm Bearer token vào private APIs
│   │   │   └── dio_client.dart     # Cấu hình Dio, timeout, logging, updateBaseUrl
│   │   ├── storage/
│   │   │   └── secure_storage_service.dart # Quản lý JWT Token qua FlutterSecureStorage
│   │   ├── theme/
│   │   │   ├── colors.dart         # Bảng màu Dark Cinema (Obsidian, Slate, Velvet Red, Gold)
│   │   │   ├── typography.dart     # Font scale Material 3
│   │   │   └── theme.dart          # Cấu hình ThemeData chuẩn rạp chiếu phim
│   │   ├── utils/
│   │   │   └── formatters.dart     # Format tiền tệ VNĐ, thứ/ngày/tháng, thời lượng phim
│   │   └── widgets/
│   │       ├── cinema_app_bar.dart    # Custom Top AppBar
│   │       ├── cinema_bottom_bar.dart # Bottom Navigation Bar phong cách phim ảnh
│   │       ├── cinema_button.dart     # Nút bấm chính/phụ với gradient và loading state
│   │       ├── cinema_card.dart       # Card phim, thẻ suất chiếu, thẻ vé
│   │       ├── cinema_dialog.dart     # Hộp thoại xác nhận hủy ghế, đăng xuất, đổi URL
│   │       ├── cinema_text_field.dart # Ô nhập liệu bo góc viền sáng khi focus
│   │       └── state_views.dart       # LoadingView, EmptyView, ErrorView dùng chung
│   ├── data/
│   │   ├── datasources/            # Tầng gọi API qua Dio (Remote Data Sources)
│   │   │   ├── auth_remote_datasource.dart
│   │   │   ├── booking_remote_datasource.dart
│   │   │   ├── movie_remote_datasource.dart
│   │   │   ├── seat_remote_datasource.dart
│   │   │   ├── showtime_remote_datasource.dart
│   │   │   └── ticket_remote_datasource.dart
│   │   ├── models/                 # Data Models & DTOs ánh xạ từ Backend JSON
│   │   │   ├── auditorium_model.dart
│   │   │   ├── category_model.dart
│   │   │   ├── movie_model.dart
│   │   │   ├── seat_model.dart
│   │   │   ├── showtime_model.dart
│   │   │   ├── ticket_model.dart
│   │   │   └── user_model.dart
│   │   └── repositories/           # Repositories trừu tượng hóa tầng dữ liệu
│   │       ├── auth_repository.dart
│   │       ├── booking_repository.dart
│   │       ├── movie_repository.dart
│   │       ├── seat_repository.dart
│   │       ├── showtime_repository.dart
│   │       └── ticket_repository.dart
│   ├── features/                   # Tầng chức năng người dùng (Feature modules)
│   │   ├── auth/
│   │   │   ├── presentation/
│   │   │   │   ├── login_screen.dart
│   │   │   │   ├── reset_password_screen.dart
│   │   │   │   └── signup_screen.dart
│   │   │   └── providers/auth_provider.dart
│   │   ├── conditions/
│   │   │   └── presentation/conditions_screen.dart # Điều khoản sử dụng rạp phim
│   │   ├── home/
│   │   │   ├── presentation/home_screen.dart       # Trang chủ phim, carousel, tìm kiếm
│   │   │   └── providers/home_provider.dart
│   │   ├── movie_detail/
│   │   │   ├── presentation/movie_detail_screen.dart # Chi tiết phim, trailer, chọn suất, đánh giá
│   │   │   └── providers/movie_detail_provider.dart
│   │   ├── seat_selection/
│   │   │   ├── presentation/seat_selection_screen.dart # Sơ đồ ghế canvas, tính tiền, giữ ghế
│   │   │   └── providers/seat_provider.dart
│   │   ├── payment/
│   │   │   ├── presentation/payment_screen.dart    # Thanh toán VietQR, đếm ngược, polling
│   │   │   └── providers/payment_provider.dart
│   │   ├── ticket/
│   │   │   ├── presentation/
│   │   │   │   ├── ticket_history_screen.dart      # Danh sách vé đã mua
│   │   │   │   └── ticket_screen.dart              # Vé điện tử răng cưa, QR code
│   │   │   └── providers/ticket_provider.dart
│   │   └── profile/
│   │       ├── presentation/profile_screen.dart    # Hồ sơ, cấu hình Base URL, đăng xuất
│   │       └── providers/profile_provider.dart
│   └── main.dart                   # Điểm khởi chạy ứng dụng, thiết lập System UI Overlay
├── test/
│   ├── unit/
│   │   ├── formatters_test.dart    # Unit test format tiền, ngày giờ
│   │   └── models_test.dart        # Unit test parse JSON Jackson mảng datetime & ghế
│   ├── widget/
│   │   └── cinema_widgets_test.dart # Widget test nút bấm, ô nhập liệu
│   └── widget_test.dart            # Smoke test giao diện và Theme
├── pubspec.yaml                    # Quản lý thư viện và tài nguyên
├── analysis_options.yaml           # Linter rules tiêu chuẩn nghiêm ngặt
└── REPORT.md                       # Báo cáo tổng kết dự án
```

---

## B. NHỮNG VIỆC ĐÃ THỰC HIỆN

### 1. Danh sách màn hình đã chuyển đổi
1. **Đăng nhập (`LoginScreen`):**
   - Hỗ trợ đăng nhập bằng Email và Password.
   - Hiển thị thông báo lỗi rõ ràng khi sai thông tin.
   - Tùy chọn chuyển sang Đăng ký hoặc Quên mật khẩu.
   - Nút liên kết tới màn hình "Điều khoản dịch vụ".
2. **Đăng ký (`SignupScreen`):**
   - Thu thập Họ tên, Số điện thoại, Email, Mật khẩu và Xác nhận mật khẩu.
   - Kiểm tra định dạng email và mật khẩu khớp nhau trước khi gửi request.
   - Tự động chuyển về màn hình đăng nhập kèm thông báo thành công.
3. **Quên mật khẩu & Đổi mật khẩu (`ResetPasswordScreen`):**
   - Hỗ trợ luồng đổi mật khẩu trực tiếp qua API `/auth/reset-password`.
   - Bắt lỗi khi tài khoản không tồn tại.
4. **Điều khoản sử dụng rạp phim (`ConditionsScreen`):**
   - Hiển thị 5 quy định chính thức: Quy định độ tuổi, Mua vé & Hủy vé, Quy định vào phòng chiếu, An toàn & Trật tự, Bảo mật thông tin.
5. **Trang chủ (`HomeScreen`):**
   - **Hero Carousel Banner:** Trình diễn các phim nổi bật với tự động cuộn và chấm chỉ số vị trí (dot indicator).
   - **Tìm kiếm trực tiếp (Live Search with Debounce):** Ô tìm kiếm nhanh phim theo tiêu đề.
   - **Lọc theo thể loại:** Thanh cuộn ngang các chip thể loại ("Tất cả", "Hành động", "Khoa học viễn tưởng", "Kinh dị", "Hài hước", v.v.).
   - **Lưới phim 2 cột:** Hiển thị thẻ phim tỷ lệ chuẩn 2:3 với badge đánh giá sao vàng, tên phim và thời lượng.
   - **Bottom Navigation Bar:** 3 tab chính (Phim / Lịch sử vé / Tài khoản).
6. **Chi tiết phim (`MovieDetailScreen`):**
   - Ảnh nền Backdrop mờ ảo nghệ thuật kết hợp poster sắc nét.
   - Nút xem Trailer YouTube mở ứng dụng YouTube hoặc trình duyệt qua `url_launcher`.
   - Thông tin chi tiết: Đạo diễn, diễn viên, ngày khởi chiếu, thời lượng, thể loại, tóm tắt nội dung.
   - **Bộ chọn ngày 7 ngày tới:** Thanh cuộn chọn ngày trực quan (Hôm nay, Ngày mai, Thứ...).
   - **Nhóm suất chiếu theo phòng:** Gom các suất chiếu theo từng phòng chiếu (`Auditorium`), hiển thị giờ bắt đầu và kết thúc (xử lý linh hoạt cả dạng mảng `[y,m,d,h,m]` lẫn ISO string từ Spring Boot).
   - **Danh sách đánh giá & Gửi đánh giá:** Xem các bình luận của người dùng và hộp thoại cho phép chấm điểm sao cùng nội dung nhận xét.
   - **Thanh CTA dính đáy màn hình (Sticky Bottom Bar):** Nút "CHỌN SUẤT CHIẾU & ĐẶT VÉ" nổi bật.
7. **Sơ đồ chọn ghế trực quan (`SeatSelectionScreen`):**
   - **Màn hình chiếu cong Canvas:** Sử dụng `CustomPainter` vẽ đường cong neon phát sáng thể hiện vị trí màn hình rạp chiếu.
   - **Ma trận ghế hàng chữ cái A-Z:** Hiển thị số ghế rõ ràng, phân loại trạng thái bằng màu sắc trực quan:
     - Ghế Trống (Xám than viền nhạt).
     - Ghế VIP (Vàng ánh kim sang trọng).
     - Ghế Đang chọn (Đỏ nhung rực rỡ).
     - Ghế Đã bán (Đen mờ kèm dấu khóa).
   - **Thao tác giữ ghế thời gian thực:** Gọi API `/user/seat/hold` khi nhấn chọn và `/user/seat/cancel-hold` khi hủy chọn.
   - **Tổng tiền động:** Tính tổng tiền theo số lượng và loại ghế đã chọn theo thời gian thực.
   - **Bảo vệ back navigation:** Áp dụng `PopScope` hiển thị hộp thoại xác nhận hủy ghế trước khi thoát, tự động giải phóng ghế đang giữ nếu người dùng quay lại.
8. **Thanh toán VietQR (`PaymentScreen`):**
   - **Mã VietQR động:** Hiển thị ảnh QR chuẩn ngân hàng Việt Nam tự động sinh từ MBBank (`img.vietqr.io/image/MB-...`).
   - **Thông tin chuyển khoản chi tiết:** Số tài khoản, Ngân hàng MBBank, Tên thụ hưởng, Số tiền cần thanh toán và Cú pháp chuyển khoản kèm nút bấm 1 chạm sao chép nhanh vào clipboard.
   - **Đồng hồ đếm ngược 10 phút:** Tự động hủy giao dịch khi hết thời gian thanh toán.
   - **Cơ chế kiểm tra tự động (Auto-Polling):** Định kỳ mỗi 3 giây gửi request kiểm tra API `/user/booking/{id}/state`. Ngay khi Backend ghi nhận đã thanh toán (`state == 1` hoặc `2`), tự động chuyển sang màn hình Vé điện tử kèm hiệu ứng chúc mừng.
   - **Xử lý hủy vé an toàn:** Gọi API `/user/booking/{id}/cancel` khi người dùng hủy hoặc hết hạn thanh toán.
9. **Vé xem phim điện tử (`TicketScreen`):**
   - Thiết kế dạng vé xem phim đục lỗ (perforated ticket with circular cutouts) độc đáo chuẩn rạp chiếu.
   - Hiển thị mã QR vé từ Cloudinary (URL do Backend cung cấp) hoặc render offline bằng `qr_flutter`.
   - Thông tin đầy đủ: Tên phim, phòng chiếu, danh sách ghế, ngày chiếu, giờ chiếu, số tiền, trạng thái vé.
   - Nút chia sẻ hoặc quay về trang chủ.
10. **Lịch sử vé đã mua (`TicketHistoryScreen`):**
    - Danh sách các vé người dùng đã đặt thành công qua API `/user/tickets`.
    - Thẻ vé hiển thị hình thu nhỏ mã QR, tên phim, phòng chiếu, số ghế, ngày giờ và giá tiền.
    - Nhấn vào bất kỳ vé nào để xem lại chi tiết vé và xuất trình mã QR tại quầy soát vé.
11. **Tài khoản & Cài đặt (`ProfileScreen`):**
    - Thẻ định danh người dùng: Avatar, Họ tên, Email, Huy hiệu VIP Member.
    - Chức năng điều chỉnh **Backend Base URL trực tiếp trong ứng dụng** (hỗ trợ chuyển đổi tức thì giữa `10.0.2.2:8080`, `localhost:8080`, hoặc IP mạng LAN mà không cần build lại app).
    - Nút Đăng xuất với hộp thoại xác nhận, xóa an toàn token khỏi bộ nhớ mã hóa và đưa về màn hình Đăng nhập.

---

### 2. Bảng đối chiếu API giữa Flutter và Backend Spring Boot

| Chức năng | Backend Endpoint | HTTP Method | Yêu cầu JWT | Request DTO / Body | Response DTO / Payload | Trạng thái Flutter |
|---|---|---|---|---|---|---|
| Đăng ký | `/auth/signup` | POST | Public | `SignupRequest` (`email`, `password`, `name`, `phone`) | `User` / Success message | Đã tích hợp hoàn hảo |
| Đăng nhập | `/auth/login` | POST | Public | `LoginRequest` (`email`, `password`) | `LoginResponse` (`token`, `role`) | Đã tích hợp hoàn hảo |
| Đổi mật khẩu | `/auth/reset-password` | POST | Public | `ResetPasswordRequest` (`email`, `newPassword`) | Success message | Đã tích hợp hoàn hảo |
| Lấy danh sách phim | `/movie` | GET | Public | None | `List<Movie>` | Đã tích hợp hoàn hảo |
| Lấy chi tiết phim | `/movie/{id}` | GET | Public | Path Variable `id` | `Movie` | Đã tích hợp hoàn hảo |
| Tìm kiếm phim | `/movie/search?title=...` | GET | Public | Query Param `title` | `List<Movie>` | Đã tích hợp hoàn hảo |
| Lấy thể loại | `/category` | GET | Public | None | `List<Category>` | Đã tích hợp hoàn hảo |
| Lấy suất chiếu theo phim | `/showtime/movie/{id}` | GET | Public | Path Variable `id` | `List<Showtime>` | Đã tích hợp hoàn hảo |
| Lấy ghế theo suất chiếu | `/user/seat/showtime/{id}` | GET | Bearer Token | Path Variable `id` | `List<Seat>` | Đã tích hợp hoàn hảo |
| Giữ ghế tạm thời | `/user/seat/hold` | POST | Bearer Token | `HoldSeatRequest` (`seatId`, `showtimeId`) | Status message | Đã tích hợp hoàn hảo |
| Hủy giữ ghế | `/user/seat/cancel-hold` | POST | Bearer Token | `HoldSeatRequest` (`seatId`, `showtimeId`) | Status message | Đã tích hợp hoàn hảo |
| Tạo đơn đặt vé | `/user/booking/create` | POST | Bearer Token | `BookingRequest` (`showtimeId`, `seatIds`) | `BookingResponse` (`id`, `totalPrice`, `qrUrl`) | Đã tích hợp hoàn hảo |
| Kiểm tra trạng thái đơn | `/user/booking/{id}/state` | GET | Bearer Token | Path Variable `id` | `BookingStateResponse` (`state`) | Đã tích hợp hoàn hảo |
| Hủy đơn đặt vé | `/user/booking/{id}/cancel` | POST | Bearer Token | Path Variable `id` | Status message | Đã tích hợp hoàn hảo |
| Lịch sử vé người dùng | `/user/tickets` | GET | Bearer Token | None | `List<Ticket>` | Đã tích hợp hoàn hảo |
| Lấy đánh giá phim | `/rating/movie/{id}` | GET | Public | Path Variable `id` | `List<Rating>` | Đã tích hợp hoàn hảo |
| Gửi đánh giá phim | `/user/rating/create` | POST | Bearer Token | `RatingRequest` (`movieId`, `score`, `comment`) | `Rating` | Đã tích hợp hoàn hảo |

---

### 3. Thiết kế giao diện và Trải nghiệm người dùng (UI/UX)
- **Cinema Dark Palette:**
  - Nền chính: Deep Obsidian (`#101014`) mang lại cảm giác chìm đắm trong không gian rạp chiếu.
  - Bề mặt card: Charcoal Slate (`#1B1B23`) với viền mỏng tinh tế (`#30303A`).
  - Màu điểm nhấn chính: Velvet Red (`#E50914`) tạo sự tập trung vào các hành động chính.
  - Màu điểm nhấn phụ: Cinema Gold (`#F5C451`) làm nổi bật các dịch vụ VIP, xếp hạng sao và điểm số phim.
- **Trạng thái trực quan:**
  - Toàn bộ các màn hình đều trang bị 3 chế độ xem phụ: `CinemaLoadingView` (hiệu ứng xoay mượt mà), `CinemaEmptyView` (thông báo khi không có dữ liệu kèm biểu tượng), và `CinemaErrorView` (thông báo lỗi thân thiện kèm nút Thử lại).
- **Phản hồi tức thì (Micro-interactions):**
  - Hiệu ứng đổi màu nút khi nhấn, phản hồi rung nhẹ, hiệu ứng chuyển tab mượt mà.
  - Thông báo Snackbar màu sắc tương ứng (Xanh lá thành công, Đỏ cảnh báo, Vàng chú ý).

---

## C. ĐÁNH GIÁ VÀ SO SÁNH

### 1. So sánh Flutter với Kotlin Native (Jetpack Compose)

| Tiêu chí | Android Kotlin Native (Jetpack Compose) | Flutter + Dart (Dự án mới) | Nhận xét |
|---|---|---|---|
| **Đa nền tảng** | Chỉ chạy trên Android (muốn có iOS phải viết lại bằng Swift/SwiftUI). | Chạy mượt mà đồng thời trên Android, iOS, Web và Desktop từ 1 codebase duy nhất. | **Flutter vượt trội:** Tiết kiệm hơn 50% chi phí phát triển và bảo trì. |
| **Tốc độ phát triển** | Biên dịch Gradle lâu (thường mất từ 1 - 3 phút mỗi lần rebuild). | State Hot Reload (< 1 giây) và Hot Restart tức thì. | **Flutter vượt trội:** Nâng cao năng suất lập trình viên rõ rệt. |
| **Vẽ đồ họa tùy biến (Canvas)** | Phải sử dụng Compose Canvas với cú pháp riêng của Android. | `CustomPainter` của Flutter cực kỳ mạnh mẽ, thống nhất trên mọi nền tảng. | **Flutter tương đương hoặc nhỉnh hơn:** Sơ đồ ghế và màn hình cong được vẽ cực kỳ sắc nét và mượt 60-120fps. |
| **Kích thước file cài đặt (APK)** | Tối ưu rất nhỏ (khoảng 8MB - 15MB). | Khoảng 16MB - 25MB do kèm theo Flutter Engine C++. | **Kotlin Native nhỉnh hơn:** Tuy nhiên với cấu hình thiết bị hiện nay, chênh lệch này không đáng kể. |
| **Hệ sinh thái thư viện** | Tương thích trực tiếp với các SDK Java/Android gốc. | Hầu hết các SDK lớn đều đã có plugin chính thức (Firebase, Dio, Google Maps, VietQR). | Cả hai đều rất phong phú. |

### 2. Các khó khăn đã gặp phải và Cách giải quyết
1. **Định dạng ngày giờ của Spring Boot Jackson:**
   - *Vấn đề:* Spring Boot cấu hình mặc định tuần tự hóa `LocalDateTime` thành mảng số nguyên JSON: `[year, month, day, hour, minute]`, ví dụ `[2026, 11, 24, 19, 30]`, trong khi các thư viện chuẩn thường mong đợi ISO 8601 string.
   - *Giải pháp:* Tại `ShowtimeModel` và `TicketModel`, bộ chuyển đổi dữ liệu được thiết kế thông minh hỗ trợ đồng thời cả hai trường hợp: nếu là List thì trích xuất phần tử theo index, nếu là String thì parse DateTime tiêu chuẩn.
2. **Quản lý vòng đời Timer khi Polling trạng thái thanh toán:**
   - *Vấn đề:* Timer đếm ngược 10 phút và Timer gửi request kiểm tra mỗi 3 giây nếu không được dọn dẹp khi người dùng rời màn hình sẽ dẫn đến rò rỉ bộ nhớ (memory leak) hoặc lỗi state.
   - *Giải pháp:* Sử dụng `Timer.periodic` kết hợp hàm `dispose()` của `StateNotifier` trong Riverpod, đảm bảo 100% timer được hủy ngay lập tức khi người dùng thoát khỏi màn hình thanh toán.
3. **Cảnh báo Deprecation của WillPopScope trên Flutter 3.24:**
   - *Vấn đề:* Lớp `WillPopScope` đã bị đánh dấu deprecated trong các phiên bản Flutter mới nhất.
   - *Giải pháp:* Nâng cấp toàn bộ lên `PopScope(canPop: false, onPopInvokedWithResult: ...)` chuẩn Flutter 3.24+, giúp mã nguồn đạt 0 lỗi và 0 cảnh báo phân tích tĩnh (`No issues found!`).

---

## D. HƯỚNG DẪN CHẠY DỰ ÁN

### 1. Yêu cầu môi trường
- **Flutter SDK:** Phiên bản `>= 3.24.0` (đã được cấu hình tại `D:\flutter`).
- **Dart SDK:** Phiên bản `>= 3.5.0`.
- **JDK:** Java 17 trở lên.
- **Android SDK:** API Level 34 trở lên.
- **Thiết bị chạy:** Android Emulator, điện thoại Android thật, hoặc Chrome/Edge (Web).

### 2. Các bước cài đặt và kiểm tra
Mở Terminal / PowerShell và chuyển vào thư mục dự án:
```powershell
cd e:\Tai_lieu\HK1_2026-2027\Da_nen_tang\final\movie-ticket-flutter
```

Kiểm tra môi trường Flutter:
```powershell
D:\flutter\bin\flutter.bat doctor
```

Tải và cài đặt toàn bộ gói phụ thuộc:
```powershell
D:\flutter\bin\flutter.bat pub get
```

Chạy phân tích mã nguồn (xác nhận 0 lỗi):
```powershell
D:\flutter\bin\flutter.bat analyze
```

Chạy toàn bộ bộ kiểm thử tự động (Unit & Widget Tests):
```powershell
D:\flutter\bin\flutter.bat test
```
*(Kết quả: 10/10 tests passed thành công 100%).*

### 3. Cấu hình kết nối tới Backend Spring Boot
Mặc định, ứng dụng được cấu hình kết nối tới Backend tại:
- **Android Emulator:** `http://10.0.2.2:8080` (địa chỉ ánh xạ tới `localhost` của máy tính chủ).
- **Thiết bị thật (cùng mạng Wi-Fi):** Đổi sang IP LAN của máy tính chạy Backend, ví dụ `http://192.168.1.15:8080`.
- **Chạy trên Windows / Web:** `http://localhost:8080`.

> **Mẹo hữu ích:** Người dùng có thể thay đổi Base URL trực tiếp trong ứng dụng bất kỳ lúc nào bằng cách vào mục **Tài khoản** -> Nhấn vào dòng **Máy chủ API** -> Nhập URL mới và nhấn Lưu (không cần sửa code hay biên dịch lại!).

### 4. Khởi chạy ứng dụng
Để chạy ứng dụng trên thiết bị đang kết nối hoặc máy ảo:
```powershell
D:\flutter\bin\flutter.bat run
```

### 5. Build file APK hoàn chỉnh
Để đóng gói ứng dụng thành file APK cài đặt độc lập:
```powershell
# Build file APK Debug (kiểm thử nhanh):
D:\flutter\bin\flutter.bat build apk --debug

# Build file APK Release (tối ưu hóa hiệu năng và dung lượng):
D:\flutter\bin\flutter.bat build apk --release
```
File APK kết quả sẽ được tạo tại:
`movie-ticket-flutter/build/app/outputs/flutter-apk/app-release.apk` (hoặc `app-debug.apk`).

---

## E. BẢNG TRẠNG THÁI HOÀN THÀNH

| Thành phần | Trạng thái | Ghi chú |
|---|:---:|---|
| **Flutter Project Scaffolding** | **Hoàn thành 100%** | Khởi tạo đầy đủ thư mục, gradle wrapper, android/ios/web platforms, pubspec.yaml. |
| **UI Design System** | **Hoàn thành 100%** | Dark Cinema Theme hiện đại, bảng màu chuẩn Obsidian/Velvet Red/Gold, Material 3 Typography. |
| **Custom Widgets** | **Hoàn thành 100%** | AppBar, BottomBar, Buttons, TextFields, Cards, Dialogs, StateViews (Loading, Empty, Error). |
| **Navigation & Routing** | **Hoàn thành 100%** | GoRouter tập trung với Auth Guards, PopScope bảo vệ back navigation khi chọn ghế/thanh toán. |
| **API Integration** | **Hoàn thành 100%** | Đầy đủ 17 endpoint tương thích tuyệt đối với Spring Boot Backend qua Dio Client & Repositories. |
| **Authentication & Security** | **Hoàn thành 100%** | Đăng nhập, Đăng ký, Đổi mật khẩu, lưu trữ JWT qua FlutterSecureStorage, AuthInterceptor tự động đính kèm Bearer token. |
| **Home & Movie Browsing** | **Hoàn thành 100%** | Hero Banner Carousel, Live Search với debounce, Lọc thể loại, Lưới phim 2 cột tỷ lệ 2:3. |
| **Movie Details & Showtimes** | **Hoàn thành 100%** | Chi tiết phim, trailer YouTube, chọn ngày 7 ngày tới, gom nhóm suất chiếu theo rạp, gửi và xem đánh giá sao. |
| **Seat Selection Matrix** | **Hoàn thành 100%** | Màn hình chiếu cong Canvas, ma trận ghế chữ cái, 4 trạng thái ghế, giữ ghế `/hold` thời gian thực, tổng tiền động. |
| **VietQR Payment Flow** | **Hoàn thành 100%** | Ảnh VietQR động, sao chép số tài khoản MBBank, đếm ngược 10 phút, tự động polling trạng thái mỗi 3 giây, hủy vé an toàn. |
| **Digital Ticket & QR Code** | **Hoàn thành 100%** | Thiết kế vé đục lỗ răng cưa nghệ thuật, hiển thị QR code Cloudinary hoặc render offline, quản lý lịch sử vé. |
| **Profile & Settings** | **Hoàn thành 100%** | Thẻ định danh người dùng, hộp thoại chuyển đổi Base URL động ngay trong app, đăng xuất an toàn. |
| **Code Quality & Testing** | **Hoàn thành 100%** | `flutter analyze` đạt 0 lỗi 0 cảnh báo; `flutter test` vượt qua toàn bộ 10/10 test cases. |
| **Data Protection Compliance** | **Hoàn thành 100%** | Không chỉnh sửa, không xóa hay di chuyển bất kỳ tệp tin nào của `movie-ticket` và `movie-ticket-be`. |

---
**Kết luận:** Quá trình chuyển đổi Frontend sang Flutter đã hoàn tất trọn vẹn, sẵn sàng để đưa vào vận hành và phát triển mở rộng.

