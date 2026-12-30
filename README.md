# niri-rice

Rice tông hồng cho **Niri + Noctalia 5 + Alacritty** trên CachyOS, cài bằng một lệnh, có sao lưu và khôi phục.

> Trạng thái: mới kiểm thử giả lập, **chưa xác nhận trên máy thật**.

## Có gì

| Phần | Thay đổi |
|---|---|
| Niri | gaps 12, viền hồng, bo góc, đổ bóng, độ rộng cột 1/3, 1/2, 2/3 |
| Noctalia | thanh trên nổi, trong mờ; màu `Rosé Pine` |
| Alacritty | trong suốt, bảng màu hồng |
| Terminal | mở dạng cửa sổ nổi ở góc trái trên |
| fastfetch | logo nhỏ, 7 dòng thông tin, vừa cửa sổ nhỏ |
| Hình nền | `pink_cherry.jpg`, tải về khi cài |

## Yêu cầu

Niri (có hỗ trợ `include`), Noctalia 5 (viết theo tài liệu 5.8.0), Alacritty, `curl`.

## Cài đặt

```bash
git clone https://github.com/danhlt04/niri-rice.git
cd niri-rice
bash install.sh
```

Đăng xuất rồi đăng nhập lại.

**Lưu ý:** `alacritty.toml` bị thay cả file. Cấu hình cũ được lưu vào `~/rice-saoluu/`.

## Khôi phục

```bash
bash install.sh restore
```

Trả về bản sao lưu **cũ nhất** (trạng thái trước lần cài đầu).

## Thanh bar hoặc màu không đổi?

Cài đặt chỉnh trong giao diện Noctalia (`~/.local/state/noctalia/settings.toml`) được ưu tiên hơn file cấu hình.

## Kiểm thử

```bash
python -m unittest discover -s tests
```

## Nguồn tham khảo

Bảng màu, bố cục và hình nền lấy cảm hứng từ [noclueatthis/niri-noctalia-dotfiles](https://github.com/noclueatthis/niri-noctalia-dotfiles). Hình nền không nằm trong repo này.
