USE master;
GO

IF DB_ID(N'QuanLyToaNha') IS NULL
BEGIN
    CREATE DATABASE QuanLyToaNha;
END
GO

USE QuanLyToaNha;
GO

/* Xoa bang cu neu co - CAN THAN: phan nay se xoa du lieu cu */
IF OBJECT_ID(N'dbo.ThanhToan', N'U') IS NOT NULL DROP TABLE dbo.ThanhToan;
IF OBJECT_ID(N'dbo.ChiTietHoaDon', N'U') IS NOT NULL DROP TABLE dbo.ChiTietHoaDon;
IF OBJECT_ID(N'dbo.HoaDon', N'U') IS NOT NULL DROP TABLE dbo.HoaDon;
IF OBJECT_ID(N'dbo.SuDungDichVu', N'U') IS NOT NULL DROP TABLE dbo.SuDungDichVu;
IF OBJECT_ID(N'dbo.DichVu', N'U') IS NOT NULL DROP TABLE dbo.DichVu;
IF OBJECT_ID(N'dbo.DatCoc', N'U') IS NOT NULL DROP TABLE dbo.DatCoc;
IF OBJECT_ID(N'dbo.ChiTietHopDong', N'U') IS NOT NULL DROP TABLE dbo.ChiTietHopDong;
IF OBJECT_ID(N'dbo.HopDong', N'U') IS NOT NULL DROP TABLE dbo.HopDong;
IF OBJECT_ID(N'dbo.LoaiHopDong', N'U') IS NOT NULL DROP TABLE dbo.LoaiHopDong;
IF OBJECT_ID(N'dbo.QuanLyToaNha', N'U') IS NOT NULL DROP TABLE dbo.QuanLyToaNha;
IF OBJECT_ID(N'dbo.TaiKhoan', N'U') IS NOT NULL DROP TABLE dbo.TaiKhoan;
IF OBJECT_ID(N'dbo.NhanVien', N'U') IS NOT NULL DROP TABLE dbo.NhanVien;
IF OBJECT_ID(N'dbo.BoPhan', N'U') IS NOT NULL DROP TABLE dbo.BoPhan;
IF OBJECT_ID(N'dbo.KhachHang', N'U') IS NOT NULL DROP TABLE dbo.KhachHang;
IF OBJECT_ID(N'dbo.Phong', N'U') IS NOT NULL DROP TABLE dbo.Phong;
IF OBJECT_ID(N'dbo.TrangThaiPhong', N'U') IS NOT NULL DROP TABLE dbo.TrangThaiPhong;
IF OBJECT_ID(N'dbo.LoaiPhong', N'U') IS NOT NULL DROP TABLE dbo.LoaiPhong;
IF OBJECT_ID(N'dbo.Tang', N'U') IS NOT NULL DROP TABLE dbo.Tang;
IF OBJECT_ID(N'dbo.ToaNha', N'U') IS NOT NULL DROP TABLE dbo.ToaNha;
GO

CREATE TABLE dbo.ToaNha (
    MaToaNha INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenToaNha NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(255) NOT NULL
);
GO

CREATE TABLE dbo.Tang (
    MaTang INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaToaNha INT NOT NULL,
    SoTang INT NOT NULL,
    CONSTRAINT FK_Tang_ToaNha FOREIGN KEY (MaToaNha) REFERENCES dbo.ToaNha(MaToaNha)
);
GO

CREATE TABLE dbo.LoaiPhong (
    MaLoaiPhong INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenLoaiPhong NVARCHAR(100) NOT NULL,
    GiaCoBan DECIMAL(18,0) NOT NULL
);
GO

CREATE TABLE dbo.TrangThaiPhong (
    MaTrangThai INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenTrangThai NVARCHAR(100) NOT NULL
);
GO

CREATE TABLE dbo.Phong (
    MaPhong INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaTang INT NOT NULL,
    MaLoaiPhong INT NOT NULL,
    MaTrangThai INT NOT NULL,
    DienTich DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Phong_Tang FOREIGN KEY (MaTang) REFERENCES dbo.Tang(MaTang),
    CONSTRAINT FK_Phong_LoaiPhong FOREIGN KEY (MaLoaiPhong) REFERENCES dbo.LoaiPhong(MaLoaiPhong),
    CONSTRAINT FK_Phong_TrangThaiPhong FOREIGN KEY (MaTrangThai) REFERENCES dbo.TrangThaiPhong(MaTrangThai)
);
GO

CREATE TABLE dbo.KhachHang (
    MaKhachHang INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenKhachHang NVARCHAR(100) NOT NULL,
    DienThoai VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NULL,
    CCCD VARCHAR(20) NOT NULL UNIQUE
);
GO

CREATE TABLE dbo.BoPhan (
    MaBoPhan INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenBoPhan NVARCHAR(100) NOT NULL
);
GO

CREATE TABLE dbo.NhanVien (
    MaNhanVien INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenNhanVien NVARCHAR(100) NOT NULL,
    MaBoPhan INT NOT NULL,
    DienThoai VARCHAR(20) NOT NULL,
    CONSTRAINT FK_NhanVien_BoPhan FOREIGN KEY (MaBoPhan) REFERENCES dbo.BoPhan(MaBoPhan)
);
GO

CREATE TABLE dbo.TaiKhoan (
    MaTaiKhoan INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhau VARCHAR(255) NOT NULL,
    MaNhanVien INT NOT NULL UNIQUE,
    CONSTRAINT FK_TaiKhoan_NhanVien FOREIGN KEY (MaNhanVien) REFERENCES dbo.NhanVien(MaNhanVien)
);
GO

CREATE TABLE dbo.QuanLyToaNha (
    MaNhanVien INT NOT NULL,
    MaToaNha INT NOT NULL,
    VaiTro NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_QuanLyToaNha PRIMARY KEY (MaNhanVien, MaToaNha),
    CONSTRAINT FK_QuanLyToaNha_NhanVien FOREIGN KEY (MaNhanVien) REFERENCES dbo.NhanVien(MaNhanVien),
    CONSTRAINT FK_QuanLyToaNha_ToaNha FOREIGN KEY (MaToaNha) REFERENCES dbo.ToaNha(MaToaNha)
);
GO

CREATE TABLE dbo.LoaiHopDong (
    MaLoaiHopDong INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenLoaiHopDong NVARCHAR(100) NOT NULL
);
GO

CREATE TABLE dbo.HopDong (
    MaHopDong INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaKhachHang INT NOT NULL,
    MaLoaiHopDong INT NOT NULL,
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    CONSTRAINT FK_HopDong_KhachHang FOREIGN KEY (MaKhachHang) REFERENCES dbo.KhachHang(MaKhachHang),
    CONSTRAINT FK_HopDong_LoaiHopDong FOREIGN KEY (MaLoaiHopDong) REFERENCES dbo.LoaiHopDong(MaLoaiHopDong)
);
GO

CREATE TABLE dbo.ChiTietHopDong (
    MaChiTiet INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaHopDong INT NOT NULL,
    MaPhong INT NOT NULL,
    GiaThue DECIMAL(18,0) NOT NULL,
    CONSTRAINT FK_ChiTietHopDong_HopDong FOREIGN KEY (MaHopDong) REFERENCES dbo.HopDong(MaHopDong),
    CONSTRAINT FK_ChiTietHopDong_Phong FOREIGN KEY (MaPhong) REFERENCES dbo.Phong(MaPhong)
);
GO

CREATE TABLE dbo.DatCoc (
    MaDatCoc INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaHopDong INT NOT NULL,
    SoTien DECIMAL(18,0) NOT NULL,
    NgayDat DATE NOT NULL,
    CONSTRAINT FK_DatCoc_HopDong FOREIGN KEY (MaHopDong) REFERENCES dbo.HopDong(MaHopDong)
);
GO

CREATE TABLE dbo.DichVu (
    MaDichVu INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenDichVu NVARCHAR(100) NOT NULL,
    GiaDichVu DECIMAL(18,0) NOT NULL
);
GO

CREATE TABLE dbo.SuDungDichVu (
    MaSuDung INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaHopDong INT NOT NULL,
    MaDichVu INT NOT NULL,
    SoLuong INT NOT NULL,
    NgaySuDung DATE NOT NULL,
    CONSTRAINT FK_SuDungDichVu_HopDong FOREIGN KEY (MaHopDong) REFERENCES dbo.HopDong(MaHopDong),
    CONSTRAINT FK_SuDungDichVu_DichVu FOREIGN KEY (MaDichVu) REFERENCES dbo.DichVu(MaDichVu)
);
GO

CREATE TABLE dbo.HoaDon (
    MaHoaDon INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaHopDong INT NOT NULL,
    NgayLap DATE NOT NULL,
    CONSTRAINT FK_HoaDon_HopDong FOREIGN KEY (MaHopDong) REFERENCES dbo.HopDong(MaHopDong)
);
GO

CREATE TABLE dbo.ChiTietHoaDon (
    MaChiTietHD INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaHoaDon INT NOT NULL,
    MoTa NVARCHAR(255) NOT NULL,
    SoTien DECIMAL(18,0) NOT NULL,
    CONSTRAINT FK_ChiTietHoaDon_HoaDon FOREIGN KEY (MaHoaDon) REFERENCES dbo.HoaDon(MaHoaDon)
);
GO

CREATE TABLE dbo.ThanhToan (
    MaThanhToan INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaHoaDon INT NOT NULL,
    SoTien DECIMAL(18,0) NOT NULL,
    NgayThanhToan DATE NOT NULL,
    CONSTRAINT FK_ThanhToan_HoaDon FOREIGN KEY (MaHoaDon) REFERENCES dbo.HoaDon(MaHoaDon)
);
GO

-- 1. Bang ToaNha
SET IDENTITY_INSERT dbo.ToaNha ON;
INSERT INTO dbo.ToaNha (MaToaNha, TenToaNha, DiaChi) VALUES
(1, N'Tòa nhà HP 1', N'Số 1, Đinh Tiên Hoàng, Hải Phòng'),
(2, N'Tòa nhà HP 2', N'Số 12, Lê Lợi, Hải Phòng'),
(3, N'Tòa nhà HP 3', N'Số 45, Trần Phú, Hải Phòng'),
(4, N'Tòa nhà HP 4', N'Số 88, Lạch Tray, Hải Phòng'),
(5, N'Tòa nhà HN 1', N'Số 1, Lê Duẩn, Hà Nội'),
(6, N'Tòa nhà HN 2', N'Số 15, Bà Triệu, Hà Nội'),
(7, N'Tòa nhà HN 3', N'Số 32, Cầu Giấy, Hà Nội'),
(8, N'Tòa nhà HN 4', N'Số 75, Chùa Láng, Hà Nội'),
(9, N'Tòa nhà ĐN 1', N'Số 2, Bạch Đằng, Đà Nẵng'),
(10, N'Tòa nhà ĐN 2', N'Số 18, Lê Đình Dương, Đà Nẵng'),
(11, N'Tòa nhà ĐN 3', N'Số 50, Nguyễn Văn Linh, Đà Nẵng'),
(12, N'Tòa nhà ĐN 4', N'Số 99, 2 Tháng 9, Đà Nẵng'),
(13, N'Tòa nhà HCM 1', N'Số 10, Lê Duẩn, TP. HCM'),
(14, N'Tòa nhà HCM 2', N'Số 45, Nguyễn Huệ, TP. HCM'),
(15, N'Tòa nhà HCM 3', N'Số 120, Cách Mạng Tháng 8, TP. HCM'),
(16, N'Tòa nhà HCM 4', N'Số 322, Võ Văn Tần, TP. HCM'),
(17, N'Tòa nhà CT 1', N'Số 5, Đại lộ Hòa Bình, Cần Thơ'),
(18, N'Tòa nhà CT 2', N'Số 22, Nguyễn Văn Cừ, Cần Thơ'),
(19, N'Tòa nhà CT 3', N'Số 78, 3 tháng 2, Cần Thơ'),
(20, N'Tòa nhà CT 4', N'Số 105, Mậu Thân, Cần Thơ');
SET IDENTITY_INSERT dbo.ToaNha OFF;
GO

-- 2. Bang Tang
SET IDENTITY_INSERT dbo.Tang ON;
INSERT INTO dbo.Tang (MaTang, MaToaNha, SoTang) VALUES
(1, 1, 3), (2, 2, 3), (3, 3, 4), (4, 4, 2), (5, 5, 5),
(6, 6, 3), (7, 7, 4), (8, 8, 3), (9, 9, 3), (10, 10, 4),
(11, 11, 2), (12, 12, 5), (13, 13, 6), (14, 14, 4), (15, 15, 3),
(16, 16, 3), (17, 17, 2), (18, 18, 3), (19, 19, 4), (20, 20, 3);
SET IDENTITY_INSERT dbo.Tang OFF;
GO

-- 3. Bang LoaiPhong
SET IDENTITY_INSERT dbo.LoaiPhong ON;
INSERT INTO dbo.LoaiPhong (MaLoaiPhong, TenLoaiPhong, GiaCoBan) VALUES
(1, N'Phòng Đơn Tiêu Chuẩn', 3000000),
(2, N'Phòng Đôi Tiêu Chuẩn', 5000000),
(3, N'Studio', 7000000),
(4, N'Phòng VIP 1 người', 8000000),
(5, N'Phòng VIP 2 người', 10000000),
(6, N'Căn hộ 1 phòng ngủ', 9000000),
(7, N'Căn hộ 2 phòng ngủ', 14000000),
(8, N'Penthouse', 25000000),
(9, N'Duplex', 18000000),
(10, N'Phòng tập thể', 4000000),
(11, N'Phòng có gác lửng', 5500000),
(12, N'Căn hộ mini', 6000000),
(13, N'Phòng có ban công', 6500000),
(14, N'Phòng hướng phố', 7500000),
(15, N'Phòng hướng hồ', 8500000),
(16, N'Phòng cách âm', 7800000),
(17, N'Phòng cho sinh viên', 2500000),
(18, N'Phòng cho người đi làm', 4500000),
(19, N'Phòng ngắn ngày', 6200000),
(20, N'Phòng dài hạn ưu đãi', 5200000);
SET IDENTITY_INSERT dbo.LoaiPhong OFF;
GO

-- 4. Bang TrangThaiPhong
SET IDENTITY_INSERT dbo.TrangThaiPhong ON;
INSERT INTO dbo.TrangThaiPhong (MaTrangThai, TenTrangThai) VALUES
(1, N'Trống'),
(2, N'Đang thuê'),
(3, N'Bảo trì'),
(4, N'Chờ dọn dẹp'),
(5, N'Đã đặt cọc'),
(6, N'Hủy hợp đồng'),
(7, N'Chờ thanh lý'),
(8, N'Đang sửa chữa lớn'),
(9, N'Niêm phong'),
(10, N'Khóa tạm thời'),
(11, N'Dành cho nhân viên'),
(12, N'Chờ nhận phòng'),
(13, N'Quá hạn thanh toán'),
(14, N'Đang kiểm tra'),
(15, N'Miễn phí sử dụng'),
(16, N'Đóng cửa'),
(17, N'Chuyển đổi công năng'),
(18, N'Cần khử trùng'),
(19, N'Trạng thái khác 1'),
(20, N'Trạng thái khác 2');
SET IDENTITY_INSERT dbo.TrangThaiPhong OFF;
GO

-- 5. Bang Phong
SET IDENTITY_INSERT dbo.Phong ON;
INSERT INTO dbo.Phong (MaPhong, MaTang, MaLoaiPhong, MaTrangThai, DienTich) VALUES
(1, 1, 1, 1, 25.5), (2, 1, 2, 1, 40.0), (3, 2, 3, 2, 50.0), (4, 3, 1, 3, 22.0),
(5, 4, 1, 1, 30.0), (6, 5, 2, 2, 42.5), (7, 5, 1, 1, 26.0), (8, 6, 3, 3, 55.0),
(9, 7, 1, 1, 28.0), (10, 8, 2, 2, 45.0), (11, 9, 1, 1, 35.0), (12, 10, 3, 1, 60.0),
(13, 10, 1, 1, 24.0), (14, 11, 2, 2, 41.0), (15, 12, 1, 1, 32.0), (16, 12, 3, 1, 48.0),
(17, 13, 1, 2, 27.0), (18, 13, 2, 1, 44.0), (19, 14, 1, 3, 29.0), (20, 15, 3, 1, 52.5),
(21, 16, 1, 1, 30.0), (22, 17, 2, 2, 45.0), (23, 18, 1, 1, 33.0), (24, 19, 3, 1, 55.0),
(25, 20, 1, 1, 38.0);
SET IDENTITY_INSERT dbo.Phong OFF;
GO

-- 6. Bang KhachHang
SET IDENTITY_INSERT dbo.KhachHang ON;
INSERT INTO dbo.KhachHang (MaKhachHang, TenKhachHang, DienThoai, Email, CCCD) VALUES
(1, N'Nguyễn Văn An', '0901111111', 'an.nv@example.com', '030101000001'),
(2, N'Trần Thị Bình', '0901111112', 'binh.tt@example.com', '030101000002'),
(3, N'Lê Văn Cường', '0901111113', 'cuong.lv@example.com', '030101000003'),
(4, N'Phạm Thị Dung', '0901111114', 'dung.pt@example.com', '030101000004'),
(5, N'Hoàng Văn Em', '0901111115', 'em.hv@example.com', '030101000005'),
(6, N'Vũ Thị Phượng', '0901111116', 'phuong.vt@example.com', '030101000006'),
(7, N'Đặng Văn Giang', '0901111117', 'giang.dv@example.com', '030101000007'),
(8, N'Bùi Thị Hạnh', '0901111118', 'hanh.bt@example.com', '030101000008'),
(9, N'Ngô Văn Tuấn', '0901111119', 'tuan.nv@example.com', '030101000009'),
(10, N'Dương Thị Lan', '0901111120', 'lan.dt@example.com', '030101000010'),
(11, N'Lý Văn Hùng', '0901111121', 'hung.lv@example.com', '030101000011'),
(12, N'Mai Thị Mai', '0901111122', 'mai.mt@example.com', '030101000012'),
(13, N'Đỗ Văn Nam', '0901111123', 'nam.dv@example.com', '030101000013'),
(14, N'Bế Thị Ngọc', '0901111124', 'ngoc.bt@example.com', '030101000014'),
(15, N'Tạ Văn Quân', '0901111125', 'quan.tv@example.com', '030101000015'),
(16, N'Cao Thị Thu', '0901111126', 'thu.ct@example.com', '030101000016'),
(17, N'Lưu Văn Tùng', '0901111127', 'tung.lv@example.com', '030101000017'),
(18, N'Lâm Thị Uyên', '0901111128', 'uyen.lt@example.com', '030101000018'),
(19, N'Phan Văn Vinh', '0901111129', 'vinh.pv@example.com', '030101000019'),
(20, N'Hồ Thị Xuyến', '0901111130', 'xuyen.ht@example.com', '030101000020'),
(21, N'Đoàn Văn Phúc', '0901111131', 'phuc.dv@example.com', '030101000021'),
(22, N'Ngô Thị Thúy', '0901111132', 'thuy.nt@example.com', '030101000022'),
(23, N'Trịnh Văn Đại', '0901111133', 'dai.tv@example.com', '030101000023'),
(24, N'Lê Thị Thu Thủy', '0901111134', 'thuy.ltt@example.com', '030101000024'),
(25, N'Vương Văn Lợi', '0901111135', 'loi.vv@example.com', '030101000025');
SET IDENTITY_INSERT dbo.KhachHang OFF;
GO

-- 7. Bang BoPhan
SET IDENTITY_INSERT dbo.BoPhan ON;
INSERT INTO dbo.BoPhan (MaBoPhan, TenBoPhan) VALUES
(1, N'Kỹ thuật'),
(2, N'Kinh doanh'),
(3, N'Chăm sóc khách hàng'),
(4, N'Marketing'),
(5, N'Kế toán'),
(6, N'Nhân sự'),
(7, N'Hành chính'),
(8, N'Bảo vệ'),
(9, N'Vệ sinh'),
(10, N'Lễ tân'),
(11, N'Quản lý dự án'),
(12, N'Phát triển sản phẩm'),
(13, N'IT Support'),
(14, N'Pháp lý'),
(15, N'Truyền thông'),
(16, N'Đào tạo'),
(17, N'Đối ngoại'),
(18, N'Kiểm toán nội bộ'),
(19, N'Nghiên cứu thị trường'),
(20, N'Chăm sóc sức khỏe');
SET IDENTITY_INSERT dbo.BoPhan OFF;
GO

-- 8. Bang NhanVien
SET IDENTITY_INSERT dbo.NhanVien ON;
INSERT INTO dbo.NhanVien (MaNhanVien, TenNhanVien, MaBoPhan, DienThoai) VALUES
(1, N'Trần Đại Nghĩa', 1, '0981234567'),
(2, N'Lê Thanh Hà', 2, '0981234568'),
(3, N'Nguyễn Thu Thảo', 3, '0981234569'),
(4, N'Phạm Văn Minh', 2, '0981234570'),
(5, N'Vũ Thị Hoa', 1, '0981234571'),
(6, N'Hoàng Nam', 4, '0981234572'),
(7, N'Đặng Phương', 5, '0981234573'),
(8, N'Ngô Dũng', 6, '0981234574'),
(9, N'Bùi Hưng', 7, '0981234575'),
(10, N'Dương Lan', 8, '0981234576'),
(11, N'Lý Hùng', 9, '0981234577'),
(12, N'Mai Mai', 10, '0981234578'),
(13, N'Đỗ Nam', 11, '0981234579'),
(14, N'Bế Ngọc', 12, '0981234580'),
(15, N'Tạ Quân', 13, '0981234581'),
(16, N'Cao Thu', 14, '0981234582'),
(17, N'Lưu Tùng', 15, '0981234583'),
(18, N'Lâm Uyên', 16, '0981234584'),
(19, N'Phan Vinh', 17, '0981234585'),
(20, N'Hồ Xuyến', 18, '0981234586');
SET IDENTITY_INSERT dbo.NhanVien OFF;
GO

-- 9. Bang TaiKhoan
SET IDENTITY_INSERT dbo.TaiKhoan ON;
INSERT INTO dbo.TaiKhoan (MaTaiKhoan, TenDangNhap, MatKhau, MaNhanVien) VALUES
(1, 'nghiatd', '123456', 1),
(2, 'halt', '123456', 2),
(3, 'thaont', '123456', 3),
(4, 'minhpv', '123456', 4),
(5, 'hoavt', '123456', 5),
(6, 'namh', '123456', 6),
(7, 'phuongd', '123456', 7),
(8, 'dungn', '123456', 8),
(9, 'hungb', '123456', 9),
(10, 'land', '123456', 10),
(11, 'hungl', '123456', 11),
(12, 'maim', '123456', 12),
(13, 'namd', '123456', 13),
(14, 'ngocb', '123456', 14),
(15, 'quant', '123456', 15),
(16, 'thuc', '123456', 16),
(17, 'tungl', '123456', 17),
(18, 'uyenl', '123456', 18),
(19, 'vinhp', '123456', 19),
(20, 'xuyenh', '123456', 20);
SET IDENTITY_INSERT dbo.TaiKhoan OFF;
GO

-- 10. Bang QuanLyToaNha
INSERT INTO dbo.QuanLyToaNha (MaNhanVien, MaToaNha, VaiTro) VALUES
(1, 1, N'Quản lý kỹ thuật HP'),
(2, 5, N'Quản lý thuê phòng HN'),
(3, 9, N'Chăm sóc KH ĐN'),
(4, 13, N'Kinh doanh HCM'),
(5, 17, N'Quản lý kỹ thuật CT'),
(6, 2, N'Marketing HP'),
(7, 6, N'Kế toán HN'),
(8, 10, N'Nhân sự ĐN'),
(9, 14, N'Hành chính HCM'),
(10, 18, N'Bảo vệ CT'),
(11, 3, N'Ve sinh HP'),
(12, 7, N'Lễ tân HN'),
(13, 11, N'Quản lý ĐN'),
(14, 15, N'Sản phẩm HCM'),
(15, 19, N'IT Support CT'),
(16, 4, N'Pháp lý HP'),
(17, 8, N'Truyền thông HN'),
(18, 12, N'Đào tạo ĐN'),
(19, 16, N'Đối ngoại HCM'),
(20, 20, N'Kiểm toán CT');
GO

-- 11. Bang LoaiHopDong
SET IDENTITY_INSERT dbo.LoaiHopDong ON;
INSERT INTO dbo.LoaiHopDong (MaLoaiHopDong, TenLoaiHopDong) VALUES
(1, N'Hợp đồng dài hạn (1 năm)'),
(2, N'Hợp đồng ngắn hạn (6 tháng)'),
(3, N'Hợp đồng ngắn hạn (3 tháng)'),
(4, N'Hợp đồng theo tháng'),
(5, N'Hợp đồng theo tuần'),
(6, N'Hợp đồng theo ngày'),
(7, N'Hợp đồng cho doanh nghiệp'),
(8, N'Hợp đồng cho sinh viên'),
(9, N'Hợp đồng gia hạn'),
(10, N'Hợp đồng đặc biệt'),
(11, N'Hợp đồng ưu đãi mùa hè'),
(12, N'Hợp đồng thử nghiệm'),
(13, N'Hợp đồng trả góp'),
(14, N'Hợp đồng ký gửi'),
(15, N'Hợp đồng hợp tác'),
(16, N'Hợp đồng nhóm'),
(17, N'Hợp đồng cá nhân'),
(18, N'Hợp đồng liên kết'),
(19, N'Hợp đồng chuyển nhượng'),
(20, N'Hợp đồng vô thời hạn');
SET IDENTITY_INSERT dbo.LoaiHopDong OFF;
GO

-- 12. Bang HopDong
SET IDENTITY_INSERT dbo.HopDong ON;
INSERT INTO dbo.HopDong (MaHopDong, MaKhachHang, MaLoaiHopDong, NgayBatDau, NgayKetThuc) VALUES
(1, 1, 1, '2025-01-01', '2026-01-01'),
(2, 2, 2, '2025-02-01', '2025-08-01'),
(3, 3, 1, '2025-03-01', '2026-03-01'),
(4, 4, 2, '2025-04-01', '2025-10-01'),
(5, 5, 1, '2025-05-01', '2026-05-01'),
(6, 6, 1, '2025-06-01', '2026-06-01'),
(7, 7, 2, '2025-07-01', '2026-01-01'),
(8, 8, 1, '2025-08-01', '2026-08-01'),
(9, 9, 2, '2025-09-01', '2026-03-01'),
(10, 10, 1, '2025-10-01', '2026-10-01'),
(11, 11, 1, '2025-11-01', '2026-11-01'),
(12, 12, 2, '2025-12-01', '2026-06-01'),
(13, 13, 1, '2026-01-01', '2027-01-01'),
(14, 14, 1, '2026-02-01', '2027-02-01'),
(15, 15, 2, '2026-03-01', '2026-09-01'),
(16, 16, 1, '2026-04-01', '2027-04-01'),
(17, 17, 2, '2026-05-01', '2026-11-01'),
(18, 18, 1, '2026-06-01', '2027-06-01'),
(19, 19, 1, '2026-07-01', '2027-07-01'),
(20, 20, 2, '2026-08-01', '2027-02-01'),
(21, 21, 1, '2026-09-01', '2027-09-01'),
(22, 22, 2, '2026-10-01', '2027-04-01'),
(23, 23, 1, '2026-11-01', '2027-11-01'),
(24, 24, 1, '2026-12-01', '2027-12-01'),
(25, 25, 2, '2027-01-01', '2028-01-01');
SET IDENTITY_INSERT dbo.HopDong OFF;
GO

-- 13. Bang ChiTietHopDong
SET IDENTITY_INSERT dbo.ChiTietHopDong ON;
INSERT INTO dbo.ChiTietHopDong (MaChiTiet, MaHopDong, MaPhong, GiaThue) VALUES
(1, 1, 1, 3500000), (2, 2, 2, 4500000), (3, 3, 3, 6500000), (4, 4, 4, 3200000),
(5, 5, 5, 3000000), (6, 6, 6, 4200000), (7, 7, 7, 3000000), (8, 8, 8, 6000000),
(9, 9, 9, 3100000), (10, 10, 10, 4300000), (11, 11, 11, 3500000), (12, 12, 12, 6200000),
(13, 13, 13, 2800000), (14, 14, 14, 4100000), (15, 15, 15, 3200000), (16, 16, 16, 4800000),
(17, 17, 17, 2900000), (18, 18, 18, 4300000), (19, 19, 19, 3000000), (20, 20, 20, 5200000),
(21, 21, 21, 3400000), (22, 22, 22, 4600000), (23, 23, 23, 3200000), (24, 24, 24, 4900000),
(25, 25, 25, 5500000);
SET IDENTITY_INSERT dbo.ChiTietHopDong OFF;
GO

-- 14. Bang DatCoc
SET IDENTITY_INSERT dbo.DatCoc ON;
INSERT INTO dbo.DatCoc (MaDatCoc, MaHopDong, SoTien, NgayDat) VALUES
(1, 1, 3500000, '2024-12-25'), (2, 2, 4500000, '2025-01-15'), (3, 3, 6500000, '2025-02-20'),
(4, 4, 3200000, '2025-03-10'), (5, 5, 3000000, '2025-04-15'), (6, 6, 4200000, '2025-05-20'),
(7, 7, 3000000, '2025-06-12'), (8, 8, 6000000, '2025-07-25'), (9, 9, 3100000, '2025-08-18'),
(10, 10, 4300000, '2025-09-22'), (11, 11, 3500000, '2025-10-28'), (12, 12, 6200000, '2025-11-05'),
(13, 13, 2800000, '2025-12-10'), (14, 14, 4100000, '2026-01-15'), (15, 15, 3200000, '2026-02-18'),
(16, 16, 4800000, '2026-03-20'), (17, 17, 2900000, '2026-04-12'), (18, 18, 4300000, '2026-05-08'),
(19, 19, 3000000, '2026-06-15'), (20, 20, 5200000, '2026-07-20'), (21, 21, 3400000, '2026-08-10'),
(22, 22, 4600000, '2026-09-15'), (23, 23, 3200000, '2026-10-20'), (24, 24, 4900000, '2026-11-10'),
(25, 25, 5500000, '2026-12-05');
SET IDENTITY_INSERT dbo.DatCoc OFF;
GO

-- 15. Bang DichVu
SET IDENTITY_INSERT dbo.DichVu ON;
INSERT INTO dbo.DichVu (MaDichVu, TenDichVu, GiaDichVu) VALUES
(1, N'Điện', 3500),
(2, N'Nước', 25000),
(3, N'Internet', 150000),
(4, N'Vệ sinh', 100000),
(5, N'Gửi xe', 200000),
(6, N'Giặt là', 50000),
(7, N'Nước uống đóng bình', 20000),
(8, N'Cáp truyền hình', 50000),
(9, N'Phí quản lý tòa nhà', 200000),
(10, N'Dịch vụ sửa chữa', 100000),
(11, N'Bảo vệ 24/7', 150000),
(12, N'Phí sử dụng hồ bơi', 300000),
(13, N'Phí sử dụng phòng Gym', 250000),
(14, N'Sân tennis', 400000),
(15, N'Dịch vụ in ấn', 30000),
(16, N'Thuê đồ gia dụng', 200000),
(17, N'Dọn phòng định kỳ', 150000),
(18, N'Phí gửi xe hơi', 500000),
(19, N'Điểm tâm sáng', 50000),
(20, N'Dịch vụ đưa đón', 1000000);
SET IDENTITY_INSERT dbo.DichVu OFF;
GO

-- 16. Bang SuDungDichVu
SET IDENTITY_INSERT dbo.SuDungDichVu ON;
INSERT INTO dbo.SuDungDichVu (MaSuDung, MaHopDong, MaDichVu, SoLuong, NgaySuDung) VALUES
(1, 1, 1, 150, '2025-02-01'), (2, 2, 2, 20, '2025-03-01'), (3, 3, 3, 1, '2025-04-01'),
(4, 4, 4, 1, '2025-05-01'), (5, 5, 5, 2, '2025-06-01'), (6, 6, 1, 180, '2025-07-01'),
(7, 7, 2, 25, '2025-08-01'), (8, 8, 3, 1, '2025-09-01'), (9, 9, 4, 1, '2025-10-01'),
(10, 10, 5, 1, '2025-11-01'), (11, 11, 1, 160, '2025-12-01'), (12, 12, 2, 18, '2026-01-01'),
(13, 13, 3, 1, '2026-02-01'), (14, 14, 4, 1, '2026-03-01'), (15, 15, 5, 2, '2026-04-01'),
(16, 16, 1, 200, '2026-05-01'), (17, 17, 2, 22, '2026-06-01'), (18, 18, 3, 1, '2026-07-01'),
(19, 19, 4, 1, '2026-08-01'), (20, 20, 5, 1, '2026-09-01'), (21, 21, 1, 170, '2026-10-01'),
(22, 22, 2, 25, '2026-11-01'), (23, 23, 3, 1, '2026-12-01'), (24, 24, 4, 1, '2027-01-01'),
(25, 25, 5, 1, '2027-02-01');
SET IDENTITY_INSERT dbo.SuDungDichVu OFF;
GO

-- 17. Bang HoaDon
SET IDENTITY_INSERT dbo.HoaDon ON;
INSERT INTO dbo.HoaDon (MaHoaDon, MaHopDong, NgayLap) VALUES
(1, 1, '2025-02-05'), (2, 2, '2025-03-05'), (3, 3, '2025-04-05'),
(4, 4, '2025-05-05'), (5, 5, '2025-06-05'), (6, 6, '2025-07-05'),
(7, 7, '2025-08-05'), (8, 8, '2025-09-05'), (9, 9, '2025-10-05'),
(10, 10, '2025-11-05'), (11, 11, '2025-12-05'), (12, 12, '2026-01-05'),
(13, 13, '2026-02-05'), (14, 14, '2026-03-05'), (15, 15, '2026-04-05'),
(16, 16, '2026-05-05'), (17, 17, '2026-06-05'), (18, 18, '2026-07-05'),
(19, 19, '2026-08-05'), (20, 20, '2026-09-05'), (21, 21, '2026-10-05'),
(22, 22, '2026-11-05'), (23, 23, '2026-12-05'), (24, 24, '2027-01-05'), (25, 25, '2027-02-05');
SET IDENTITY_INSERT dbo.HoaDon OFF;
GO

-- 18. Bang ChiTietHoaDon
SET IDENTITY_INSERT dbo.ChiTietHoaDon ON;
INSERT INTO dbo.ChiTietHoaDon (MaChiTietHD, MaHoaDon, MoTa, SoTien) VALUES
(1, 1, N'Tiền thuê phòng tháng 1', 3500000), (2, 2, N'Tiền thuê phòng tháng 2', 4500000),
(3, 3, N'Tiền thuê phòng tháng 3', 6500000), (4, 4, N'Tiền thuê phòng tháng 4', 3200000),
(5, 5, N'Tiền thuê phòng tháng 5', 3000000), (6, 6, N'Tiền thuê phòng tháng 6', 4200000),
(7, 7, N'Tiền thuê phòng tháng 7', 3000000), (8, 8, N'Tiền thuê phòng tháng 8', 6000000),
(9, 9, N'Tiền thuê phòng tháng 9', 3100000), (10, 10, N'Tiền thuê phòng tháng 10', 4300000),
(11, 11, N'Tiền thuê phòng tháng 11', 3500000), (12, 12, N'Tiền thuê phòng tháng 12', 6200000),
(13, 13, N'Tiền thuê phòng tháng 1', 2800000), (14, 14, N'Tiền thuê phòng tháng 2', 4100000),
(15, 15, N'Tiền thuê phòng tháng 3', 3200000), (16, 16, N'Tiền thuê phòng tháng 4', 4800000),
(17, 17, N'Tiền thuê phòng tháng 5', 2900000), (18, 18, N'Tiền thuê phòng tháng 6', 4300000),
(19, 19, N'Tiền thuê phòng tháng 7', 3000000), (20, 20, N'Tiền thuê phòng tháng 8', 5200000),
(21, 21, N'Tiền thuê phòng tháng 9', 3400000), (22, 22, N'Tiền thuê phòng tháng 10', 4600000),
(23, 23, N'Tiền thuê phòng tháng 11', 3200000), (24, 24, N'Tiền thuê phòng tháng 12', 4900000),
(25, 25, N'Tiền thuê phòng tháng 1', 5500000);
SET IDENTITY_INSERT dbo.ChiTietHoaDon OFF;
GO

-- 19. Bang ThanhToan
SET IDENTITY_INSERT dbo.ThanhToan ON;
INSERT INTO dbo.ThanhToan (MaThanhToan, MaHoaDon, SoTien, NgayThanhToan) VALUES
(1, 1, 3500000, '2025-02-06'), (2, 2, 4500000, '2025-03-06'), (3, 3, 6500000, '2025-04-06'),
(4, 4, 3200000, '2025-05-06'), (5, 5, 3000000, '2025-06-06'), (6, 6, 4200000, '2025-07-06'),
(7, 7, 3000000, '2025-08-06'), (8, 8, 6000000, '2025-09-06'), (9, 9, 3100000, '2025-10-06'),
(10, 10, 4300000, '2025-11-06'), (11, 11, 3500000, '2025-12-06'), (12, 12, 6200000, '2026-01-06'),
(13, 13, 2800000, '2026-02-06'), (14, 14, 4100000, '2026-03-06'), (15, 15, 3200000, '2026-04-06'),
(16, 16, 4800000, '2026-05-06'), (17, 17, 2900000, '2026-06-06'), (18, 18, 4300000, '2026-07-06'),
(19, 19, 3000000, '2026-08-06'), (20, 20, 5200000, '2026-09-06'), (21, 21, 3400000, '2026-10-06'),
(22, 22, 4600000, '2026-11-06'), (23, 23, 3200000, '2026-12-06'), (24, 24, 4900000, '2027-01-06'),
(25, 25, 5500000, '2027-02-06');
SET IDENTITY_INSERT dbo.ThanhToan OFF;
GO
