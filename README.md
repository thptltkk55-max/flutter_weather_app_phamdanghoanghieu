# Flutter Weather App

Đây là ứng dụng thời tiết được xây dựng bằng Flutter, dùng OpenWeatherMap API để hiển thị thời tiết hiện tại, dự báo, tìm kiếm thành phố, lấy vị trí hiện tại và hỗ trợ cache offline.

## Mục tiêu bài lab

- Tích hợp RESTful API trong Flutter.
- Xử lý JSON và model dữ liệu.
- Lập trình bất đồng bộ với `Future`, `async` và `await`.
- Quản lý trạng thái bằng Provider.
- Xử lý quyền vị trí.
- Cache dữ liệu offline.
- Thiết kế UI theo trạng thái thời tiết.

## Chức năng chính

- Hiển thị thời tiết hiện tại.
- Hiển thị nhiệt độ, cảm giác thực, độ ẩm, gió, áp suất, tầm nhìn, mây.
- Tìm kiếm thành phố.
- Lấy thời tiết theo vị trí hiện tại.
- Dự báo theo giờ.
- Dự báo chi tiết.
- Lưu tìm kiếm gần đây.
- Lưu thành phố yêu thích tối đa 5.
- Cache offline bằng SharedPreferences.
- Pull-to-refresh.
- Cài đặt Celsius/Fahrenheit.
- Cài đặt định dạng giờ 12h/24h.
- Loading và error state.
- Giao diện light theme đồng bộ toàn app.

## Công nghệ sử dụng

- Flutter
- Dart
- Provider
- HTTP
- OpenWeatherMap API
- Geolocator
- Geocoding
- SharedPreferences
- flutter_dotenv
- cached_network_image
- intl
- connectivity_plus

## Screenshots

### Screenshot 1 - HomeScreen: Thời tiết hiện tại và dữ liệu cache

![Screenshot 1](screenshots/z7834011037296_243e2a13815adf1cf9239ee5de59d8ec.jpg)

### Screenshot 2 - SearchScreen: Tìm kiếm, yêu thích và lịch sử gần đây

![Screenshot 2](screenshots/z7834012278059_4770c20bb97f43543279da024ff20178.jpg)

### Screenshot 3 - ForecastScreen: Dự báo chi tiết theo giờ

![Screenshot 3](screenshots/z7834390821495_20aa598343b5f8f7c7aaca041aea507c.jpg)

### Screenshot 4 - SettingsScreen: Đổi đơn vị nhiệt độ và định dạng giờ

![Screenshot 4](screenshots/z7834393087954_9cdd9adcd61d058080090dee5d1e4b74.jpg)

### Screenshot 5 - SearchScreen: Error state khi không tìm thấy thành phố

![Screenshot 5](screenshots/z7834398967016_ff18106cc109a8856b0d205cdd20236c.jpg)

### Screenshot 6 - SearchScreen: Danh sách thành phố yêu thích và tìm kiếm gần đây

![Screenshot 6](screenshots/z7834400718710_51ac8d1873431028a766c18190390dbc.jpg)

## Video demo

Video demo: [Link](https://drive.google.com/file/d/1ZAe9rkTA_Y5ImilgzQ5Rc1KULv4HiWBu/view?usp=sharing)

## Cấu trúc thư mục

```text
lib/
  config/
  models/
  providers/
  screens/
  services/
  utils/
  widgets/
  main.dart
screenshots/
test/
.env.example
README.md
pubspec.yaml
```

- `lib/config/`: cấu hình API và các hằng số liên quan.
- `lib/models/`: model dữ liệu thời tiết và dự báo.
- `lib/providers/`: quản lý state bằng Provider.
- `lib/screens/`: các màn hình chính của ứng dụng.
- `lib/services/`: xử lý API, vị trí, cache, kết nối mạng.
- `lib/utils/`: theme, định dạng ngày giờ và helper UI.
- `lib/widgets/`: các widget dùng lại trong nhiều màn hình.
- `screenshots/`: ảnh minh họa giao diện app.
- `test/`: kiểm thử cơ bản của Flutter.

## Hướng dẫn cài đặt và chạy project

### Bước 1: Clone project

```bash
git clone <repository-url>
cd weatherapp
```

### Bước 2: Cài đặt dependencies

```bash
flutter pub get
```

### Bước 3: Cấu hình OpenWeatherMap API key

1. Đăng ký tài khoản và tạo API key tại OpenWeatherMap.
2. Copy file `.env.example` thành file `.env`.
3. Mở file `.env` và thay placeholder bằng API key cá nhân của bạn.
4. Không đưa file `.env` lên GitHub hoặc vào file nộp công khai.

### Bước 4: Chạy ứng dụng

```bash
flutter run
```

### Bước 5: Build APK debug

```bash
flutter build apk --debug
```

File APK debug sau khi build nằm tại:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## Ghi chú bảo mật API key

- API key thật chỉ được lưu trong file `.env` trên máy cá nhân.
- Ứng dụng đọc API key bằng `flutter_dotenv`.
- Không hardcode API key trong file Dart.
- Không đưa API key thật vào README, screenshots hoặc video demo.
- File `.env.example` chỉ dùng để hướng dẫn cấu hình biến môi trường.
- `.gitignore` đã bỏ qua `.env`, `*.env`, `.dart_tool/` và `build/`.

