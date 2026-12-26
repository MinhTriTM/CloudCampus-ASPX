# Nghiên cứu EZYCLOUDX console GPU VM (27/12/2026)

Nguồn: https://www.ezycloudx.com/console/gpu-vm (chỉ đọc, không thuê/thanh toán).

## Mô hình đáng học cho CloudCampus

- **Ví trả trước Computing Point**: 1 CP = 1 VNĐ, nạp mệnh giá sẵn
  100k/200k/500k/1tr/2tr/5tr qua QR ngân hàng/ví điện tử, mã giảm giá,
  tùy chọn hóa đơn VAT, lịch sử giao dịch. CP không hoàn, không hết hạn.
- **Thẻ gói minh bạch**: badge lựa chọn tốt nhất/tối ưu, trạng thái
  Còn slot/Hết slot, location (vn-01..vn-04), tag NAS, giá giờ kèm giá
  gốc gạch + % giảm, giá Ngày/Tuần/Tháng, CPU/RAM/CUDA cores/SSD/Net,
  hệ điều hành. Bộ lọc Location/NAS/GPU, đếm số gói hiển thị.
- **Giá kỳ dài giảm sâu**: tháng giảm khoảng 41–55% so với nhân giá giờ.
  Thuê theo Giờ/Ngày/Tuần/Tháng, không theo phút.
- **Cảnh báo vận hành rõ**: tự động gia hạn trừ ví tới khi xóa máy,
  không hoàn thời gian chưa dùng, xóa máy là mất dữ liệu vĩnh viễn,
  Ubuntu không hợp game/render.
- **Kết nối máy**: Windows qua RDP, Parsec/Moonlight/Steam Link;
  NAS lưu bền vững mount ổ Z (Windows) hoặc /mnt/nas (Ubuntu).
- **Định vị theo mục đích**: RENDER-AI, DEV-AI, gaming; mỗi gói gắn cố
  định một hệ điều hành, không thư viện template.
- Sidebar console: Thuê GPU theo giờ, Thuê Docker GPU (sắp ra mắt),
  Quản lý GPU, Thanh toán, Lịch sử giao dịch, Giới thiệu bạn bè,
  Hướng dẫn, Hỗ trợ.

## Số liệu quan sát lúc xem

34 gói, 10 còn slot. Giá giờ tiêu biểu: RTX 4060 Ti 16GB 6.000đ,
RTX 5060 Ti 16GB 7.000–8.000đ, RTX 5070 12GB 10.000đ,
RTX 5080 16GB 16.000đ; hết slot: RTX 3090 24GB 9.000đ,
RTX 5090 32GB 25.000đ, RTX A6000 48GB 26.000đ. RAM 28–224GB,
SSD 600–3500GB, mạng 1Gbps.

## Áp dụng vào CloudCampus

1. Thẻ gói hiện trạng thái còn slot suy ra từ tài nguyên node trống.
2. Giá theo kỳ 1/3/6/12 tháng kèm mức giảm hiển thị rõ.
3. Ví nạp mệnh giá sẵn, lịch sử giao dịch, mã giảm giá.
4. Cảnh báo tự gia hạn/xóa dữ liệu khi hủy máy.
5. Gói GPU ghi VRAM/CUDA cores, location, NAS trong mô tả.
6. Trang hướng dẫn kết nối RDP/SSH và lưu trữ bền vững.
