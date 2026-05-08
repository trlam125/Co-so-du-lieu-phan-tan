/* =========================================================
   SQL Server: QUAN_LY_XE DEMO - LITE FOR MERGE REPLICATION
   KHONG dung SINGLE_USER
   - CO rowguid cho tat ca bang
   ========================================================= */

IF DB_ID('quan_ly_xe_demo') IS NULL
BEGIN
    CREATE DATABASE quan_ly_xe_demo;
END;
GO

USE quan_ly_xe_demo;
GO

/* =========================================================
   Neu database tung bat replication, co the don metadata cu
   ========================================================= */
-- BEGIN TRY
--     EXEC sp_removedbreplication;
-- END TRY
-- BEGIN CATCH
--     PRINT 'sp_removedbreplication skipped: ' + ERROR_MESSAGE();
-- END CATCH;
-- GO

/* =========================================================
   Xoa bang cu neu ton tai
   ========================================================= */
DROP TABLE IF EXISTS dbo.thanh_toan;
GO
DROP TABLE IF EXISTS dbo.bao_duong;
GO
DROP TABLE IF EXISTS dbo.giao_dich;
GO
DROP TABLE IF EXISTS dbo.xe;
GO
DROP TABLE IF EXISTS dbo.khach_hang;
GO
DROP TABLE IF EXISTS dbo.chi_nhanh;
GO

/* =========================
   0) CHI_NHANH
   ========================= */
CREATE TABLE dbo.chi_nhanh (
    chi_nhanh_id BIGINT IDENTITY(1,1) NOT NULL,
    ten_chi_nhanh VARCHAR(120) NOT NULL,
    dia_chi VARCHAR(255) NULL,
    sdt VARCHAR(30) NULL,
    ngay_tao DATETIME NOT NULL CONSTRAINT DF_chi_nhanh_ngay_tao DEFAULT GETDATE(),
    rowguid UNIQUEIDENTIFIER NOT NULL ROWGUIDCOL
        CONSTRAINT DF_chi_nhanh_rowguid DEFAULT NEWSEQUENTIALID(),

    CONSTRAINT PK_chi_nhanh PRIMARY KEY (chi_nhanh_id),
    CONSTRAINT UQ_chi_nhanh_ten UNIQUE (ten_chi_nhanh)
);
GO

CREATE UNIQUE INDEX UQ_chi_nhanh_rowguid ON dbo.chi_nhanh(rowguid);
GO
CREATE INDEX IX_chi_nhanh_sdt ON dbo.chi_nhanh(sdt);
GO

/* =========================
   1) KHACH_HANG
   ========================= */
CREATE TABLE dbo.khach_hang (
    khach_hang_id BIGINT IDENTITY(1,1) NOT NULL,
    loai_khach VARCHAR(20) NOT NULL
        CONSTRAINT DF_khach_hang_loai DEFAULT 'CA_NHAN',
    ho_ten VARCHAR(120) NOT NULL,
    sdt VARCHAR(30) NULL,
    email VARCHAR(120) NULL,
    dia_chi VARCHAR(255) NULL,
    cccd VARCHAR(30) NULL,
    mst VARCHAR(30) NULL,
    ngay_tao DATETIME NOT NULL CONSTRAINT DF_khach_hang_ngay_tao DEFAULT GETDATE(),
    rowguid UNIQUEIDENTIFIER NOT NULL ROWGUIDCOL
        CONSTRAINT DF_khach_hang_rowguid DEFAULT NEWSEQUENTIALID(),

    CONSTRAINT PK_khach_hang PRIMARY KEY (khach_hang_id),
    CONSTRAINT CK_khach_hang_loai CHECK (loai_khach IN ('CA_NHAN','CONG_TY')),
    CONSTRAINT CK_khach_hang_giay_to CHECK (
        (loai_khach = 'CA_NHAN' AND cccd IS NOT NULL AND mst IS NULL)
        OR
        (loai_khach = 'CONG_TY' AND mst IS NOT NULL AND cccd IS NULL)
    )
);
GO

CREATE UNIQUE INDEX UQ_khach_hang_rowguid ON dbo.khach_hang(rowguid);
GO
CREATE UNIQUE INDEX UQ_khach_hang_cccd ON dbo.khach_hang(cccd) WHERE cccd IS NOT NULL;
GO
CREATE UNIQUE INDEX UQ_khach_hang_mst ON dbo.khach_hang(mst) WHERE mst IS NOT NULL;
GO
CREATE INDEX IX_khach_hang_sdt ON dbo.khach_hang(sdt);
GO

/* =========================
   2) XE
   ========================= */
CREATE TABLE dbo.xe (
    xe_id BIGINT IDENTITY(1,1) NOT NULL,
    chi_nhanh_id BIGINT NOT NULL,
    so_khung VARCHAR(40) NOT NULL,
    bien_so VARCHAR(20) NULL,
    hang_xe VARCHAR(60) NULL,
    dong_xe VARCHAR(60) NULL,
    nam_sx INT NULL,
    mau_sac VARCHAR(30) NULL,
    so_km_hien_tai INT NOT NULL CONSTRAINT DF_xe_so_km DEFAULT 0,
    gia_thue_ngay DECIMAL(12,2) NOT NULL CONSTRAINT DF_xe_gia_thue DEFAULT 0,
    gia_ban_niem_yet DECIMAL(12,2) NOT NULL CONSTRAINT DF_xe_gia_ban DEFAULT 0,
    trang_thai VARCHAR(20) NOT NULL CONSTRAINT DF_xe_trang_thai DEFAULT 'SAN_SANG',
    ghi_chu VARCHAR(255) NULL,
    ngay_tao DATETIME NOT NULL CONSTRAINT DF_xe_ngay_tao DEFAULT GETDATE(),
    rowguid UNIQUEIDENTIFIER NOT NULL ROWGUIDCOL
        CONSTRAINT DF_xe_rowguid DEFAULT NEWSEQUENTIALID(),

    CONSTRAINT PK_xe PRIMARY KEY (xe_id),
    CONSTRAINT FK_xe_chi_nhanh FOREIGN KEY (chi_nhanh_id)
        REFERENCES dbo.chi_nhanh(chi_nhanh_id),
    CONSTRAINT UQ_xe_so_khung UNIQUE (so_khung),
    CONSTRAINT CK_xe_trang_thai CHECK (trang_thai IN ('SAN_SANG','DANG_THUE','DANG_GIU','BAO_DUONG','DA_BAN')),
    CONSTRAINT CK_xe_so_km CHECK (so_km_hien_tai >= 0),
    CONSTRAINT CK_xe_gia_thue CHECK (gia_thue_ngay >= 0),
    CONSTRAINT CK_xe_gia_ban CHECK (gia_ban_niem_yet >= 0)
);
GO

CREATE UNIQUE INDEX UQ_xe_rowguid ON dbo.xe(rowguid);
GO
CREATE UNIQUE INDEX UQ_xe_bien_so ON dbo.xe(bien_so) WHERE bien_so IS NOT NULL;
GO
CREATE INDEX IX_xe_chi_nhanh ON dbo.xe(chi_nhanh_id);
GO
CREATE INDEX IX_xe_trang_thai ON dbo.xe(trang_thai);
GO

/* =========================
   3) GIAO_DICH
   ========================= */
CREATE TABLE dbo.giao_dich (
    giao_dich_id BIGINT IDENTITY(1,1) NOT NULL,
    loai_gd VARCHAR(10) NOT NULL,
    trang_thai VARCHAR(20) NOT NULL CONSTRAINT DF_giao_dich_trang_thai DEFAULT 'DANG_MO',
    khach_hang_id BIGINT NOT NULL,
    xe_id BIGINT NOT NULL,
    ngay_tao DATETIME NOT NULL CONSTRAINT DF_giao_dich_ngay_tao DEFAULT GETDATE(),

    /* THUE */
    ngay_bat_dau DATE NULL,
    ngay_ket_thuc_du_kien DATE NULL,
    ngay_ket_thuc_thuc_te DATE NULL,
    don_gia_ngay DECIMAL(12,2) NULL,
    tien_coc DECIMAL(12,2) NULL,
    km_giao INT NULL,
    km_tra INT NULL,
    phat_tre DECIMAL(12,2) NULL CONSTRAINT DF_giao_dich_phat_tre DEFAULT 0,
    phat_hu_hong DECIMAL(12,2) NULL CONSTRAINT DF_giao_dich_phat_hu_hong DEFAULT 0,

    /* BAN / MUA */
    gia_giao_dich DECIMAL(12,2) NULL,

    rowguid UNIQUEIDENTIFIER NOT NULL ROWGUIDCOL
        CONSTRAINT DF_giao_dich_rowguid DEFAULT NEWSEQUENTIALID(),

    CONSTRAINT PK_giao_dich PRIMARY KEY (giao_dich_id),
    CONSTRAINT FK_giao_dich_khach_hang FOREIGN KEY (khach_hang_id)
        REFERENCES dbo.khach_hang(khach_hang_id),
    CONSTRAINT FK_giao_dich_xe FOREIGN KEY (xe_id)
        REFERENCES dbo.xe(xe_id),

    CONSTRAINT CK_giao_dich_loai CHECK (loai_gd IN ('THUE','BAN','MUA')),
    CONSTRAINT CK_giao_dich_trang_thai CHECK (trang_thai IN ('DANG_MO','DA_DONG','DA_HUY')),
    CONSTRAINT CK_giao_dich_tien CHECK (
        (don_gia_ngay IS NULL OR don_gia_ngay >= 0) AND
        (tien_coc IS NULL OR tien_coc >= 0) AND
        (phat_tre IS NULL OR phat_tre >= 0) AND
        (phat_hu_hong IS NULL OR phat_hu_hong >= 0) AND
        (gia_giao_dich IS NULL OR gia_giao_dich >= 0)
    ),
    CONSTRAINT CK_giao_dich_km CHECK (
        (km_giao IS NULL OR km_giao >= 0) AND
        (km_tra IS NULL OR km_tra >= 0) AND
        (km_giao IS NULL OR km_tra IS NULL OR km_tra >= km_giao)
    ),
    CONSTRAINT CK_giao_dich_thue CHECK (
        (loai_gd <> 'THUE')
        OR
        (
            ngay_bat_dau IS NOT NULL
            AND ngay_ket_thuc_du_kien IS NOT NULL
            AND don_gia_ngay IS NOT NULL
            AND ngay_ket_thuc_du_kien >= ngay_bat_dau
        )
    ),
    CONSTRAINT CK_giao_dich_ban_mua CHECK (
        (loai_gd NOT IN ('BAN','MUA'))
        OR
        (gia_giao_dich IS NOT NULL)
    )
);
GO

CREATE UNIQUE INDEX UQ_giao_dich_rowguid ON dbo.giao_dich(rowguid);
GO
CREATE INDEX IX_giao_dich_xe ON dbo.giao_dich(xe_id, loai_gd, trang_thai);
GO
CREATE INDEX IX_giao_dich_khach_hang ON dbo.giao_dich(khach_hang_id, loai_gd, trang_thai);
GO
CREATE INDEX IX_giao_dich_ngay_tao ON dbo.giao_dich(ngay_tao);
GO

/* =========================
   4) THANH_TOAN
   ========================= */
CREATE TABLE dbo.thanh_toan (
    thanh_toan_id BIGINT IDENTITY(1,1) NOT NULL,
    giao_dich_id BIGINT NOT NULL,
    ngay_tt DATETIME NOT NULL CONSTRAINT DF_thanh_toan_ngay DEFAULT GETDATE(),
    so_tien DECIMAL(12,2) NOT NULL,
    phuong_thuc VARCHAR(20) NOT NULL CONSTRAINT DF_thanh_toan_phuong_thuc DEFAULT 'TIEN_MAT',
    ghi_chu VARCHAR(255) NULL,
    rowguid UNIQUEIDENTIFIER NOT NULL ROWGUIDCOL
        CONSTRAINT DF_thanh_toan_rowguid DEFAULT NEWSEQUENTIALID(),

    CONSTRAINT PK_thanh_toan PRIMARY KEY (thanh_toan_id),
    CONSTRAINT FK_thanh_toan_giao_dich FOREIGN KEY (giao_dich_id)
        REFERENCES dbo.giao_dich(giao_dich_id),
    CONSTRAINT CK_thanh_toan_phuong_thuc CHECK (phuong_thuc IN ('TIEN_MAT','CHUYEN_KHOAN','THE','VI_DIEN_TU')),
    CONSTRAINT CK_thanh_toan_so_tien CHECK (so_tien > 0)
);
GO

CREATE UNIQUE INDEX UQ_thanh_toan_rowguid ON dbo.thanh_toan(rowguid);
GO
CREATE INDEX IX_thanh_toan_giao_dich ON dbo.thanh_toan(giao_dich_id, ngay_tt);
GO

/* =========================
   5) BAO_DUONG
   ========================= */
CREATE TABLE dbo.bao_duong (
    bao_duong_id BIGINT IDENTITY(1,1) NOT NULL,
    xe_id BIGINT NOT NULL,
    ngay_bd DATE NOT NULL,
    loai_bd VARCHAR(60) NOT NULL,
    so_km INT NULL,
    chi_phi DECIMAL(12,2) NOT NULL CONSTRAINT DF_bao_duong_chi_phi DEFAULT 0,
    ghi_chu VARCHAR(255) NULL,
    rowguid UNIQUEIDENTIFIER NOT NULL ROWGUIDCOL
        CONSTRAINT DF_bao_duong_rowguid DEFAULT NEWSEQUENTIALID(),

    CONSTRAINT PK_bao_duong PRIMARY KEY (bao_duong_id),
    CONSTRAINT FK_bao_duong_xe FOREIGN KEY (xe_id)
        REFERENCES dbo.xe(xe_id),
    CONSTRAINT CK_bao_duong_so_km CHECK (so_km IS NULL OR so_km >= 0),
    CONSTRAINT CK_bao_duong_chi_phi CHECK (chi_phi >= 0)
);
GO

CREATE UNIQUE INDEX UQ_bao_duong_rowguid ON dbo.bao_duong(rowguid);
GO
CREATE INDEX IX_bao_duong_xe ON dbo.bao_duong(xe_id, ngay_bd);
GO

/* =========================================================
   DATA
   ========================================================= */

/* CHI_NHANH */
INSERT INTO dbo.chi_nhanh(ten_chi_nhanh, dia_chi, sdt) VALUES
('CN Ha Noi',  '120 Nguyen Trai, Thanh Xuan, Ha Noi', '024-1111'),
('CN HCM',     '85 Dien Bien Phu, Binh Thanh, TP.HCM', '028-2222');
GO

/* KHACH_HANG */
INSERT INTO dbo.khach_hang(loai_khach, ho_ten, sdt, email, dia_chi, cccd, mst) VALUES
('CA_NHAN','Nguyen Van A',      '0900000001','a@gmail.com','Cau Giay, Ha Noi',       '012345678901', NULL),
('CA_NHAN','Tran Thi B',        '0900000002','b@gmail.com','Dong Da, Ha Noi',        '012345678902', NULL),
('CA_NHAN','Le Van C',          '0900000003','c@gmail.com','Thanh Xuan, Ha Noi',     '012345678903', NULL),
('CA_NHAN','Pham Thi D',        '0900000004','d@gmail.com','Quan 3, TP.HCM',         '012345678904', NULL),
('CA_NHAN','Hoang Van E',       '0900000005','e@gmail.com','Thu Duc, TP.HCM',        '012345678905', NULL),
('CA_NHAN','Vu Thi F',          '0900000006','f@gmail.com','Ha Dong, Ha Noi',        '012345678906', NULL),
('CA_NHAN','Do Van G',          '0900000007','g@gmail.com','Go Vap, TP.HCM',         '012345678907', NULL),
('CA_NHAN','Bui Thi H',         '0900000008','h@gmail.com','Ba Dinh, Ha Noi',        '012345678908', NULL),
('CA_NHAN','Dang Van I',        '0900000009','i@gmail.com','Tan Binh, TP.HCM',       '012345678909', NULL),
('CA_NHAN','Nguyen Thi K',      '0900000010','k@gmail.com','Binh Thanh, TP.HCM',     '012345678910', NULL),

('CONG_TY','Cong ty Oto Bac',   '0900000101','bac@corp.com','Nam Tu Liem, Ha Noi',   NULL, '0109999999'),
('CONG_TY','Cong ty Xe Sai Gon','0900000102','sg@corp.com','Quan 7, TP.HCM',         NULL, '0118888888'),
('CONG_TY','Cong ty Mua Xe X',  '0900000103','x@corp.com',  'Hai Ba Trung, Ha Noi',  NULL, '0101234567');
GO

/* XE */
INSERT INTO dbo.xe(
    chi_nhanh_id, so_khung, bien_so, hang_xe, dong_xe, nam_sx, mau_sac,
    so_km_hien_tai, gia_thue_ngay, gia_ban_niem_yet, trang_thai, ghi_chu
)
VALUES
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN Ha Noi'),
 'VIN-HN-001','30A-10001','Toyota','Vios',2020,'Trang',35000,800000,420000000,'SAN_SANG','Sedan pho thong'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN Ha Noi'),
 'VIN-HN-002','30A-10002','Hyundai','Accent',2021,'Do',22000,900000,450000000,'SAN_SANG','Xe cho thue tot'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN Ha Noi'),
 'VIN-HN-003','30C-10003','Ford','Ranger',2019,'Xam',78000,1300000,520000000,'SAN_SANG','Ban tai'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN Ha Noi'),
 'VIN-HN-004','29A-40001','VinFast','VF e34',2022,'Xanh',18000,1500000,590000000,'SAN_SANG','Xe dien'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN Ha Noi'),
 'VIN-HN-005','30G-30001','Honda','City',2020,'Trang',34000,850000,430000000,'SAN_SANG','Sedan tiet kiem'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN Ha Noi'),
 'VIN-HN-006','30H-30002','Toyota','Corolla Cross',2022,'Den',15000,1400000,720000000,'SAN_SANG','Crossover'),

((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN HCM'),
 'VIN-HCM-001','51B-20001','Kia','Seltos',2022,'Den',12000,1100000,620000000,'SAN_SANG','SUV do thi'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN HCM'),
 'VIN-HCM-002','51B-20002','Mazda','Mazda 3',2021,'Trang',26000,1000000,540000000,'SAN_SANG','Sedan'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN HCM'),
 'VIN-HCM-003','51D-20003','Mitsubishi','Xpander',2020,'Bac',41000,950000,480000000,'SAN_SANG','MPV gia dinh'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN HCM'),
 'VIN-HCM-004','50H-50001','Mercedes','C200',2018,'Den',65000,2500000,980000000,'SAN_SANG','Xe cao cap'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN HCM'),
 'VIN-HCM-005','51C-30003','Isuzu','D-Max',2018,'Trang',92000,1200000,510000000,'SAN_SANG','Ban tai'),
((SELECT chi_nhanh_id FROM dbo.chi_nhanh WHERE ten_chi_nhanh='CN HCM'),
 'VIN-HCM-006','51F-60001','Toyota','Innova',2019,'Bac',66000,900000,460000000,'SAN_SANG','MPV dich vu');
GO

/* GIAO_DICH */
INSERT INTO dbo.giao_dich(loai_gd, trang_thai, khach_hang_id, xe_id, gia_giao_dich, ngay_tao) VALUES
('MUA','DA_DONG',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE mst='0109999999'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-001'),
 360000000,'2025-12-20'),
('MUA','DA_DONG',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE mst='0118888888'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-001'),
 540000000,'2025-12-22'),
('MUA','DA_DONG',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE mst='0109999999'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-006'),
 640000000,'2025-12-25');
GO

INSERT INTO dbo.giao_dich(
    loai_gd, trang_thai, khach_hang_id, xe_id, ngay_tao,
    ngay_bat_dau, ngay_ket_thuc_du_kien, ngay_ket_thuc_thuc_te,
    don_gia_ngay, tien_coc, km_giao, km_tra, phat_tre, phat_hu_hong
)
VALUES
('THUE','DA_DONG',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE cccd='012345678902'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-001'),
 '2026-01-02','2026-01-02','2026-01-04','2026-01-04',
 800000,2000000,35000,35620,0,0),
('THUE','DA_DONG',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE cccd='012345678906'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-005'),
 '2026-01-10','2026-01-10','2026-01-12','2026-01-13',
 850000,1500000,34000,34910,300000,0),
('THUE','DA_DONG',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE cccd='012345678905'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-003'),
 '2026-01-08','2026-01-08','2026-01-09','2026-01-09',
 1300000,3000000,78000,78510,0,200000);
GO

INSERT INTO dbo.giao_dich(
    loai_gd, trang_thai, khach_hang_id, xe_id, ngay_tao,
    ngay_bat_dau, ngay_ket_thuc_du_kien, don_gia_ngay, tien_coc, km_giao
)
VALUES
('THUE','DANG_MO',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE cccd='012345678903'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-002'),
 '2026-01-18','2026-01-18','2026-01-21',900000,2000000,22000),
('THUE','DANG_MO',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE cccd='012345678904'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-003'),
 '2026-01-19','2026-01-19','2026-01-20',950000,1500000,41000),
('THUE','DANG_MO',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE cccd='012345678910'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-006'),
 '2026-01-25','2026-01-25','2026-01-27',900000,1500000,66000);
GO

INSERT INTO dbo.giao_dich(loai_gd, trang_thai, khach_hang_id, xe_id, gia_giao_dich, ngay_tao) VALUES
('BAN','DA_DONG',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE cccd='012345678908'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-004'),
 940000000,'2026-01-15'),
('BAN','DA_DONG',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE mst='0101234567'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-002'),
 520000000,'2026-01-18'),
('BAN','DANG_MO',
 (SELECT khach_hang_id FROM dbo.khach_hang WHERE cccd='012345678909'),
 (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-005'),
 480000000,'2026-01-22');
GO

/* THANH_TOAN */
INSERT INTO dbo.thanh_toan(giao_dich_id, ngay_tt, so_tien, phuong_thuc, ghi_chu) VALUES
(
    (SELECT TOP 1 giao_dich_id
     FROM dbo.giao_dich
     WHERE loai_gd='THUE'
       AND xe_id = (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-002')
       AND ngay_bat_dau='2026-01-18'),
    '2026-01-18 09:15:00',
    2000000,'CHUYEN_KHOAN','Coc thue xe VIN-HN-002'
),
(
    (SELECT TOP 1 giao_dich_id
     FROM dbo.giao_dich
     WHERE loai_gd='THUE'
       AND xe_id = (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-003')
       AND ngay_bat_dau='2026-01-19'),
    '2026-01-19 08:30:00',
    1500000,'TIEN_MAT','Coc thue xe VIN-HCM-003'
),
(
    (SELECT TOP 1 giao_dich_id
     FROM dbo.giao_dich
     WHERE loai_gd='THUE'
       AND xe_id = (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-006')
       AND ngay_bat_dau='2026-01-25'),
    '2026-01-25 10:00:00',
    1500000,'CHUYEN_KHOAN','Coc thue xe VIN-HCM-006'
),
(
    (SELECT TOP 1 giao_dich_id
     FROM dbo.giao_dich
     WHERE loai_gd='BAN'
       AND xe_id = (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-004')
       AND trang_thai='DA_DONG'),
    '2026-01-15 14:20:00',
    940000000,'CHUYEN_KHOAN','Thanh toan mua xe VIN-HCM-004'
),
(
    (SELECT TOP 1 giao_dich_id
     FROM dbo.giao_dich
     WHERE loai_gd='BAN'
       AND xe_id = (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-002')
       AND trang_thai='DA_DONG'),
    '2026-01-18 16:10:00',
    520000000,'CHUYEN_KHOAN','Thanh toan mua xe VIN-HCM-002'
);
GO

/* BAO_DUONG */
INSERT INTO dbo.bao_duong(xe_id, ngay_bd, loai_bd, so_km, chi_phi, ghi_chu) VALUES
(
    (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-001'),
    '2026-01-06', 'Thay dau + loc dau', 35620,  950000, 'Bao duong sau dot thue dau thang'
),
(
    (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-003'),
    '2026-01-12', 'Kiem tra phanh',     78510,  600000, 'Xu ly sau khi khach tra xe'
),
(
    (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-001'),
    '2026-01-09', 'Ve sinh noi that',   12000,  300000, 'Don dep truoc khi dua vao khai thac'
),
(
    (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-006'),
    '2026-01-14', 'Bao duong 15k',      15000, 1200000, 'Bao duong dinh ky'
),
(
    (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HCM-006'),
    '2026-01-16', 'Thay lop',           66000, 2800000, 'Thay 2 lop sau'
),
(
    (SELECT xe_id FROM dbo.xe WHERE so_khung='VIN-HN-004'),
    '2026-01-17', 'Kiem tra pin',       18000,  200000, 'Kiem tra he thong xe dien'
);
GO