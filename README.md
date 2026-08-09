# advanced-databases — Hệ thống Quản lý Thư viện (SQL Server)

Đồ án môn **Cơ sở dữ liệu nâng cao** — Nhóm 13 — thiết kế và triển khai cơ sở dữ liệu **Hệ thống Quản lý Thư viện** bằng T-SQL trên Microsoft SQL Server. Repo chứa script CSDL đầy đủ (bảng, ràng buộc, view, stored procedure, trigger, dữ liệu mẫu) cùng tài liệu báo cáo đồ án.

## Mục lục

- [Nội dung repo](#nội-dung-repo)
- [Mô hình dữ liệu](#mô-hình-dữ-liệu)
- [Các đối tượng CSDL](#các-đối-tượng-csdl)
- [Yêu cầu môi trường](#yêu-cầu-môi-trường)
- [Cài đặt & chạy thử](#cài-đặt--chạy-thử)
- [Một số truy vấn nghiệp vụ tiêu biểu](#một-số-truy-vấn-nghiệp-vụ-tiêu-biểu)
- [Đóng góp](#đóng-góp)

## Nội dung repo

```
advanced-databases/
├── Nhom13_HeThongQuanLyThuVien.sql    # Script T-SQL đầy đủ: tạo CSDL, bảng, ràng buộc,
│                                        # dữ liệu mẫu, view, stored procedure, trigger
├── Nhom13_HeThongQuanLyThuVien.docx    # Báo cáo đồ án (bản Word)
└── Nhom13_HeThongQuanLyThuVien.pdf     # Báo cáo đồ án (bản PDF)
```

## Mô hình dữ liệu

CSDL tên `QLThuVien_Nhom13` gồm các bảng chính:

| Bảng | Mô tả |
|---|---|
| `THELOAI` | Thể loại sách |
| `NHAXUATBAN` | Nhà xuất bản |
| `TACGIA` | Tác giả |
| `DAUSACH` | Đầu sách (thông tin chung: tên, ISBN, thể loại, NXB, năm XB) |
| `DAUSACH_TACGIA` | Bảng trung gian N–N giữa đầu sách và tác giả |
| `SACH` | Từng bản sao vật lý của một đầu sách (mã vạch, tình trạng, trạng thái) |
| `BANDOC` | Bạn đọc / độc giả |
| `NHANVIEN` | Nhân viên thư viện (thủ thư, quản trị viên, ban quản lý) |
| `PHIEUMUON` | Phiếu mượn sách |
| `CT_PHIEUMUON` | Chi tiết phiếu mượn (từng bản sao được mượn trong phiếu, ngày trả, tiền phạt) |
| `NhatKySach` | Bảng nhật ký (được trigger tự tạo) ghi log các thao tác trên bảng `SACH` |

Quan hệ đáng chú ý:
- `DAUSACH` 1–N `SACH` (một đầu sách có nhiều bản sao)
- `DAUSACH` N–N `TACGIA` qua `DAUSACH_TACGIA`
- `PHIEUMUON` 1–N `CT_PHIEUMUON`, mỗi chi tiết gắn với một `SACH` cụ thể

## Các đối tượng CSDL

**View**
- `vw_TraCuuSach` — tra cứu sách
- `vw_SachDangMuon` — danh sách sách đang được mượn
- `vw_BaoCaoTienPhat` — báo cáo tiền phạt
- `vw_PhieuQuaHan` — phiếu mượn quá hạn chưa trả

**Stored Procedure** (một số tiêu biểu)
- `sp_ThemDauSach`, `sp_ThemBanSaoSach`, `sp_ThemTheLoai`, `sp_ThemNhaXuatBan`, `sp_ThemTacGia`, `sp_GanTacGiaChoDauSach` — thêm dữ liệu danh mục
- `sp_TimKiemSach` — tìm kiếm sách
- `sp_LapPhieuMuon`, `sp_TraSach`, `sp_GiaHanPhieuMuon`, `sp_HuyPhieuMuon` — nghiệp vụ mượn/trả sách
- `sp_CapNhatTrangThaiThe`, `sp_KiemTraSoSachDangMuon` — quản lý bạn đọc
- `sp_TinhTongTienPhatBanDoc`, `sp_ThongKeLuotMuonTheoDauSach`, `sp_ThongKePhatBangTam`, `sp_ThongKeLuotMuon_Cursor`, `sp_BaoCaoQuaHan` — thống kê, báo cáo
- `sp_CapNhatPhieuQuaHan_Cursor`, `sp_DongBoTrangThaiSach_Cursor` — xử lý hàng loạt bằng cursor

**Trigger** (9 trigger minh hoạ AFTER INSERT / UPDATE / DELETE)
- Tự động cập nhật trạng thái sách khi có chi tiết phiếu mượn mới
- Kiểm tra trạng thái thẻ bạn đọc khi lập phiếu mượn
- Ghi nhật ký (`NhatKySach`) khi nhập bản sao sách mới
- Ghi log khi cập nhật/xoá thông tin bạn đọc
- Tự tính tiền phạt khi cập nhật ngày trả thực tế
- Kiểm soát các thao tác xoá trên `PHIEUMUON` và `SACH`

**Ràng buộc dữ liệu đáng chú ý**
- `CHECK` cho định dạng email, trạng thái sách (`Có sẵn`, `Đang mượn`, `Bị mất`, `Hư hỏng`, `Ngưng sử dụng`), tình trạng vật lý, trạng thái thẻ bạn đọc, vai trò nhân viên
- `UNIQUE` cho ISBN, mã vạch sách, email bạn đọc, tên đăng nhập nhân viên
- Index hỗ trợ tra cứu: `IX_DAUSACH_TenSach`, `IX_DAUSACH_ISBN`, `IX_SACH_TrangThai`, `IX_PHIEUMUON_HanTra`

**Dữ liệu mẫu**: script tự sinh dữ liệu mẫu cho tất cả các bảng (8 thể loại, 6 NXB, 15 tác giả, 30 đầu sách, 30 bản sao, 30 bạn đọc, 3 nhân viên, 30 phiếu mượn) để có thể chạy thử ngay các view/procedure.

## Yêu cầu môi trường

- **Microsoft SQL Server** 2017 trở lên (hoặc SQL Server Express/LocalDB)
- **SQL Server Management Studio (SSMS)** hoặc **Azure Data Studio** để chạy script

## Cài đặt & chạy thử

1. Clone repository:
   ```bash
   git clone https://github.com/danngoc6789-boop/advanced-databases.git
   ```
2. Mở file `Nhom13_HeThongQuanLyThuVien.sql` bằng SSMS/Azure Data Studio, kết nối tới SQL Server instance của bạn.
3. Chạy toàn bộ script (**Execute**). Script sẽ:
   - Xoá CSDL `QLThuVien_Nhom13` nếu đã tồn tại và tạo lại từ đầu
   - Tạo toàn bộ bảng, ràng buộc, index
   - Sinh dữ liệu mẫu
   - Tạo các view, stored procedure, trigger
4. Sau khi chạy xong, có thể thử ngay các truy vấn nghiệp vụ ở cuối script hoặc gọi các stored procedure, ví dụ:
   ```sql
   EXEC sp_TimKiemSach @TuKhoa = N'mẫu';
   SELECT * FROM vw_PhieuQuaHan;
   ```

> ⚠️ Script bắt đầu bằng `DROP DATABASE` nếu CSDL đã tồn tại — hãy chắc chắn bạn không chạy nhầm trên môi trường có dữ liệu thật.

## Một số truy vấn nghiệp vụ tiêu biểu

Script đã bao gồm sẵn các truy vấn mẫu ở phần cuối, ví dụ:
- Tra cứu sách còn sẵn theo tên/ISBN
- Danh sách sách đang mượn kèm thông tin bạn đọc
- Lịch sử mượn – trả của một bạn đọc
- Thống kê tổng tiền phạt theo từng bạn đọc
- Top sách được mượn nhiều nhất
- Các đầu sách có lượt mượn từ mức trung bình trở lên (dùng subquery)

## Đóng góp

Đây là đồ án học phần (Nhóm 13 — Cơ sở dữ liệu nâng cao). Nếu làm việc nhóm, vui lòng tạo nhánh riêng cho mỗi phần việc (schema, procedure, trigger, báo cáo...) và mở Pull Request thay vì commit trực tiếp lên nhánh chính.
