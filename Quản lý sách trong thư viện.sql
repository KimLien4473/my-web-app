-- DROP DATABASE QuanLyThuVien;
-- Khởi tạo Database
CREATE DATABASE IF NOT EXISTS QuanLyThuVien
CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE QuanLyThuVien;

-- 1. Bảng Thể loại
CREATE TABLE THELOAI (
    MaTheLoai VARCHAR(20) PRIMARY KEY,
    TenTheLoai VARCHAR(100) NOT NULL
);

-- 2. Bảng Tác giả
CREATE TABLE TACGIA (
    MaTacGia VARCHAR(20) PRIMARY KEY,
    TenTacGia VARCHAR(100) NOT NULL
);

-- 3. Bảng Sách
CREATE TABLE SACH (
    MaSach VARCHAR(20) PRIMARY KEY,
    TenSach VARCHAR(255) NOT NULL,
    NamXuatBan INT,
    SoLuong INT DEFAULT 0, 
    MaTheLoai VARCHAR(20),
    CONSTRAINT FK_Sach_TheLoai FOREIGN KEY (MaTheLoai) REFERENCES THELOAI(MaTheLoai) 
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- 4. Bảng Sách_Tác giả 
CREATE TABLE SACH_TACGIA (
    MaSach VARCHAR(20),
    MaTacGia VARCHAR(20),
    PRIMARY KEY (MaSach, MaTacGia),
    CONSTRAINT FK_SachTacGia_Sach FOREIGN KEY (MaSach) REFERENCES SACH(MaSach) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_SachTacGia_TacGia FOREIGN KEY (MaTacGia) REFERENCES TACGIA(MaTacGia) 
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 5. Bảng Vị trí sách
CREATE TABLE VITRISACH (
    MaViTri VARCHAR(20) PRIMARY KEY,
    Tang VARCHAR(50),
    Ke VARCHAR(50),
    Ngan VARCHAR(50)
);

-- 6. Bảng Bản sao sách
CREATE TABLE BANSAOSACH (
    MaBanSao VARCHAR(20) PRIMARY KEY,
    MaSach VARCHAR(20) NOT NULL,
    MaViTri VARCHAR(20),
    TrangThai VARCHAR(50) DEFAULT 'Sẵn sàng', 
    CONSTRAINT FK_BanSao_Sach FOREIGN KEY (MaSach) REFERENCES SACH(MaSach) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_BanSao_ViTri FOREIGN KEY (MaViTri) REFERENCES VITRISACH(MaViTri) 
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- 7. Bảng Người dùng
CREATE TABLE NGUOIDUNG (
    MaUser VARCHAR(20) PRIMARY KEY,
    Ten VARCHAR(100) NOT NULL,
    Email VARCHAR(100),
    SDT VARCHAR(20),
    Username VARCHAR(50) UNIQUE,
    Password VARCHAR(255)
);

-- 8. Bảng Nhân viên
CREATE TABLE NHANVIEN (
    MaStaff VARCHAR(20) PRIMARY KEY,
    Ten VARCHAR(100) NOT NULL,
    SDT VARCHAR(20),
    Username VARCHAR(50) UNIQUE,
    Password VARCHAR(255)
);

-- 9. Bảng Mượn 
CREATE TABLE MUON (
    MaMuon VARCHAR(20) PRIMARY KEY,
    MaUser VARCHAR(20) NOT NULL,
    MaStaff VARCHAR(20) NOT NULL,
    NgayMuon DATE NOT NULL,
    NgayTraDuKien DATE NOT NULL,
    CONSTRAINT FK_Muon_User FOREIGN KEY (MaUser) REFERENCES NGUOIDUNG(MaUser) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_Muon_Staff FOREIGN KEY (MaStaff) REFERENCES NHANVIEN(MaStaff) 
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 10. Bảng Chi tiết mượn
CREATE TABLE CHITIETMUON (
    MaMuon VARCHAR(20),
    MaBanSao VARCHAR(20),
    TinhTrangKhiTra VARCHAR(255),
    NgayTraThucTe DATE,
    PRIMARY KEY (MaMuon, MaBanSao),
    CONSTRAINT FK_CTMuon_Muon FOREIGN KEY (MaMuon) REFERENCES MUON(MaMuon) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_CTMuon_BanSao FOREIGN KEY (MaBanSao) REFERENCES BANSAOSACH(MaBanSao) 
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 11. Bảng Tiền phạt
CREATE TABLE TIENPHAT (
    MaPhat VARCHAR(20) PRIMARY KEY,
    MaMuon VARCHAR(20) NOT NULL,
    SoTien DECIMAL(10, 2) NOT NULL,
    LyDo VARCHAR(255),
    CONSTRAINT FK_Phat_Muon FOREIGN KEY (MaMuon) REFERENCES MUON(MaMuon) 
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- Bảng Yêu cầu mượn (để User yêu cầu, Admin duyệt)
CREATE TABLE YEUCAU_MUON (
    MaYeuCau INT AUTO_INCREMENT PRIMARY KEY,
    MaUser VARCHAR(20),
    MaBanSao VARCHAR(20),
    NgayYeuCau DATETIME DEFAULT CURRENT_TIMESTAMP,
    TrangThai VARCHAR(50) DEFAULT 'Chờ duyệt',
    FOREIGN KEY (MaUser) REFERENCES NGUOIDUNG(MaUser),
    FOREIGN KEY (MaBanSao) REFERENCES BANSAOSACH(MaBanSao)
);


USE QuanLyThuVien;

INSERT INTO THELOAI (MaTheLoai, TenTheLoai) VALUES
('TL_IT', 'Khoa học Máy tính & Lập trình'),
('TL_KT', 'Kinh tế & Quản trị'),
('TL_CT', 'Triết học & Chính trị'),
('TL_NN', 'Ngoại ngữ');

INSERT INTO TACGIA (MaTacGia, TenTacGia) VALUES
('TG01', 'Guido van Rossum'),
('TG02', 'N. Gregory Mankiw'),
('TG03', 'Hội đồng Trung ương'),
('TG04', 'Gene Kim'),
('TG05', 'ETS'),
('TG06', 'Ramez Elmasri');

INSERT INTO SACH (MaSach, TenSach, NamXuatBan, SoLuong, MaTheLoai) VALUES
('S_PY', 'Lập trình Python từ cơ bản đến nâng cao', 2023, 3, 'TL_IT'),
('S_DB', 'Hệ cơ sở dữ liệu (Database Systems)', 2021, 2, 'TL_IT'),
('S_DO', 'Cẩm nang DevOps thực chiến', 2024, 2, 'TL_IT'),
('S_VM', 'Nguyên lý Kinh tế Vĩ mô', 2022, 2, 'TL_KT'),
('S_HCM', 'Giáo trình Tư tưởng Hồ Chí Minh', 2020, 2, 'TL_CT'),
('S_TOEIC', 'ETS TOEIC 2024 Test Thực chiến', 2024, 3, 'TL_NN');

INSERT INTO SACH_TACGIA (MaSach, MaTacGia) VALUES
('S_PY', 'TG01'),
('S_DB', 'TG06'),
('S_DO', 'TG04'),
('S_VM', 'TG02'),
('S_HCM', 'TG03'),
('S_TOEIC', 'TG05');

INSERT INTO VITRISACH (MaViTri, Tang, Ke, Ngan) VALUES
('VT_IT1', 'Tầng 1', 'Kệ A', 'Ngăn 1'),
('VT_IT2', 'Tầng 1', 'Kệ A', 'Ngăn 2'),
('VT_KT', 'Tầng 1', 'Kệ B', 'Ngăn 1'),
('VT_CT', 'Tầng 2', 'Kệ C', 'Ngăn 1'),
('VT_NN', 'Tầng 2', 'Kệ D', 'Ngăn 3');

INSERT INTO BANSAOSACH (MaBanSao, MaSach, MaViTri, TrangThai) VALUES
('BS_PY_01', 'S_PY', 'VT_IT1', 'Sẵn sàng'),
('BS_PY_02', 'S_PY', 'VT_IT1', 'Đang mượn'),
('BS_PY_03', 'S_PY', 'VT_IT1', 'Bị hỏng'),

-- 2 cuốn Database 
('BS_DB_01', 'S_DB', 'VT_IT2', 'Sẵn sàng'),
('BS_DB_02', 'S_DB', 'VT_IT2', 'Sẵn sàng'),

-- 2 cuốn DevOps 
('BS_DO_01', 'S_DO', 'VT_IT1', 'Sẵn sàng'),
('BS_DO_02', 'S_DO', 'VT_IT1', 'Đang mượn'),

-- 2 cuốn Vĩ mô 
('BS_VM_01', 'S_VM', 'VT_KT', 'Sẵn sàng'),
('BS_VM_02', 'S_VM', 'VT_KT', 'Sẵn sàng'),

-- 2 cuốn Tư tưởng HCM
('BS_HCM_01', 'S_HCM', 'VT_CT', 'Sẵn sàng'),
('BS_HCM_02', 'S_HCM', 'VT_CT', 'Sẵn sàng'),

-- 3 cuốn TOEIC
('BS_TOEIC_01', 'S_TOEIC', 'VT_NN', 'Sẵn sàng'),
('BS_TOEIC_02', 'S_TOEIC', 'VT_NN', 'Sẵn sàng'),
('BS_TOEIC_03', 'S_TOEIC', 'VT_NN', 'Mất');

INSERT INTO NGUOIDUNG (MaUser, Ten, Email, SDT, Username, Password) VALUES
('US_01', 'Trọng Nghĩa', 'nghia.student@email.com', '0901234567', 'user1', '123'),
('US_02', 'Trần Thị B', 'tranb.eco@email.com', '0912345678', 'user2', '456'),
('US_03', 'Lê Văn C', 'levanc.eng@email.com', '0923456789', 'user3', '789');

INSERT INTO NHANVIEN (MaStaff, Ten, SDT, Username, Password) VALUES
('NV_01', 'Trần Thủ Thư', '0987654321', 'admin1', '123'),
('NV_02', 'Lê Quản Lý', '0976543210', 'admin2', '456');

INSERT INTO MUON (MaMuon, MaUser, MaStaff, NgayMuon, NgayTraDuKien) VALUES
('M_01', 'US_01', 'NV_01', '2026-03-28', '2026-04-04'),
('M_02', 'US_02', 'NV_02', '2026-02-15', '2026-02-22'),
('M_03', 'US_03', 'NV_01', '2026-03-10', '2026-03-17');

INSERT INTO CHITIETMUON (MaMuon, MaBanSao, TinhTrangKhiTra, NgayTraThucTe) VALUES
('M_01', 'BS_PY_02', NULL, NULL),  
('M_01', 'BS_DO_02', NULL, NULL),  
('M_02', 'BS_VM_02', 'Bình thường', '2026-02-25'),
('M_03', 'BS_TOEIC_03', 'Báo mất sách', NULL);

INSERT INTO TIENPHAT (MaPhat, MaMuon, SoTien, LyDo) VALUES
('P_01', 'M_02', 15000.00, 'Trả sách trễ hạn 3 ngày'),
('P_02', 'M_03', 150000.00, 'Làm mất sách TOEIC bản gốc');



USE QuanLyThuVien;

-- View: Hiển thị danh sách sách đang được mượn
CREATE VIEW View_SachDangMuon AS
SELECT 
    nd.Ten AS TenNguoiDung,
    s.TenSach,
    bs.MaBanSao,
    m.NgayMuon,
    m.NgayTraDuKien
FROM MUON m
JOIN CHITIETMUON ct ON m.MaMuon = ct.MaMuon
JOIN BANSAOSACH bs ON ct.MaBanSao = bs.MaBanSao
JOIN SACH s ON bs.MaSach = s.MaSach
JOIN NGUOIDUNG nd ON m.MaUser = nd.MaUser
WHERE ct.NgayTraThucTe IS NULL; -- Lọc ra những cuốn chưa có ngày trả thực tế

SELECT * from View_SachDangMuon;

-- View: Thống kê số lượng sách theo từng thể loại
CREATE VIEW View_ThongKeTheLoai AS
SELECT 
    tl.TenTheLoai,
    COUNT(s.MaSach) AS TongSoDauSach,
    SUM(s.SoLuong) AS TongSoBanSao
FROM THELOAI tl
LEFT JOIN SACH s ON tl.MaTheLoai = s.MaTheLoai
GROUP BY tl.TenTheLoai;
SELECT * from View_ThongKeTheLoai;

DELIMITER //
-- Trigger 1: Giảm số lượng sách khi thêm mới chi tiết mượn
CREATE TRIGGER trg_AfterInsert_MuonSach
AFTER INSERT ON CHITIETMUON
FOR EACH ROW
BEGIN
    UPDATE SACH 
    SET SoLuong = SoLuong - 1
    WHERE MaSach = (SELECT MaSach FROM BANSAOSACH WHERE MaBanSao = NEW.MaBanSao);
END //

-- Trigger 2: Tăng số lượng sách khi cập nhật ngày trả thực tế
DELIMITER //
CREATE TRIGGER trg_AfterUpdate_TraSach
AFTER UPDATE ON CHITIETMUON
FOR EACH ROW
BEGIN
    -- Chỉ tăng số lượng khi NgayTraThucTe được cập nhật từ NULL sang có giá trị
    IF OLD.NgayTraThucTe IS NULL AND NEW.NgayTraThucTe IS NOT NULL THEN
        UPDATE SACH 
        SET SoLuong = SoLuong + 1
        WHERE MaSach = (SELECT MaSach FROM BANSAOSACH WHERE MaBanSao = NEW.MaBanSao);
    END IF;
END //

-- PROCEDURE và TRANSACTION 
DELIMITER //
CREATE PROCEDURE sp_ThucHienMuonSach(
    IN p_MaMuon VARCHAR(20),
    IN p_MaUser VARCHAR(20),
    IN p_MaStaff VARCHAR(20),
    IN p_MaBanSao VARCHAR(20)
)
BEGIN
    DECLARE v_TonKho INT;
    
    -- Bắt đầu giao dịch
    START TRANSACTION;
    
    -- 1. Kiểm tra số lượng sách còn lại 
    SELECT SoLuong INTO v_TonKho 
    FROM SACH s 
    JOIN BANSAOSACH bs ON s.MaSach = bs.MaSach 
    WHERE bs.MaBanSao = p_MaBanSao;
    
    IF v_TonKho <= 0 THEN
        SELECT 'Sách đã hết, không thể mượn!' AS ThongBao;
        ROLLBACK;
    ELSE
        -- 2. Tạo phiếu mượn nếu chưa có 
        INSERT IGNORE INTO MUON (MaMuon, MaUser, MaStaff, NgayMuon, NgayTraDuKien)
        VALUES (p_MaMuon, p_MaUser, p_MaStaff, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 7 DAY));
        
        -- 3. Thêm chi tiết mượn 
        INSERT INTO CHITIETMUON (MaMuon, MaBanSao)
        VALUES (p_MaMuon, p_MaBanSao);
        
        -- 4. Cập nhật trạng thái bản sao
        UPDATE BANSAOSACH SET TrangThai = 'Đang mượn' WHERE MaBanSao = p_MaBanSao;
        
        COMMIT;
        SELECT 'Mượn sách thành công!' AS ThongBao;
    END IF;
END //

-- FUNCTION ( tính tiền phạt )
DELIMITER //
CREATE FUNCTION fn_TinhTienPhat(p_NgayHen DATE, p_NgayTra DATE) 
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_SoNgayTre INT;
    DECLARE v_TienPhat DECIMAL(10,2) DEFAULT 0;
    
    SET v_SoNgayTre = DATEDIFF(p_NgayTra, p_NgayHen);
    
    IF v_SoNgayTre > 0 THEN
        SET v_TienPhat = v_SoNgayTre * 5000;
    END IF;
    
    RETURN v_TienPhat;
END //
DELIMITER ;
SELECT * FROM QUANLYTHUVIEN.NGUOIDUNG;

USE QuanLyThuVien;
SHOW TABLES;