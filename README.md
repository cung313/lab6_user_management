# Lab 6 - Flutter User Management + ASP.NET Core Web API JWT

## 1. Mục tiêu
- Backend: ASP.NET Core Web API, JWT Authentication, Role Authorization.
- Frontend: Flutter Android app.
- Vai trò:
  - `Admin`: xem danh sách user, thêm, sửa, xóa.
  - `User`: đăng nhập và xem hồ sơ cá nhân.

## 2. Tài khoản seed sẵn
- Admin: `admin` / `Admin@123`
- User: `user` / `User@123`

## 3. Chạy backend
```bash
cd backend/UserMicroservice.Api
dotnet restore
dotnet run --urls http://localhost:5197
```

Sau đó mở Swagger:
- http://localhost:5197/swagger

## 4. Chạy Flutter
Nếu thư mục Flutter chưa có platform files đầy đủ, tạo app chuẩn rồi chép đè `lib`, `pubspec.yaml`, `AndroidManifest.xml`:
```bash
flutter create user_management_app
```

Sau đó thay các file bằng source trong `flutter/user_management_app`.

Chạy:
```bash
cd flutter/user_management_app
flutter pub get
flutter run
```

## 5. Lưu ý Android Emulator
Flutter app gọi API qua:
```dart
http://10.0.2.2:5197/api
```
`10.0.2.2` là địa chỉ đặc biệt của Android Emulator để truy cập localhost trên máy tính host.

## 6. Endpoint chính
- `POST /api/auth/login`
- `GET /api/auth/me`
- `GET /api/users` - Admin only
- `POST /api/users` - Admin only
- `PUT /api/users/{id}` - Admin only
- `DELETE /api/users/{id}` - Admin only

## 7. Kiểm tra nhanh
### Login admin
```json
POST /api/auth/login
{
  "username": "admin",
  "password": "Admin@123"
}
```

### Login user
```json
POST /api/auth/login
{
  "username": "user",
  "password": "User@123"
}
```

## 8. Cấu trúc tổng quát
### Backend
- Controllers: nhận request
- Dtos: dữ liệu vào/ra
- Models: entity database
- Data: DbContext + Seeder
- Services: tạo JWT

### Flutter
- models: parse JSON
- services: gọi API, lưu token
- screens: login, admin dashboard, user home
- widgets: dialog form thêm/sửa user
