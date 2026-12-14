# Con trỏ anime cho Windows

Chọn một trong **7 bộ** dưới đây. Mỗi bộ có đủ 17 con trỏ cho các thao tác như chọn liên kết, nhập văn bản, kéo cửa sổ và chờ tải.

| Tên trong danh sách Scheme | Kiểu | Xem trước | Thư mục cài đặt |
| --- | --- | --- | --- |
| **Solo Leveling Animated** | Động | [GIF](./Solo-Leveling-Animated/Cursor-Preview.gif) | [Solo-Leveling-Animated](./Solo-Leveling-Animated/) |
| **Nobita Bounce** | Động | [GIF](./Nobita-Bounce/Animation-Preview.gif) | [Nobita-Bounce](./Nobita-Bounce/) |
| Detective Conan Animated | Động và tĩnh | [GIF](./Detective-Conan-Animated/Animation-Preview.gif) | [Detective-Conan-Animated](./Detective-Conan-Animated/) |
| Detective Conan | Tĩnh | [PNG](./Detective-Conan-Cursors/Preview.png) | [Detective-Conan-Cursors](./Detective-Conan-Cursors/) |
| Doraemon & Friends | Tĩnh | [PNG](./Doraemon-Cursors/Preview.png) | [Doraemon-Cursors](./Doraemon-Cursors/) |
| Doraemon Gadget Club Animated | Động và tĩnh | [GIF](./Doraemon-Gadget-Club-Animated/Animation-Preview.gif) | [Doraemon-Gadget-Club-Animated](./Doraemon-Gadget-Club-Animated/) |
| Doraemon Gadget Club | Tĩnh | [PNG](./Doraemon-Gadget-Club/Preview.png) | [Doraemon-Gadget-Club](./Doraemon-Gadget-Club/) |

## Cài đặt hoặc cập nhật

1. Trên GitHub, chọn **Code → Download ZIP** rồi **giải nén** vào một thư mục mới.
2. Mở thư mục của bộ bạn muốn dùng và nhấp đúp vào **`Install.cmd`**. Chạy bằng tài khoản Windows thường dùng, không cần quyền quản trị.
3. Đợi cửa sổ cài đặt đóng. Bộ vừa cài sẽ được áp dụng ngay. Nếu cửa sổ báo thiếu file, hãy giải nén lại toàn bộ bộ trỏ rồi chạy lại.

**Nếu đã cài bản cũ và con trỏ bị mất sau khi tắt máy**, hãy chạy lại `Install.cmd` của bộ yêu thích từ bản mới một lần. Sau đó, khởi động lại máy và đăng nhập vào cùng tài khoản để kiểm tra.

## Giữ con trỏ sau khi đăng nhập

Trình cài lưu các file vào `%LOCALAPPDATA%\<tên thư mục bộ trỏ>` và đặt bộ vừa cài làm lựa chọn hiện tại. Bạn có thể xóa thư mục đã giải nén sau khi cài. Hãy giữ thư mục trong `%LOCALAPPDATA%`.

Trình cài cũng tắt tùy chọn cho phép theme Windows đổi con trỏ và thêm một mục khởi động chung tên `AnimeCursorRefresh`. Mỗi lần đăng nhập, mục này chạy PowerShell một lần để nạp lại con trỏ đang chọn rồi thoát.

## Đổi bộ hoặc về mặc định

1. Nhấn **Win + R**, nhập `main.cpl` rồi nhấn **Enter**.
2. Mở tab **Pointers**. Trong **Scheme**, chọn bộ đã cài theo tên trong bảng hoặc chọn **Windows Default (system scheme)** để về mặc định.
3. Bấm **Apply → OK**. Lần đăng nhập sau sẽ dùng lựa chọn này.

Để ngừng tự nạp, mở **Task Manager → Startup apps**, chọn **AnimeCursorRefresh** và bấm **Disable**. Nếu muốn cho phép theme thay đổi con trỏ trở lại, bật **Allow themes to change mouse pointers** trong tab **Pointers** nếu có. Bạn cũng có thể chạy hai lệnh sau trong PowerShell để gỡ mục tự nạp và cho phép theme đổi con trỏ.

```powershell
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name AnimeCursorRefresh -ErrorAction SilentlyContinue
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes' -Name ThemeChangesMousePointers -Value 1
```

## Hiệu ứng nhấp chuột của Solo Leveling

Trong thư mục đã giải nén `Solo-Leveling-Animated`, nhấp đúp vào `Start-Click-Effect.cmd` để bật hiệu ứng. Để tắt, nhấp chuột phải vào biểu tượng **Solo Leveling - Shadow Click** ở khay hệ thống rồi chọn **Exit click effect**. Hiệu ứng này chạy riêng và cần bật lại sau khi đăng nhập.
