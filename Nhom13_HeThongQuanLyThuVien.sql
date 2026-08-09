USE master;
GO
IF DB_ID('QLThuVien_Nhom13') IS NOT NULL
BEGIN
    ALTER DATABASE QLThuVien_Nhom13 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QLThuVien_Nhom13;
END
GO
CREATE DATABASE QLThuVien_Nhom13;
GO
USE QLThuVien_Nhom13;
GO
CREATE TABLE THELOAI (
    MaTheLoai CHAR(10) NOT NULL,
    TenTheLoai NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(255) NULL,
    CONSTRAINT PK_THELOAI PRIMARY KEY (MaTheLoai)
);
CREATE TABLE NHAXUATBAN (
    MaNXB CHAR(10) NOT NULL,
    TenNXB NVARCHAR(150) NOT NULL,
    DiaChi NVARCHAR(200) NULL,
    SoDienThoai VARCHAR(15) NULL,
    Email VARCHAR(100) NULL,
    CONSTRAINT PK_NHAXUATBAN PRIMARY KEY (MaNXB)
);
CREATE TABLE TACGIA (
    MaTacGia CHAR(10) NOT NULL,
    HoTenTacGia NVARCHAR(120) NOT NULL,
    QuocTich NVARCHAR(50) NULL,
    NamSinh INT NULL,
    CONSTRAINT PK_TACGIA PRIMARY KEY (MaTacGia)
);
CREATE TABLE DAUSACH (
    MaDauSach CHAR(10) NOT NULL,
    TenSach NVARCHAR(200) NOT NULL,
    ISBN VARCHAR(20) NOT NULL,
    MoTa NVARCHAR(500) NULL,
    MaTheLoai CHAR(10) NULL,
    MaNXB CHAR(10) NULL,
    NamXuatBan INT NULL,
    CONSTRAINT PK_DAUSACH PRIMARY KEY (MaDauSach),
    CONSTRAINT UQ_DAUSACH_ISBN UNIQUE (ISBN),
    CONSTRAINT FK_DAUSACH_THELOAI FOREIGN KEY (MaTheLoai) REFERENCES THELOAI(MaTheLoai),
    CONSTRAINT FK_DAUSACH_NHAXUATBAN FOREIGN KEY (MaNXB) REFERENCES NHAXUATBAN(MaNXB)
);
CREATE TABLE DAUSACH_TACGIA (
    MaDauSach CHAR(10) NOT NULL,
    MaTacGia CHAR(10) NOT NULL,
    CONSTRAINT PK_DAUSACH_TACGIA PRIMARY KEY (MaDauSach, MaTacGia),
    CONSTRAINT FK_DSTG_DAUSACH FOREIGN KEY (MaDauSach) REFERENCES DAUSACH(MaDauSach),
    CONSTRAINT FK_DSTG_TACGIA FOREIGN KEY (MaTacGia) REFERENCES TACGIA(MaTacGia)
);
CREATE TABLE SACH (
    MaSach CHAR(10) NOT NULL,
    MaDauSach CHAR(10) NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Có sẵn',
    MaVach VARCHAR(30) NOT NULL,
    NgayNhap DATE NOT NULL DEFAULT GETDATE(),
    TinhTrangVatLy NVARCHAR(30) NOT NULL DEFAULT N'Tốt',
    GhiChu NVARCHAR(250) NULL,
    CONSTRAINT PK_SACH PRIMARY KEY (MaSach),
    CONSTRAINT UQ_SACH_MaVach UNIQUE (MaVach),
    CONSTRAINT FK_SACH_DAUSACH FOREIGN KEY (MaDauSach) REFERENCES DAUSACH(MaDauSach),
    CONSTRAINT CK_SACH_TrangThai CHECK (TrangThai IN (N'Có sẵn', N'Đang mượn', N'Bị mất', N'Hư hỏng', N'Ngưng sử dụng')),
    CONSTRAINT CK_SACH_TinhTrang CHECK (TinhTrangVatLy IN (N'Tốt', N'Cũ', N'Rách nhẹ', N'Hư hỏng'))
);
CREATE TABLE BANDOC (
    MaBanDoc CHAR(10) NOT NULL,
    HoTen NVARCHAR(120) NOT NULL,
    NgaySinh DATE NULL,
    LopKhoa NVARCHAR(80) NULL,
    Email VARCHAR(100) NULL,
    SoDienThoai VARCHAR(15) NULL,
    DiaChi NVARCHAR(200) NULL,
    NgayDangKy DATE NOT NULL DEFAULT GETDATE(),
    TrangThaiThe NVARCHAR(30) NOT NULL DEFAULT N'Hoạt động',
    CONSTRAINT PK_BANDOC PRIMARY KEY (MaBanDoc),
    CONSTRAINT UQ_BANDOC_Email UNIQUE (Email),
    CONSTRAINT CK_BANDOC_Email CHECK (Email IS NULL OR Email LIKE '%_@_%._%'),
    CONSTRAINT CK_BANDOC_TrangThaiThe CHECK (TrangThaiThe IN (N'Hoạt động', N'Bị khóa', N'Hết hạn'))
);
CREATE TABLE NHANVIEN (
    MaNhanVien CHAR(10) NOT NULL,
    HoTen NVARCHAR(120) NOT NULL,
    ChucVu NVARCHAR(80) NOT NULL,
    Email VARCHAR(100) NULL,
    SoDienThoai VARCHAR(15) NULL,
    TenDangNhap VARCHAR(50) NOT NULL,
    MatKhauMaHoa VARCHAR(255) NOT NULL,
    VaiTro NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_NHANVIEN PRIMARY KEY (MaNhanVien),
    CONSTRAINT UQ_NHANVIEN_TenDangNhap UNIQUE (TenDangNhap),
    CONSTRAINT CK_NHANVIEN_Email CHECK (Email IS NULL OR Email LIKE '%_@_%._%'),
    CONSTRAINT CK_NHANVIEN_VaiTro CHECK (VaiTro IN (N'QuanTriVien', N'ThuThu', N'BanQuanLy'))
);
CREATE TABLE PHIEUMUON (
    MaPhieuMuon CHAR(12) NOT NULL,
    MaBanDoc CHAR(10) NOT NULL,
    MaNhanVien CHAR(10) NOT NULL,
    NgayMuon DATE NOT NULL DEFAULT GETDATE(),
    HanTra DATE NOT NULL,
    TrangThaiPhieu NVARCHAR(30) NOT NULL DEFAULT N'Đang mượn',
    CONSTRAINT PK_PHIEUMUON PRIMARY KEY (MaPhieuMuon),
    CONSTRAINT FK_PM_BANDOC FOREIGN KEY (MaBanDoc) REFERENCES BANDOC(MaBanDoc),
    CONSTRAINT FK_PM_NHANVIEN FOREIGN KEY (MaNhanVien) REFERENCES NHANVIEN(MaNhanVien),
    CONSTRAINT CK_PM_HanTra CHECK (HanTra >= NgayMuon),
    CONSTRAINT CK_PM_TrangThai CHECK (TrangThaiPhieu IN (N'Đang mượn', N'Đã trả', N'Quá hạn', N'Đã hủy'))
);
CREATE TABLE CT_PHIEUMUON (
    MaPhieuMuon CHAR(12) NOT NULL,
    MaSach CHAR(10) NOT NULL,
    NgayTraThucTe DATE NULL,
    SoNgayTre INT NOT NULL DEFAULT 0,
    TienPhat DECIMAL(12,2) NOT NULL DEFAULT 0,
    GhiChu NVARCHAR(250) NULL,
    CONSTRAINT PK_CT_PHIEUMUON PRIMARY KEY (MaPhieuMuon, MaSach),
    CONSTRAINT FK_CTPM_PM FOREIGN KEY (MaPhieuMuon) REFERENCES PHIEUMUON(MaPhieuMuon),
    CONSTRAINT FK_CTPM_SACH FOREIGN KEY (MaSach) REFERENCES SACH(MaSach),
    CONSTRAINT CK_CTPM_SoNgayTre CHECK (SoNgayTre >= 0),
    CONSTRAINT CK_CTPM_TienPhat CHECK (TienPhat >= 0)
);
GO
CREATE UNIQUE INDEX UX_CTPM_SachDangMuon
ON CT_PHIEUMUON(MaSach)
WHERE NgayTraThucTe IS NULL;
GO
CREATE INDEX IX_DAUSACH_TenSach ON DAUSACH(TenSach);
CREATE INDEX IX_DAUSACH_ISBN ON DAUSACH(ISBN);
CREATE INDEX IX_SACH_TrangThai ON SACH(TrangThai);
CREATE INDEX IX_PHIEUMUON_HanTra ON PHIEUMUON(HanTra);
GO
------------------------------------------------------
---------------------DỮ LIỆU MẪU----------------------
------------------------------------------------------
DECLARE @t INT = 1;
WHILE @t <= 8
BEGIN
    INSERT INTO THELOAI(MaTheLoai, TenTheLoai, MoTa)
    VALUES (
        'TL' + RIGHT('0' + CAST(@t AS VARCHAR(2)), 2),
        N'Thể loại mẫu ' + CAST(@t AS NVARCHAR(10)),
        N'Mô tả ngắn cho thể loại mẫu ' + CAST(@t AS NVARCHAR(10))
    );
    SET @t = @t + 1;
END
GO
DECLARE @n INT = 1;
WHILE @n <= 6
BEGIN
    INSERT INTO NHAXUATBAN(MaNXB, TenNXB, DiaChi, SoDienThoai, Email)
    VALUES (
        'NXB' + RIGHT('0' + CAST(@n AS VARCHAR(2)), 2),
        N'Nhà xuất bản mẫu ' + CAST(@n AS NVARCHAR(10)),
        N'Số ' + CAST(@n AS NVARCHAR(10)) + N' đường Mẫu, TP.HCM',
        '028' + RIGHT('0000000' + CAST(@n AS VARCHAR(7)), 7),
        'nxb' + CAST(@n AS VARCHAR(10)) + '@example.com'
    );
    SET @n = @n + 1;
END
GO
DECLARE @a INT = 1;
WHILE @a <= 15
BEGIN
    INSERT INTO TACGIA(MaTacGia, HoTenTacGia, QuocTich, NamSinh)
    VALUES (
        'TG' + RIGHT('000' + CAST(@a AS VARCHAR(3)), 3),
        N'Tác giả mẫu ' + CAST(@a AS NVARCHAR(10)),
        N'Việt Nam',
        1950 + (@a % 50)
    );
    SET @a = @a + 1;
END
GO
DECLARE @i INT = 1;
WHILE @i <= 30
BEGIN
    INSERT INTO DAUSACH(MaDauSach, TenSach, ISBN, MoTa, MaTheLoai, MaNXB, NamXuatBan)
    VALUES (
        'DS' + RIGHT('000' + CAST(@i AS VARCHAR(3)), 3),
        N'Đầu sách mẫu ' + CAST(@i AS NVARCHAR(10)),
        '978604' + RIGHT('000000' + CAST(@i AS VARCHAR(6)), 6),
        N'Mô tả ngắn cho đầu sách mẫu ' + CAST(@i AS NVARCHAR(10)),
        'TL' + RIGHT('0' + CAST(((@i % 8) + 1) AS VARCHAR(2)), 2),
        'NXB' + RIGHT('0' + CAST(((@i % 6) + 1) AS VARCHAR(2)), 2),
        2015 + (@i % 10)
    );

    SET @i = @i + 1;
END
GO

DECLARE @m INT = 1;
WHILE @m <= 30
BEGIN
    INSERT INTO DAUSACH_TACGIA(MaDauSach, MaTacGia)
    VALUES (
        'DS' + RIGHT('000' + CAST(@m AS VARCHAR(3)), 3),
        'TG' + RIGHT('000' + CAST(((@m % 15) + 1) AS VARCHAR(3)), 3)
    );
    IF @m % 3 = 0
    BEGIN
        INSERT INTO DAUSACH_TACGIA(MaDauSach, MaTacGia)
        VALUES (
            'DS' + RIGHT('000' + CAST(@m AS VARCHAR(3)), 3),
            'TG' + RIGHT('000' + CAST((((@m + 5) % 15) + 1) AS VARCHAR(3)), 3)
        );
    END
    SET @m = @m + 1;
END
GO
DECLARE @j INT = 1;
WHILE @j <= 30
BEGIN
    INSERT INTO SACH(MaSach, MaDauSach, TrangThai, MaVach, NgayNhap, TinhTrangVatLy)
    VALUES (
        'S' + RIGHT('0000' + CAST(@j AS VARCHAR(4)), 4),
        'DS' + RIGHT('000' + CAST(@j AS VARCHAR(3)), 3),
        CASE WHEN @j <= 18 THEN N'Đang mượn' ELSE N'Có sẵn' END,
        'MV-2026-' + RIGHT('0000' + CAST(@j AS VARCHAR(4)), 4),
        DATEADD(DAY, -@j, GETDATE()),
        CASE WHEN @j % 7 = 0 THEN N'Cũ' ELSE N'Tốt' END
    );
    SET @j = @j + 1;
END
GO
DECLARE @k INT = 1;
WHILE @k <= 30
BEGIN
    INSERT INTO BANDOC(MaBanDoc, HoTen, NgaySinh, LopKhoa, Email, SoDienThoai, DiaChi, NgayDangKy, TrangThaiThe)
    VALUES ('BD' + RIGHT('000' + CAST(@k AS VARCHAR(3)), 3),
            N'Bạn đọc ' + CAST(@k AS NVARCHAR(10)),
            DATEFROMPARTS(2000 + (@k % 6), ((@k - 1) % 12) + 1, ((@k - 1) % 27) + 1),
            N'KH24' + RIGHT('0' + CAST((@k % 9) + 1 AS VARCHAR(2)), 2),
            'bandoc' + CAST(@k AS VARCHAR(3)) + '@huflit.edu.vn',
            '09' + RIGHT('00000000' + CAST(10000000 + @k AS VARCHAR(8)), 8),
            N'TP. Hồ Chí Minh', DATEADD(DAY, -@k * 3, GETDATE()),
            CASE WHEN @k IN (10, 20, 30) THEN N'Bị khóa' ELSE N'Hoạt động' END);
    SET @k = @k + 1;
END
GO
INSERT INTO NHANVIEN(MaNhanVien, HoTen, ChucVu, Email, SoDienThoai, TenDangNhap, MatKhauMaHoa, VaiTro) 
VALUES
('NV001', N'Lê Minh Thư', N'Thủ thư', 'thulm@huflit.edu.vn', '0901000001', 'thuthu01', 'HASHED_PASSWORD_01', N'ThuThu'),
('NV002', N'Phạm Anh Quân', N'Quản trị viên', 'quanpa@huflit.edu.vn', '0901000002', 'admin01', 'HASHED_PASSWORD_02', N'QuanTriVien'),
('NV003', N'Trần Mai Linh', N'Ban quản lý', 'linhtm@huflit.edu.vn', '0901000003', 'bql01', 'HASHED_PASSWORD_03', N'BanQuanLy');
DECLARE @m INT = 1;
DECLARE @MaPM CHAR(12);
DECLARE @MaBD CHAR(10);
DECLARE @MaSach CHAR(10);
DECLARE @NgayMuon DATE;
DECLARE @HanTra DATE;
DECLARE @NgayTraThucTe DATE;
DECLARE @SoNgayTre INT;
WHILE @m <= 30
BEGIN
    SET @MaPM = 'PM' + RIGHT('0000000000' + CAST(@m AS VARCHAR(10)), 10);
    SET @MaBD = 'BD' + RIGHT('000' + CAST(@m AS VARCHAR(3)), 3);
    SET @MaSach = 'S' + RIGHT('0000' + CAST(@m AS VARCHAR(4)), 4);
    SET @NgayMuon = DATEADD(DAY, -@m, CAST(GETDATE() AS DATE));
    SET @HanTra = DATEADD(DAY, 14 - @m, CAST(GETDATE() AS DATE));
    SET @NgayTraThucTe = 
        CASE 
            WHEN @m <= 18 THEN NULL 
            ELSE DATEADD(DAY, 16 - @m, CAST(GETDATE() AS DATE)) 
        END;

    SET @SoNgayTre =
        CASE 
            WHEN @NgayTraThucTe IS NOT NULL AND @NgayTraThucTe > @HanTra 
            THEN DATEDIFF(DAY, @HanTra, @NgayTraThucTe)
            ELSE 0
        END;

    INSERT INTO PHIEUMUON
    (
        MaPhieuMuon, MaBanDoc, MaNhanVien, NgayMuon, HanTra, TrangThaiPhieu
    )
    VALUES 
    (
        @MaPM,
        @MaBD,
        CASE WHEN @m % 2 = 0 THEN 'NV001' ELSE 'NV002' END,
        @NgayMuon,
        @HanTra,
        CASE WHEN @m <= 18 THEN N'Đang mượn' ELSE N'Đã trả' END
    );
    INSERT INTO CT_PHIEUMUON
    (
        MaPhieuMuon, MaSach, NgayTraThucTe, SoNgayTre, TienPhat, GhiChu
    )
    VALUES (
        @MaPM,
        @MaSach,
        @NgayTraThucTe,
        @SoNgayTre,
        @SoNgayTre * 5000,
        CASE WHEN @m <= 18 THEN N'Chưa trả' ELSE N'Đã trả' END
    );
    SET @m = @m + 1;
END
GO
-------------------------------------------------------------------------
--------------Các truy vấn nghiệp vụ và View thường dùng-----------------
-------------------------------------------------------------------------
-- 1. Tra cứu sách còn sẵn theo tên sách hoặc ISBN
SELECT 
    ds.MaDauSach,
    ds.TenSach,
    ds.ISBN,
    s.MaSach,
    s.MaVach,
    s.TrangThai,
    s.TinhTrangVatLy
FROM DAUSACH ds
JOIN SACH s ON ds.MaDauSach = s.MaDauSach
WHERE s.TrangThai = N'Có sẵn'
  AND (
        ds.TenSach LIKE N'%mẫu%' 
        OR ds.ISBN LIKE '%978604%'
      );
-- 2. Danh sách sách đang mượn và thông tin bạn đọc
SELECT 
    pm.MaPhieuMuon,
    bd.MaBanDoc,
    bd.HoTen,
    ds.TenSach,
    s.MaSach,
    pm.NgayMuon,
    pm.HanTra
FROM PHIEUMUON pm
JOIN BANDOC bd ON pm.MaBanDoc = bd.MaBanDoc
JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
JOIN SACH s ON ct.MaSach = s.MaSach
JOIN DAUSACH ds ON s.MaDauSach = ds.MaDauSach
WHERE ct.NgayTraThucTe IS NULL;
-- 3. Lịch sử mượn - trả của một bạn đọc
SELECT 
    bd.MaBanDoc,
    bd.HoTen,
    pm.MaPhieuMuon,
    ds.TenSach,
    s.MaSach,
    pm.NgayMuon,
    pm.HanTra,
    ct.NgayTraThucTe,
    ct.SoNgayTre,
    ct.TienPhat,
    pm.TrangThaiPhieu
FROM BANDOC bd
JOIN PHIEUMUON pm ON bd.MaBanDoc = pm.MaBanDoc
JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
JOIN SACH s ON ct.MaSach = s.MaSach
JOIN DAUSACH ds ON s.MaDauSach = ds.MaDauSach
WHERE bd.MaBanDoc = 'BD001'
ORDER BY pm.NgayMuon DESC;
-- 4. Tìm bạn đọc có từ 1 phiếu mượn trở lên
SELECT 
    bd.MaBanDoc,
    bd.HoTen,
    COUNT(pm.MaPhieuMuon) AS SoPhieuMuon
FROM BANDOC bd
JOIN PHIEUMUON pm ON bd.MaBanDoc = pm.MaBanDoc
GROUP BY bd.MaBanDoc, bd.HoTen
HAVING COUNT(pm.MaPhieuMuon) >= 1;
-- 5. Các đầu sách có lượt mượn từ mức trung bình trở lên
SELECT 
    ds.MaDauSach,
    ds.TenSach,
    COUNT(ct.MaSach) AS SoLuotMuon
FROM DAUSACH ds
JOIN SACH s ON ds.MaDauSach = s.MaDauSach
JOIN CT_PHIEUMUON ct ON s.MaSach = ct.MaSach
GROUP BY ds.MaDauSach, ds.TenSach
HAVING COUNT(ct.MaSach) >= (
    SELECT AVG(T.SoLuotMuon * 1.0)
    FROM (
        SELECT 
            ds2.MaDauSach,
            COUNT(ct2.MaSach) AS SoLuotMuon
        FROM DAUSACH ds2
        JOIN SACH s2 ON ds2.MaDauSach = s2.MaDauSach
        JOIN CT_PHIEUMUON ct2 ON s2.MaSach = ct2.MaSach
        GROUP BY ds2.MaDauSach
    ) AS T
)
ORDER BY SoLuotMuon DESC;
-- 6. Danh sách quá hạn chưa trả
SELECT 
    pm.MaPhieuMuon,
    bd.MaBanDoc,
    bd.HoTen,
    ds.TenSach,
    s.MaSach,
    pm.NgayMuon,
    pm.HanTra,
    DATEDIFF(DAY, pm.HanTra, CAST(GETDATE() AS DATE)) AS SoNgayQuaHanTamTinh
FROM PHIEUMUON pm
JOIN BANDOC bd ON pm.MaBanDoc = bd.MaBanDoc
JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
JOIN SACH s ON ct.MaSach = s.MaSach
JOIN DAUSACH ds ON s.MaDauSach = ds.MaDauSach
WHERE ct.NgayTraThucTe IS NULL 
  AND pm.HanTra < CAST(GETDATE() AS DATE);
-- 7. Thống kê tổng tiền phạt theo từng bạn đọc
SELECT 
    bd.MaBanDoc,
    bd.HoTen,
    SUM(ct.SoNgayTre) AS TongSoNgayTre,
    SUM(ct.TienPhat) AS TongTienPhat
FROM BANDOC bd
JOIN PHIEUMUON pm ON bd.MaBanDoc = pm.MaBanDoc
JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
GROUP BY bd.MaBanDoc, bd.HoTen
HAVING SUM(ct.TienPhat) > 0
ORDER BY TongTienPhat DESC;
-- 8. Top sách được mượn nhiều nhất
SELECT 
    ds.MaDauSach,
    ds.TenSach,
    COUNT(ct.MaSach) AS SoLuotMuon
FROM DAUSACH ds
JOIN SACH s ON ds.MaDauSach = s.MaDauSach
JOIN CT_PHIEUMUON ct ON s.MaSach = ct.MaSach
GROUP BY ds.MaDauSach, ds.TenSach
ORDER BY SoLuotMuon DESC;
GO
   --VIEW 1: View tra cứu sách
CREATE OR ALTER VIEW vw_TraCuuSach
AS
SELECT 
    ds.MaDauSach,
    ds.TenSach,
    ds.ISBN,
    ds.MoTa,
    s.MaSach,
    s.MaVach,
    s.TrangThai,
    s.TinhTrangVatLy,
    s.NgayNhap,
    s.GhiChu
FROM DAUSACH ds
JOIN SACH s ON ds.MaDauSach = s.MaDauSach;
GO
  -- VIEW 2: View danh sách sách đang mượn
CREATE OR ALTER VIEW vw_SachDangMuon
AS
SELECT 
    pm.MaPhieuMuon,
    bd.MaBanDoc,
    bd.HoTen,
    bd.Email,
    ds.TenSach,
    s.MaSach,
    s.MaVach,
    pm.NgayMuon,
    pm.HanTra,
    ct.NgayTraThucTe,
    pm.TrangThaiPhieu
FROM PHIEUMUON pm
JOIN BANDOC bd ON pm.MaBanDoc = bd.MaBanDoc
JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
JOIN SACH s ON ct.MaSach = s.MaSach
JOIN DAUSACH ds ON s.MaDauSach = ds.MaDauSach
WHERE ct.NgayTraThucTe IS NULL;
GO
--  VIEW 3: View báo cáo tiền phạt
CREATE OR ALTER VIEW vw_BaoCaoTienPhat
AS
SELECT 
    bd.MaBanDoc,
    bd.HoTen,
    bd.Email,
    COUNT(pm.MaPhieuMuon) AS SoPhieuMuon,
    SUM(ct.SoNgayTre) AS TongNgayTre,
    SUM(ct.TienPhat) AS TongTienPhat
FROM BANDOC bd
JOIN PHIEUMUON pm ON bd.MaBanDoc = pm.MaBanDoc
JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
GROUP BY bd.MaBanDoc, bd.HoTen, bd.Email;
GO
--   VIEW 4: View danh sách phiếu quá hạn chưa trả
CREATE OR ALTER VIEW vw_PhieuQuaHan
AS
SELECT 
    pm.MaPhieuMuon,
    bd.MaBanDoc,
    bd.HoTen,
    bd.Email,
    ds.TenSach,
    s.MaSach,
    pm.NgayMuon,
    pm.HanTra,
    DATEDIFF(DAY, pm.HanTra, CAST(GETDATE() AS DATE)) AS SoNgayQuaHanTamTinh,
    pm.TrangThaiPhieu
FROM PHIEUMUON pm
JOIN BANDOC bd ON pm.MaBanDoc = bd.MaBanDoc
JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
JOIN SACH s ON ct.MaSach = s.MaSach
JOIN DAUSACH ds ON s.MaDauSach = ds.MaDauSach
WHERE ct.NgayTraThucTe IS NULL
  AND pm.HanTra < CAST(GETDATE() AS DATE);
GO
-----------------------------------------------------------------------------
-------------------STORED PROCEDURE------------------------------------------
-----------------------------------------------------------------------------
--------DẠNG 1-----------------------------
--SP1: sp_ThemDauSach – Thêm đầu sách mới
CREATE OR ALTER PROCEDURE sp_ThemDauSach
    @MaDauSach  CHAR(10),
    @TenSach    NVARCHAR(200),
    @ISBN       VARCHAR(20),
    @MoTa       NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM DAUSACH WHERE MaDauSach = @MaDauSach)
            RAISERROR(N'Mã đầu sách "%s" đã tồn tại trong hệ thống.', 16, 1, @MaDauSach);
        IF EXISTS (SELECT 1 FROM DAUSACH WHERE ISBN = @ISBN)
            RAISERROR(N'ISBN "%s" đã được sử dụng bởi một đầu sách khác.', 16, 1, @ISBN);
        IF LTRIM(RTRIM(@TenSach)) = ''
            RAISERROR(N'Tên sách không được để trống.', 16, 1);
        INSERT INTO DAUSACH (MaDauSach, TenSach, ISBN, MoTa)
        VALUES (@MaDauSach, @TenSach, @ISBN, @MoTa);
        PRINT N'Thêm đầu sách thành công: ' + @MaDauSach + N' - ' + @TenSach;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

EXEC sp_ThemDauSach
    @MaDauSach = 'DS999',
    @TenSach   = N'Lập trình C++ cơ bản',
    @ISBN      = '9786041234567',
    @MoTa      = N'Sách dành cho sinh viên năm nhất';
GO
--SP2: sp_TimKiemSach – Tìm kiếm sách theo tên/ISBN
CREATE OR ALTER PROCEDURE sp_TimKiemSach
    @TuKhoa NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF LTRIM(RTRIM(@TuKhoa)) = ''
            RAISERROR(N'Từ khóa tìm kiếm không được để trống.', 16, 1);
        IF NOT EXISTS (
            SELECT 1 FROM DAUSACH ds
            JOIN SACH s ON ds.MaDauSach = s.MaDauSach
            WHERE ds.TenSach LIKE N'%' + @TuKhoa + '%'
               OR ds.ISBN    LIKE '%'  + @TuKhoa + '%'
        )
        BEGIN
            PRINT N'Không tìm thấy sách nào khớp với từ khóa: "' + @TuKhoa + '"';
            RETURN;   
        END
        SELECT
            ds.MaDauSach, ds.TenSach, ds.ISBN,
            s.MaSach, s.MaVach, s.TrangThai, s.TinhTrangVatLy
        FROM DAUSACH ds
        JOIN SACH s ON ds.MaDauSach = s.MaDauSach
        WHERE ds.TenSach LIKE N'%' + @TuKhoa + '%'
           OR ds.ISBN    LIKE '%'  + @TuKhoa + '%'
        ORDER BY ds.TenSach, s.MaSach;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

EXEC sp_TimKiemSach @TuKhoa = N'C++';
GO
--SP3: sp_CapNhatTrangThaiThe – Cập nhật trạng thái thẻ bạn đọc
CREATE OR ALTER PROCEDURE sp_CapNhatTrangThaiThe
    @MaBanDoc     CHAR(10),
    @TrangThaiMoi NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @TrangThaiMoi NOT IN (N'Hoạt động', N'Bị khóa', N'Hết hạn')
            RAISERROR(N'Trạng thái thẻ không hợp lệ. Giá trị cho phép: Hoạt động, Bị khóa, Hết hạn.', 16, 1);
        IF NOT EXISTS (SELECT 1 FROM BANDOC WHERE MaBanDoc = @MaBanDoc)
            RAISERROR(N'Không tìm thấy bạn đọc có mã "%s".', 16, 1, @MaBanDoc);
        UPDATE BANDOC
        SET TrangThaiThe = @TrangThaiMoi
        WHERE MaBanDoc = @MaBanDoc;
        PRINT N'Đã cập nhật trạng thái thẻ của bạn đọc ' + @MaBanDoc + N' thành: ' + @TrangThaiMoi;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

EXEC sp_CapNhatTrangThaiThe @MaBanDoc = 'BD030', @TrangThaiMoi = N'Bị khóa';
GO
--SP4: sp_ThemBanSaoSach – Thêm bản sao sách (kiểm tra khóa ngoại)
CREATE OR ALTER PROCEDURE sp_ThemBanSaoSach
    @MaSach         CHAR(10),
    @MaDauSach      CHAR(10),
    @MaVach         VARCHAR(30),
    @NgayNhap       DATE           = NULL,
    @TinhTrangVatLy NVARCHAR(30)   = N'Tốt',
    @GhiChu         NVARCHAR(250)  = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM DAUSACH WHERE MaDauSach = @MaDauSach)
            RAISERROR(N'Đầu sách "%s" không tồn tại. Vui lòng tạo đầu sách trước.', 16, 1, @MaDauSach);
        IF EXISTS (SELECT 1 FROM SACH WHERE MaSach = @MaSach)
            RAISERROR(N'Mã sách "%s" đã tồn tại.', 16, 1, @MaSach);
        IF EXISTS (SELECT 1 FROM SACH WHERE MaVach = @MaVach)
            RAISERROR(N'Mã vạch "%s" đã được sử dụng.', 16, 1, @MaVach);
        SET @NgayNhap = ISNULL(@NgayNhap, CAST(GETDATE() AS DATE));
        INSERT INTO SACH (MaSach, MaDauSach, MaVach, NgayNhap, TinhTrangVatLy, GhiChu)
        VALUES (@MaSach, @MaDauSach, @MaVach, @NgayNhap, @TinhTrangVatLy, @GhiChu);
        PRINT N'Thêm bản sao sách thành công: ' + @MaSach;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

EXEC sp_ThemBanSaoSach
    @MaSach    = 'S0031',
    @MaDauSach = 'DS001',
    @MaVach    = 'MV-2026-0031';
GO
--SP5: sp_ThemTheLoai – Thêm thể loại sách
CREATE OR ALTER PROCEDURE sp_ThemTheLoai
    @MaTheLoai CHAR(10), @TenTheLoai NVARCHAR(100), @MoTa NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM THELOAI WHERE MaTheLoai = @MaTheLoai)
            RAISERROR(N'Mã thể loại "%s" đã tồn tại.', 16, 1, @MaTheLoai);
        INSERT INTO THELOAI(MaTheLoai, TenTheLoai, MoTa) VALUES (@MaTheLoai, @TenTheLoai, @MoTa);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

EXEC sp_ThemTheLoai @MaTheLoai = 'TL009', @TenTheLoai = N'Kỹ năng sống', @MoTa = N'Sách kỹ năng sống dành cho học sinh THPT';
GO
--SP6: sp_ThemNhaXuatBan – Thêm nhà xuất bản
CREATE OR ALTER PROCEDURE sp_ThemNhaXuatBan
    @MaNXB CHAR(10), @TenNXB NVARCHAR(150), @DiaChi NVARCHAR(200) = NULL,
    @SoDienThoai VARCHAR(15) = NULL, @Email VARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM NHAXUATBAN WHERE MaNXB = @MaNXB)
            RAISERROR(N'Mã nhà xuất bản "%s" đã tồn tại.', 16, 1, @MaNXB);
        INSERT INTO NHAXUATBAN(MaNXB, TenNXB, DiaChi, SoDienThoai, Email)
        VALUES (@MaNXB, @TenNXB, @DiaChi, @SoDienThoai, @Email);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

EXEC sp_ThemNhaXuatBan @MaNXB = 'NXB07', @TenNXB = N'NXB Giáo dục Việt Nam', @DiaChi = N'81 Trần Hưng Đạo, Hà Nội';
GO
--SP7: sp_ThemTacGia – Thêm tác giả
CREATE OR ALTER PROCEDURE sp_ThemTacGia
    @MaTacGia CHAR(10), @HoTenTacGia NVARCHAR(120), @QuocTich NVARCHAR(50) = NULL, @NamSinh INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM TACGIA WHERE MaTacGia = @MaTacGia)
            RAISERROR(N'Mã tác giả "%s" đã tồn tại.', 16, 1, @MaTacGia);
        INSERT INTO TACGIA(MaTacGia, HoTenTacGia, QuocTich, NamSinh) VALUES (@MaTacGia, @HoTenTacGia, @QuocTich, @NamSinh);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
EXEC sp_ThemTacGia @MaTacGia = 'TG016', @HoTenTacGia = N'Nguyễn Nhật Ánh', @QuocTich = N'Việt Nam', @NamSinh = 1955;
GO
--SP8: sp_GanTacGiaChoDauSach 
--– Gán tác giả cho đầu sách (kiểm tra khóa ngoại và trùng lặp)
CREATE OR ALTER PROCEDURE sp_GanTacGiaChoDauSach
    @MaDauSach CHAR(10), @MaTacGia CHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM DAUSACH WHERE MaDauSach = @MaDauSach)
            RAISERROR(N'Đầu sách không tồn tại.', 16, 1);
        IF NOT EXISTS (SELECT 1 FROM TACGIA WHERE MaTacGia = @MaTacGia)
            RAISERROR(N'Tác giả không tồn tại.', 16, 1);
        IF EXISTS (SELECT 1 FROM DAUSACH_TACGIA WHERE MaDauSach = @MaDauSach AND MaTacGia = @MaTacGia)
            RAISERROR(N'Đầu sách đã được gán cho tác giả này.', 16, 1);
        INSERT INTO DAUSACH_TACGIA(MaDauSach, MaTacGia) VALUES (@MaDauSach, @MaTacGia);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
----------------------------DẠNG 2---------------------------------
---SP1: sp_TinhTongTienPhatBanDoc – Tính tổng tiền phạt qua OUTPUT
CREATE OR ALTER PROCEDURE sp_TinhTongTienPhatBanDoc
    @MaBanDoc     CHAR(10),
    @TongTienPhat DECIMAL(12,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM BANDOC WHERE MaBanDoc = @MaBanDoc)
            RAISERROR(N'Không tìm thấy bạn đọc "%s".', 16, 1, @MaBanDoc);
        SELECT @TongTienPhat = ISNULL(SUM(ct.TienPhat), 0)
        FROM PHIEUMUON pm
        JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
        WHERE pm.MaBanDoc = @MaBanDoc;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

DECLARE @TienPhat DECIMAL(12,2);
EXEC sp_TinhTongTienPhatBanDoc
    @MaBanDoc     = 'BD001',
    @TongTienPhat = @TienPhat OUTPUT;
PRINT N'Tổng tiền phạt của BD001: ' + CAST(@TienPhat AS VARCHAR(20)) + N' VNĐ';
GO
--SP2: sp_KiemTraSoSachDangMuon – Kết hợp RETURN + OUTPUT
CREATE OR ALTER PROCEDURE sp_KiemTraSoSachDangMuon
    @MaBanDoc       CHAR(10),
    @SoSachDangMuon INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM BANDOC WHERE MaBanDoc = @MaBanDoc)
        BEGIN
            SET @SoSachDangMuon = -1;
            RAISERROR(N'Bạn đọc "%s" không tồn tại.', 16, 1, @MaBanDoc);
        END
        SELECT @SoSachDangMuon = COUNT(*)
        FROM PHIEUMUON pm
        JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
        WHERE pm.MaBanDoc = @MaBanDoc
          AND ct.NgayTraThucTe IS NULL;
        RETURN 0; 
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
        RETURN 1; 
    END CATCH
END;
GO
DECLARE @RetVal INT, @SoSach INT;
EXEC @RetVal = sp_KiemTraSoSachDangMuon
    @MaBanDoc       = 'BD001',
    @SoSachDangMuon = @SoSach OUTPUT;
IF @RetVal = 0
    PRINT N'BD001 đang mượn ' + CAST(@SoSach AS VARCHAR(5)) + N' cuốn sách.'
ELSE
    PRINT N'Xử lý thất bại (RETURN = 1).';
GO
-------------------------DẠNG 3----------------------------------------
--SP1: sp_ThongKeLuotMuonTheoDauSach – Thống kê lượt mượn dùng bảng tạm
CREATE OR ALTER PROCEDURE sp_ThongKeLuotMuonTheoDauSach
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT
            ds.MaDauSach, ds.TenSach,
            COUNT(ct.MaSach)          AS SoLuotMuon,
            COUNT(DISTINCT s.MaSach)  AS SoBanSao
        INTO #TempThongKe
        FROM DAUSACH ds
        LEFT JOIN SACH s          ON ds.MaDauSach = s.MaDauSach
        LEFT JOIN CT_PHIEUMUON ct ON s.MaSach     = ct.MaSach
        GROUP BY ds.MaDauSach, ds.TenSach;
        SELECT
            MaDauSach, TenSach, SoBanSao, SoLuotMuon,
            RANK() OVER (ORDER BY SoLuotMuon DESC) AS XepHang
        FROM #TempThongKe
        ORDER BY SoLuotMuon DESC;
        DROP TABLE #TempThongKe;
    END TRY
    BEGIN CATCH
        IF OBJECT_ID('tempdb..#TempThongKe') IS NOT NULL
            DROP TABLE #TempThongKe;
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
EXEC sp_ThongKeLuotMuonTheoDauSach;
GO
--SP2: sp_ThongKePhatBangTam – Bảng tạm + OUTPUT tổng tiền phạt
CREATE OR ALTER PROCEDURE sp_ThongKePhatBangTam
    @TongPhatHeThong DECIMAL(14,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT
            bd.MaBanDoc, bd.HoTen,
            ISNULL(SUM(ct.TienPhat), 0)    AS TongPhat,
            ISNULL(SUM(ct.SoNgayTre), 0)   AS TongNgayTre,
            COUNT(DISTINCT pm.MaPhieuMuon) AS SoPhieu
        INTO #TempPhat
        FROM BANDOC bd
        LEFT JOIN PHIEUMUON pm    ON bd.MaBanDoc    = pm.MaBanDoc
        LEFT JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
        GROUP BY bd.MaBanDoc, bd.HoTen;
        SELECT @TongPhatHeThong = ISNULL(SUM(TongPhat), 0) FROM #TempPhat;
        SELECT * FROM #TempPhat WHERE TongPhat > 0 ORDER BY TongPhat DESC;
        DROP TABLE #TempPhat;
    END TRY
    BEGIN CATCH
        IF OBJECT_ID('tempdb..#TempPhat') IS NOT NULL
            DROP TABLE #TempPhat;
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
DECLARE @TongToan DECIMAL(14,2);
EXEC sp_ThongKePhatBangTam @TongPhatHeThong = @TongToan OUTPUT;
PRINT N'Tổng tiền phạt toàn hệ thống: ' + CAST(@TongToan AS VARCHAR(30)) + N' VNĐ';
GO
--------------------------------DẠNG 4-------------------------------------
--SP1: sp_CapNhatPhieuQuaHan_Cursor – Duyệt từng phiếu quá hạn bằng Cursor
CREATE OR ALTER PROCEDURE sp_CapNhatPhieuQuaHan_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @MaPhieu    CHAR(12);
        DECLARE @HanTra     DATE;
        DECLARE @MaBanDoc   CHAR(10);
        DECLARE @HoTen      NVARCHAR(120);
        DECLARE @SoNgayTre  INT;
        DECLARE @DemCapNhat INT = 0;
        DECLARE cur_QuaHan CURSOR LOCAL FAST_FORWARD FOR
            SELECT pm.MaPhieuMuon, pm.HanTra, pm.MaBanDoc, bd.HoTen
            FROM PHIEUMUON pm
            JOIN BANDOC bd ON pm.MaBanDoc = bd.MaBanDoc
            WHERE pm.TrangThaiPhieu = N'Đang mượn'
              AND pm.HanTra < CAST(GETDATE() AS DATE);
        OPEN cur_QuaHan;
        FETCH NEXT FROM cur_QuaHan INTO @MaPhieu, @HanTra, @MaBanDoc, @HoTen;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @SoNgayTre = DATEDIFF(DAY, @HanTra, CAST(GETDATE() AS DATE));
            UPDATE PHIEUMUON
            SET TrangThaiPhieu = N'Quá hạn'
            WHERE MaPhieuMuon = @MaPhieu;

            PRINT N'[CẢNH BÁO] Phiếu ' + @MaPhieu +
                  N' - Bạn đọc: ' + @HoTen +
                  N' quá hạn ' + CAST(@SoNgayTre AS VARCHAR(5)) + N' ngày.';
            SET @DemCapNhat = @DemCapNhat + 1;
            FETCH NEXT FROM cur_QuaHan INTO @MaPhieu, @HanTra, @MaBanDoc, @HoTen;
        END
        CLOSE cur_QuaHan;
        DEALLOCATE cur_QuaHan;
        PRINT N'Hoàn tất: đã cập nhật ' + CAST(@DemCapNhat AS VARCHAR(5)) + N' phiếu quá hạn.';
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_QuaHan') >= 0
        BEGIN
            CLOSE cur_QuaHan;
            DEALLOCATE cur_QuaHan;
        END
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
EXEC sp_CapNhatPhieuQuaHan_Cursor;
GO
--------------------------------DẠNG 5---------------------------------
--SP1: sp_LapPhieuMuon – Lập phiếu mượn sách (nghiệp vụ trọng tâm)
CREATE OR ALTER PROCEDURE sp_LapPhieuMuon
    @MaPhieuMuon CHAR(12),
    @MaBanDoc    CHAR(10),
    @MaNhanVien  CHAR(10),
    @MaSach      CHAR(10),      
    @SoNgayMuon  INT = 14       
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- 1. Kiểm tra bạn đọc
        DECLARE @TrangThaiThe NVARCHAR(30);
        SELECT @TrangThaiThe = TrangThaiThe FROM BANDOC WHERE MaBanDoc = @MaBanDoc;
        IF @TrangThaiThe IS NULL
            THROW 50001, N'Bạn đọc không tồn tại.', 1;
        IF @TrangThaiThe <> N'Hoạt động'
            THROW 50002, N'Thẻ bạn đọc không ở trạng thái hoạt động. Không thể mượn sách.', 1;
        -- 2. Kiểm tra nhân viên
        IF NOT EXISTS (SELECT 1 FROM NHANVIEN WHERE MaNhanVien = @MaNhanVien)
            THROW 50003, N'Nhân viên xử lý không tồn tại.', 1;
        -- 3. Kiểm tra sách và trạng thái
        DECLARE @TrangThaiSach NVARCHAR(30);
        SELECT @TrangThaiSach = TrangThai FROM SACH WHERE MaSach = @MaSach;
        IF @TrangThaiSach IS NULL
            THROW 50004, N'Mã sách không tồn tại trong hệ thống.', 1;
        IF @TrangThaiSach <> N'Có sẵn'
            THROW 50005, N'Sách không ở trạng thái "Có sẵn". Không thể lập phiếu mượn.', 1;
        -- 4. Kiểm tra giới hạn mượn (tối đa 3 cuốn đang mượn)
        DECLARE @DangMuon INT;
        SELECT @DangMuon = COUNT(*)
        FROM PHIEUMUON pm
        JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon = ct.MaPhieuMuon
        WHERE pm.MaBanDoc = @MaBanDoc AND ct.NgayTraThucTe IS NULL;
        IF @DangMuon >= 3
            THROW 50006, N'Bạn đọc đã mượn tối đa 3 cuốn sách. Vui lòng trả sách trước.', 1;
        -- 5. Kiểm tra mã phiếu chưa tồn tại
        IF EXISTS (SELECT 1 FROM PHIEUMUON WHERE MaPhieuMuon = @MaPhieuMuon)
            THROW 50007, N'Mã phiếu mượn đã tồn tại.', 1;
        -- 6. Bắt đầu giao dịch
        BEGIN TRANSACTION;
            DECLARE @NgayMuon DATE = CAST(GETDATE() AS DATE);
            DECLARE @HanTra   DATE = DATEADD(DAY, @SoNgayMuon, @NgayMuon);
            INSERT INTO PHIEUMUON (MaPhieuMuon, MaBanDoc, MaNhanVien, NgayMuon, HanTra, TrangThaiPhieu)
            VALUES (@MaPhieuMuon, @MaBanDoc, @MaNhanVien, @NgayMuon, @HanTra, N'Đang mượn');
            INSERT INTO CT_PHIEUMUON (MaPhieuMuon, MaSach, NgayTraThucTe, SoNgayTre, TienPhat)
            VALUES (@MaPhieuMuon, @MaSach, NULL, 0, 0);
        COMMIT TRANSACTION;
        PRINT N'Lập phiếu mượn thành công: ' + @MaPhieuMuon +
              N' | Bạn đọc: ' + @MaBanDoc +
              N' | Sách: ' + @MaSach +
              N' | Hạn trả: ' + CAST(@HanTra AS VARCHAR(12));
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @Msg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @Sev      INT            = ERROR_SEVERITY();
        DECLARE @St       INT            = ERROR_STATE();
        RAISERROR(@Msg, @Sev, @St);
    END CATCH
END;
GO
EXEC sp_LapPhieuMuon
    @MaPhieuMuon = 'PM2026000001',
    @MaBanDoc    = 'BD002',
    @MaNhanVien  = 'NV001',
    @MaSach      = 'S0031',
    @SoNgayMuon  = 14;
GO
--SP2: sp_TraSach – Trả sách và tính tiền phạt
CREATE OR ALTER PROCEDURE sp_TraSach
    @MaPhieuMuon   CHAR(12),
    @MaSach        CHAR(10),
    @NgayTraThucTe DATE = NULL   
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SET @NgayTraThucTe = ISNULL(@NgayTraThucTe, CAST(GETDATE() AS DATE));
        -- 1. Kiểm tra phiếu mượn
        IF NOT EXISTS (SELECT 1 FROM PHIEUMUON WHERE MaPhieuMuon = @MaPhieuMuon)
            THROW 50010, N'Phiếu mượn không tồn tại.', 1;
        -- 2. Kiểm tra chi tiết và trạng thái chưa trả
        IF NOT EXISTS (
            SELECT 1 FROM CT_PHIEUMUON
            WHERE MaPhieuMuon = @MaPhieuMuon AND MaSach = @MaSach AND NgayTraThucTe IS NULL
        )
            THROW 50011, N'Sách này không nằm trong phiếu hoặc đã được trả rồi.', 1;
        BEGIN TRANSACTION;
            -- 3. Cập nhật NgayTraThucTe
            UPDATE CT_PHIEUMUON
            SET NgayTraThucTe = @NgayTraThucTe
            WHERE MaPhieuMuon = @MaPhieuMuon AND MaSach = @MaSach;
            -- 4. Nếu tất cả sách trong phiếu đã trả thì đổi trạng thái phiếu
            IF NOT EXISTS (
                SELECT 1 FROM CT_PHIEUMUON
                WHERE MaPhieuMuon = @MaPhieuMuon AND NgayTraThucTe IS NULL
            )
                UPDATE PHIEUMUON SET TrangThaiPhieu = N'Đã trả'
                WHERE MaPhieuMuon = @MaPhieuMuon;
            -- 5. Đổi trạng thái sách về "Có sẵn"
            UPDATE SACH SET TrangThai = N'Có sẵn' WHERE MaSach = @MaSach;
        COMMIT TRANSACTION;
        PRINT N'Trả sách thành công. Sách: ' + @MaSach +
              N' | Ngày trả: ' + CAST(@NgayTraThucTe AS VARCHAR(12));
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
EXEC sp_TraSach
    @MaPhieuMuon   = 'PM2026000001',
    @MaSach        = 'S0031',
    @NgayTraThucTe = NULL;   
GO
--SP3: sp_GiaHanPhieuMuon – Gia hạn hạn trả
CREATE OR ALTER PROCEDURE sp_GiaHanPhieuMuon
    @MaPhieuMuon  CHAR(12),
    @SoNgayGiaHan INT = 7
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @TrangThai NVARCHAR(30), @HanTra DATE;
        SELECT @TrangThai = TrangThaiPhieu, @HanTra = HanTra
        FROM PHIEUMUON WHERE MaPhieuMuon = @MaPhieuMuon;
        IF @TrangThai IS NULL
            THROW 50020, N'Phiếu mượn không tồn tại.', 1;
        IF @TrangThai <> N'Đang mượn'
            THROW 50021, N'Chỉ gia hạn được phiếu đang ở trạng thái "Đang mượn".', 1;
        IF @HanTra < CAST(GETDATE() AS DATE)
            THROW 50022, N'Phiếu đã quá hạn, không thể gia hạn. Vui lòng xử lý trả sách.', 1;
        IF @SoNgayGiaHan <= 0 OR @SoNgayGiaHan > 7
            THROW 50023, N'Số ngày gia hạn phải từ 1 đến 7.', 1;
        UPDATE PHIEUMUON
        SET HanTra = DATEADD(DAY, @SoNgayGiaHan, HanTra)
        WHERE MaPhieuMuon = @MaPhieuMuon;
        PRINT N'Gia hạn thành công phiếu ' + @MaPhieuMuon +
              N'. Hạn trả mới: ' + CAST(DATEADD(DAY, @SoNgayGiaHan, @HanTra) AS VARCHAR(12));
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
EXEC sp_LapPhieuMuon
    @MaPhieuMuon = 'PM2026000002',
    @MaBanDoc    = 'BD003',
    @MaNhanVien  = 'NV002',
    @MaSach      = 'S0021',
    @SoNgayMuon  = 14;
EXEC sp_GiaHanPhieuMuon @MaPhieuMuon = 'PM2026000002', @SoNgayGiaHan = 7;
GO
---SP4: sp_HuyPhieuMuon – Hủy phiếu mượn
CREATE OR ALTER PROCEDURE sp_HuyPhieuMuon
    @MaPhieuMuon CHAR(12),
    @LyDo        NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @TrangThai NVARCHAR(30);
        SELECT @TrangThai = TrangThaiPhieu FROM PHIEUMUON WHERE MaPhieuMuon = @MaPhieuMuon;
        IF @TrangThai IS NULL
            THROW 50030, N'Phiếu mượn không tồn tại.', 1;
        IF @TrangThai <> N'Đang mượn'
            THROW 50031, N'Chỉ hủy được phiếu đang ở trạng thái "Đang mượn".', 1;
        IF EXISTS (
            SELECT 1 FROM CT_PHIEUMUON
            WHERE MaPhieuMuon = @MaPhieuMuon AND NgayTraThucTe IS NOT NULL
        )
            THROW 50032, N'Phiếu đã có sách được trả, không thể hủy toàn bộ phiếu.', 1;
        BEGIN TRANSACTION;
            UPDATE PHIEUMUON
            SET TrangThaiPhieu = N'Đã hủy'
            WHERE MaPhieuMuon = @MaPhieuMuon;
        COMMIT TRANSACTION;
        PRINT N'Đã hủy phiếu mượn ' + @MaPhieuMuon +
              ISNULL(N'. Lý do: ' + @LyDo, N'.');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
EXEC sp_LapPhieuMuon
    @MaPhieuMuon = 'PM2026000003',
    @MaBanDoc    = 'BD004',
    @MaNhanVien  = 'NV001',
    @MaSach      = 'S0022',
    @SoNgayMuon  = 14;

EXEC sp_HuyPhieuMuon @MaPhieuMuon = 'PM2026000003', @LyDo = N'Lập nhầm sách cho bạn đọc';
GO
--------------------------------------------------------------------------------------------------
--------------------------------------------TRIGGERS----------------------------------------------
--------------------------------------------------------------------------------------------------
---------AFTER INSERT Triggers------------------
--TRIGGER 1: trg_CTPM_AfterInsert_CapNhatTrangThaiSach
CREATE OR ALTER TRIGGER trg_CTPM_AfterInsert_CapNhatTrangThaiSach
ON CT_PHIEUMUON
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE s
        SET s.TrangThai = N'Đang mượn'
        FROM SACH s
        INNER JOIN inserted i ON s.MaSach = i.MaSach
        WHERE s.TrangThai = N'Có sẵn'
		AND i.NgayTraThucTe IS NULL;
        IF EXISTS (
            SELECT 1 FROM inserted i
            JOIN SACH s ON i.MaSach = s.MaSach
            WHERE s.TrangThai <> N'Đang mượn'
			AND i.NgayTraThucTe IS NULL
        )
            RAISERROR(N'Không thể lập phiếu: một số sách không ở trạng thái "Có sẵn" tại thời điểm mượn.', 16, 1);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
--TRIGGER 2: trg_PHIEUMUON_AfterInsert_KiemTraThe
CREATE OR ALTER TRIGGER trg_PHIEUMUON_AfterInsert_KiemTraThe
ON PHIEUMUON
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (
            SELECT 1 FROM inserted i
            JOIN BANDOC bd ON i.MaBanDoc = bd.MaBanDoc
            WHERE bd.TrangThaiThe <> N'Hoạt động'
        )
            RAISERROR(N'Bạn đọc có thẻ không hoạt động đã lập phiếu mượn. Giao dịch bị hủy.', 16, 1);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
--TRIGGER 3: trg_SACH_AfterInsert_GhiNhatKy
IF OBJECT_ID('NhatKySach', 'U') IS NULL
BEGIN
    CREATE TABLE NhatKySach (
        MaLog    INT IDENTITY(1,1) PRIMARY KEY,
        MaSach   CHAR(10),
        HanhDong NVARCHAR(30),
        ThoiGian DATETIME DEFAULT GETDATE(),
        GhiChu   NVARCHAR(200)
    );
END
GO
CREATE OR ALTER TRIGGER trg_SACH_AfterInsert_GhiNhatKy
ON SACH
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO NhatKySach (MaSach, HanhDong, ThoiGian, GhiChu)
        SELECT i.MaSach, N'NHAP_MOI', GETDATE(),
               N'Bản sao nhập ngày ' + CAST(i.NgayNhap AS VARCHAR(12)) +
               N' | Tình trạng: ' + i.TinhTrangVatLy
        FROM inserted i;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
-------------------AFTER UPDATE Triggers-----------------
--TRIGGER 4: trg_BANDOC_AfterUpdate_GhiLog
IF OBJECT_ID('NhatKyBanDoc', 'U') IS NULL
BEGIN
    CREATE TABLE NhatKyBanDoc (
        MaLog        INT IDENTITY(1,1) PRIMARY KEY,
        MaBanDoc     CHAR(10),
        TrangThaiCu  NVARCHAR(30),
        TrangThaiMoi NVARCHAR(30),
        ThoiGian     DATETIME DEFAULT GETDATE()
    );
END
GO
CREATE OR ALTER TRIGGER trg_BANDOC_AfterUpdate_GhiLog
ON BANDOC
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF UPDATE(TrangThaiThe)
        BEGIN
            INSERT INTO NhatKyBanDoc (MaBanDoc, TrangThaiCu, TrangThaiMoi, ThoiGian)
            SELECT d.MaBanDoc, d.TrangThaiThe, i.TrangThaiThe, GETDATE()
            FROM deleted d
            JOIN inserted i ON d.MaBanDoc = i.MaBanDoc
            WHERE d.TrangThaiThe <> i.TrangThaiThe;
        END
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
--TRIGGER 5: trg_CTPM_AfterUpdate_TinhPhat
CREATE OR ALTER TRIGGER trg_CTPM_AfterUpdate_TinhPhat
ON CT_PHIEUMUON
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF UPDATE(NgayTraThucTe)
        BEGIN
            UPDATE ct
            SET ct.SoNgayTre = CASE
                    WHEN i.NgayTraThucTe IS NULL THEN 0
                    WHEN i.NgayTraThucTe > pm.HanTra
                    THEN DATEDIFF(DAY, pm.HanTra, i.NgayTraThucTe)
                    ELSE 0 END,
                ct.TienPhat = CASE
                    WHEN i.NgayTraThucTe IS NULL THEN 0
                    WHEN i.NgayTraThucTe > pm.HanTra
                    THEN DATEDIFF(DAY, pm.HanTra, i.NgayTraThucTe) * 5000.0
                    ELSE 0 END
            FROM CT_PHIEUMUON ct
            INNER JOIN inserted i   ON ct.MaPhieuMuon = i.MaPhieuMuon AND ct.MaSach = i.MaSach
            INNER JOIN PHIEUMUON pm ON ct.MaPhieuMuon = pm.MaPhieuMuon;
        END
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
--TRIGGER 6: trg_PHIEUMUON_AfterUpdate_TrangThai
CREATE OR ALTER TRIGGER trg_PHIEUMUON_AfterUpdate_TrangThai
ON PHIEUMUON
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF UPDATE(TrangThaiPhieu)
        BEGIN
            UPDATE s
            SET s.TrangThai = N'Có sẵn'
            FROM SACH s
            INNER JOIN CT_PHIEUMUON ct ON s.MaSach = ct.MaSach
            INNER JOIN inserted i ON ct.MaPhieuMuon = i.MaPhieuMuon
            INNER JOIN deleted  d ON i.MaPhieuMuon  = d.MaPhieuMuon
            WHERE i.TrangThaiPhieu = N'Đã hủy'
              AND d.TrangThaiPhieu <> N'Đã hủy'
              AND ct.NgayTraThucTe IS NULL;
        END
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
---------------AFTER DELETE Triggers--------------------------
--TRIGGER 7: trg_PHIEUMUON_AfterDelete_KiemSoat
CREATE OR ALTER TRIGGER trg_PHIEUMUON_AfterDelete_KiemSoat
ON PHIEUMUON
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM deleted WHERE TrangThaiPhieu = N'Đang mượn')
            RAISERROR(N'Không được xóa phiếu mượn đang ở trạng thái "Đang mượn".', 16, 1);
        UPDATE s
        SET s.TrangThai = N'Có sẵn'
        FROM SACH s
        INNER JOIN CT_PHIEUMUON ct ON s.MaSach = ct.MaSach
        INNER JOIN deleted d ON ct.MaPhieuMuon = d.MaPhieuMuon
        WHERE s.TrangThai = N'Đang mượn';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
--TRIGGER 8: trg_SACH_AfterDelete_KiemSoat
CREATE OR ALTER TRIGGER trg_SACH_AfterDelete_KiemSoat
ON SACH
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (
            SELECT 1 FROM deleted d
            JOIN CT_PHIEUMUON ct ON d.MaSach = ct.MaSach
            WHERE ct.NgayTraThucTe IS NULL
        )
            RAISERROR(N'Không thể xóa bản sao sách đang được mượn.', 16, 1);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
--TRIGGER 9: trg_BANDOC_AfterDelete_GhiLog
CREATE OR ALTER TRIGGER trg_BANDOC_AfterDelete_GhiLog
ON BANDOC
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (
            SELECT 1 FROM deleted d
            JOIN PHIEUMUON pm ON d.MaBanDoc = pm.MaBanDoc
            WHERE pm.TrangThaiPhieu = N'Đang mượn'
        )
            RAISERROR(N'Không thể xóa bạn đọc còn phiếu mượn chưa trả.', 16, 1);
        INSERT INTO NhatKyBanDoc (MaBanDoc, TrangThaiCu, TrangThaiMoi, ThoiGian)
        SELECT MaBanDoc, TrangThaiThe, N'ĐÃ XÓA', GETDATE() FROM deleted;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
----------------------------------------------------------------
-------------------------CURSORS--------------------------------
----------------------------------------------------------------
--Cursor 1 – Tính tổng hợp lượt mượn theo đầu sách
CREATE OR ALTER PROCEDURE sp_ThongKeLuotMuon_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaDauSach CHAR(10);
    DECLARE @TenSach NVARCHAR(200);
    DECLARE @SoLuotMuon INT;
    DECLARE @TongLuot INT = 0;
    BEGIN TRY
        DECLARE cur_ThongKe CURSOR LOCAL FAST_FORWARD FOR
        SELECT
            ds.MaDauSach,
            ds.TenSach,
            COUNT(ct.MaSach) AS SoLuotMuon
        FROM DAUSACH ds
        LEFT JOIN SACH s
            ON ds.MaDauSach = s.MaDauSach
        LEFT JOIN CT_PHIEUMUON ct
            ON s.MaSach = ct.MaSach
        GROUP BY
            ds.MaDauSach,
            ds.TenSach
        ORDER BY
            SoLuotMuon DESC;
        OPEN cur_ThongKe;
        PRINT N'===== THỐNG KÊ LƯỢT MƯỢN THEO ĐẦU SÁCH =====';
        FETCH NEXT FROM cur_ThongKe
        INTO @MaDauSach, @TenSach, @SoLuotMuon;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @TongLuot = @TongLuot + @SoLuotMuon;
            PRINT REPLICATE('-', 60);
            PRINT N'Mã đầu sách: ' + RTRIM(@MaDauSach);
            PRINT N'Tên sách: ' + ISNULL(@TenSach, N'Không có tên');
            PRINT N'Số lượt mượn: '
                + CAST(@SoLuotMuon AS VARCHAR(10));
            FETCH NEXT FROM cur_ThongKe
            INTO @MaDauSach, @TenSach, @SoLuotMuon;
        END;
        PRINT REPLICATE('=', 60);
        PRINT N'Tổng lượt mượn toàn thư viện: '
            + CAST(@TongLuot AS VARCHAR(10));
        CLOSE cur_ThongKe;
        DEALLOCATE cur_ThongKe;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_ThongKe') >= 0
        BEGIN
            CLOSE cur_ThongKe;
            DEALLOCATE cur_ThongKe;
        END
        ELSE IF CURSOR_STATUS('local', 'cur_ThongKe') = -1
        BEGIN
            DEALLOCATE cur_ThongKe;
        END;
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR(
            @ErrMsg,
            @ErrSeverity,
            @ErrState
        );
    END CATCH;
END;
GO
EXEC sp_ThongKeLuotMuon_Cursor;
GO
--Cursor 2 – Đồng bộ trạng thái sách có điều kiện từng dòng
CREATE OR ALTER PROCEDURE sp_DongBoTrangThaiSach_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaSach CHAR(10);
    DECLARE @TrangThaiHienTai NVARCHAR(30);
    DECLARE @DangMuon INT;
    DECLARE @DemSuaLoi INT = 0;
    BEGIN TRY
        DECLARE cur_DongBo CURSOR LOCAL FAST_FORWARD FOR
        SELECT
            MaSach,
            TrangThai
        FROM SACH
        WHERE TrangThai IN (
            N'Có sẵn',
            N'Đang mượn'
        );
        OPEN cur_DongBo;
        FETCH NEXT FROM cur_DongBo
        INTO @MaSach, @TrangThaiHienTai;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @DangMuon = COUNT(*)
            FROM CT_PHIEUMUON
            WHERE MaSach = @MaSach
              AND NgayTraThucTe IS NULL;
            IF @DangMuon > 0
               AND @TrangThaiHienTai = N'Có sẵn'
            BEGIN
                UPDATE SACH
                SET TrangThai = N'Đang mượn'
                WHERE MaSach = @MaSach;

                PRINT N'[SỬA] Sách '
                    + RTRIM(@MaSach)
                    + N': Có sẵn → Đang mượn';
                SET @DemSuaLoi = @DemSuaLoi + 1;
            END
            ELSE IF @DangMuon = 0
                AND @TrangThaiHienTai = N'Đang mượn'
            BEGIN
                UPDATE SACH
                SET TrangThai = N'Có sẵn'
                WHERE MaSach = @MaSach;
                PRINT N'[SỬA] Sách '
                    + RTRIM(@MaSach)
                    + N': Đang mượn → Có sẵn';
                SET @DemSuaLoi = @DemSuaLoi + 1;
            END;
            FETCH NEXT FROM cur_DongBo
            INTO @MaSach, @TrangThaiHienTai;
        END;
        CLOSE cur_DongBo;
        DEALLOCATE cur_DongBo;
        PRINT N'Đồng bộ hoàn tất. Tổng số bản sao đã sửa: '
            + CAST(@DemSuaLoi AS VARCHAR(10));
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_DongBo') >= 0
        BEGIN
            CLOSE cur_DongBo;
            DEALLOCATE cur_DongBo;
        END
        ELSE IF CURSOR_STATUS('local', 'cur_DongBo') = -1
        BEGIN
            DEALLOCATE cur_DongBo;
        END;
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR(
            @ErrMsg,
            @ErrSeverity,
            @ErrState
        );
    END CATCH;
END;
GO

EXEC sp_DongBoTrangThaiSach_Cursor;
GO
--Cursor 3 – Báo cáo phiếu quá hạn (nhúng trong SP)
CREATE OR ALTER PROCEDURE sp_BaoCaoQuaHan
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF OBJECT_ID('tempdb..#QuaHanBaoCao') IS NOT NULL
            DROP TABLE #QuaHanBaoCao;
        CREATE TABLE #QuaHanBaoCao (
            MaPhieuMuon  CHAR(12),
            MaBanDoc     CHAR(10),
            HoTen        NVARCHAR(120),
            MaSach       CHAR(10),
            TenSach      NVARCHAR(200),
            HanTra       DATE,
            SoNgayQuaHan INT,
            PhatDuKien   DECIMAL(12,2)
        );
        DECLARE @MaPhieu     CHAR(12);
        DECLARE @MaBanDoc    CHAR(10);
        DECLARE @HoTen       NVARCHAR(120);
        DECLARE @MaSach      CHAR(10);
        DECLARE @TenSach     NVARCHAR(200);
        DECLARE @HanTra      DATE;
        DECLARE @NgayTre     INT;
        DECLARE @DonGiaPhat  DECIMAL(10,2) = 5000.0; 
        DECLARE cur_QuaHan CURSOR LOCAL FAST_FORWARD FOR
            SELECT pm.MaPhieuMuon, bd.MaBanDoc, bd.HoTen,
                   s.MaSach, ds.TenSach, pm.HanTra
            FROM PHIEUMUON pm
            JOIN BANDOC bd ON pm.MaBanDoc = bd.MaBanDoc
            JOIN CT_PHIEUMUON ct ON pm.MaPhieuMuon=ct.MaPhieuMuon
            JOIN SACH s ON ct.MaSach  = s.MaSach
            JOIN DAUSACH ds ON s.MaDauSach = ds.MaDauSach
            WHERE ct.NgayTraThucTe IS NULL
              AND pm.HanTra < CAST(GETDATE() AS DATE);
        OPEN cur_QuaHan;
        FETCH NEXT FROM cur_QuaHan INTO @MaPhieu, @MaBanDoc, @HoTen, @MaSach, @TenSach, @HanTra;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @NgayTre = DATEDIFF(DAY, @HanTra, CAST(GETDATE() AS DATE));
            INSERT INTO #QuaHanBaoCao
            VALUES (@MaPhieu, @MaBanDoc, @HoTen, @MaSach, @TenSach,
                    @HanTra, @NgayTre, @NgayTre * @DonGiaPhat);
            FETCH NEXT FROM cur_QuaHan INTO @MaPhieu, @MaBanDoc, @HoTen, @MaSach, @TenSach, @HanTra;
        END
        CLOSE cur_QuaHan;
        DEALLOCATE cur_QuaHan;

        SELECT * FROM #QuaHanBaoCao ORDER BY SoNgayQuaHan DESC;
        DROP TABLE #QuaHanBaoCao;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_QuaHan') >= 0
        BEGIN
            CLOSE cur_QuaHan;
            DEALLOCATE cur_QuaHan;
        END
        IF OBJECT_ID('tempdb..#QuaHanBaoCao') IS NOT NULL
            DROP TABLE #QuaHanBaoCao;
        DECLARE @ErrMsg      NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrState    INT            = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
EXEC sp_BaoCaoQuaHan;
GO
-----Kiểm tra nhanh
SELECT COUNT(*) FROM DAUSACH;              
SELECT * FROM vw_PhieuQuaHan;            
EXEC sp_ThongKeLuotMuonTheoDauSach;           
EXEC sp_CapNhatPhieuQuaHan_Cursor;           
EXEC sp_BaoCaoQuaHan;                       
