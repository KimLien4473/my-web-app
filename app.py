from flask import Flask, render_template, request, redirect, url_for, session, flash
import mysql.connector
import datetime

app = Flask(__name__)
app.secret_key = 'mat_khau_bi_mat_cua_flask'

def get_db_connection():
    return mysql.connector.connect(
        host='localhost',
        user='root',
        password='123456',  # <--- THAY BẰNG MẬT KHẨU MYSQL CỦA BẠN
        database='QuanLyThuVien'
    )

@app.route('/')
def home():
    if 'role' in session:
        if session['role'] == 'admin':
            return redirect(url_for('admin_dashboard'))
        else:
            return redirect(url_for('user_dashboard'))
    return redirect(url_for('login'))

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']

        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("SELECT * FROM NHANVIEN WHERE Username=%s AND Password=%s", (username, password))
        admin = cursor.fetchone()

        if admin:
            session['username'] = admin['Username']
            session['role'] = 'admin'
            session['user_id'] = admin['MaStaff']
            cursor.close()
            conn.close()
            return redirect(url_for('admin_dashboard'))

        cursor.execute("SELECT * FROM NGUOIDUNG WHERE Username=%s AND Password=%s", (username, password))
        user = cursor.fetchone()

        cursor.close()
        conn.close()

        if user:
            session['username'] = user['Username']
            session['role'] = 'user'
            session['user_id'] = user['MaUser']
            return redirect(url_for('user_dashboard'))
        else:
            flash('Sai tên đăng nhập hoặc mật khẩu!', 'danger')
            return redirect(url_for('login'))

    return render_template('login.html')

@app.route('/logout')
def logout():
    session.clear()
    return redirect(url_for('login'))

@app.route('/user_dashboard')
def user_dashboard():
    if 'role' not in session or session['role'] != 'user':
        return redirect(url_for('login'))

    ma_user = session['user_id']
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    
    # 1. Lấy danh sách Sách trong kho
    query_kho = """
        SELECT s.MaSach, s.TenSach, s.NamXuatBan, s.SoLuong, tl.TenTheLoai,
               GROUP_CONCAT(tg.TenTacGia SEPARATOR ', ') as TacGia
        FROM SACH s
        LEFT JOIN THELOAI tl ON s.MaTheLoai = tl.MaTheLoai
        LEFT JOIN SACH_TACGIA st ON s.MaSach = st.MaSach
        LEFT JOIN TACGIA tg ON st.MaTacGia = tg.MaTacGia
        GROUP BY s.MaSach
    """
    cursor.execute(query_kho)
    sach_list = cursor.fetchall()

    # 2. Lấy danh sách Sách mà User này đang mượn
    query_dang_muon = """
        SELECT s.TenSach, bs.MaBanSao, m.NgayMuon, m.NgayTraDuKien 
        FROM MUON m 
        JOIN CHITIETMUON ctm ON m.MaMuon = ctm.MaMuon 
        JOIN BANSAOSACH bs ON ctm.MaBanSao = bs.MaBanSao 
        JOIN SACH s ON bs.MaSach = s.MaSach 
        WHERE m.MaUser = %s AND bs.TrangThai = 'Đang mượn'
        ORDER BY m.NgayMuon DESC
    """
    cursor.execute(query_dang_muon, (ma_user,))
    sach_dang_muon = cursor.fetchall()
    
    cursor.close()
    conn.close()

    return render_template('user_dashboard.html', sach_list=sach_list, sach_dang_muon=sach_dang_muon)

@app.route('/yeu_cau_muon', methods=['POST'])
def yeu_cau_muon():
    if 'user_id' not in session or session.get('role') != 'user':
        return redirect(url_for('login'))

    ma_user = session['user_id']
    ma_sach = request.form.get('ma_sach')

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    try:
        cursor.execute("SELECT MaBanSao FROM BANSAOSACH WHERE MaSach = %s AND TrangThai = 'Sẵn sàng' LIMIT 1", (ma_sach,))
        ban_sao = cursor.fetchone()

        if ban_sao:
            ma_ban_sao = ban_sao['MaBanSao']
            cursor.execute("INSERT INTO YEUCAU_MUON (MaUser, MaBanSao, TrangThai) VALUES (%s, %s, 'Chờ duyệt')", (ma_user, ma_ban_sao))
            cursor.execute("UPDATE BANSAOSACH SET TrangThai = 'Đang chờ duyệt' WHERE MaBanSao = %s", (ma_ban_sao,))
            conn.commit()
            flash('Gửi yêu cầu mượn sách thành công! Vui lòng chờ Admin duyệt.', 'success')
        else:
            flash('Rất tiếc, cuốn sách này hiện đã hết bản sao sẵn sàng.', 'warning')
    except Exception as e:
        conn.rollback()
        flash(f'Đã xảy ra lỗi: {str(e)}', 'danger')
    finally:
        cursor.close()
        conn.close()

    return redirect(url_for('user_dashboard'))

@app.route('/admin_dashboard')
def admin_dashboard():
    if 'role' not in session or session['role'] != 'admin':
        return redirect(url_for('login'))
        
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    # 1. Lấy danh sách yêu cầu chờ duyệt
    query_yc = """
        SELECT yc.MaYeuCau, nd.Ten AS TenNguoiDung, s.TenSach, bs.MaBanSao, yc.NgayYeuCau, yc.TrangThai
        FROM YEUCAU_MUON yc
        JOIN NGUOIDUNG nd ON yc.MaUser = nd.MaUser
        JOIN BANSAOSACH bs ON yc.MaBanSao = bs.MaBanSao
        JOIN SACH s ON bs.MaSach = s.MaSach
        WHERE yc.TrangThai = 'Chờ duyệt'
        ORDER BY yc.NgayYeuCau ASC
    """
    cursor.execute(query_yc)
    yeu_cau_list = cursor.fetchall()

    # 2. Lấy danh sách sách ĐANG ĐƯỢC MƯỢN
    query_dang_muon = """
        SELECT nd.Ten AS TenNguoiDung, s.TenSach, bs.MaBanSao, m.MaMuon, m.NgayMuon, m.NgayTraDuKien
        FROM MUON m
        JOIN CHITIETMUON ctm ON m.MaMuon = ctm.MaMuon
        JOIN BANSAOSACH bs ON ctm.MaBanSao = bs.MaBanSao
        JOIN SACH s ON bs.MaSach = s.MaSach
        JOIN NGUOIDUNG nd ON m.MaUser = nd.MaUser
        WHERE bs.TrangThai = 'Đang mượn'
        ORDER BY m.NgayTraDuKien ASC
    """
    cursor.execute(query_dang_muon)
    sach_dang_muon_admin = cursor.fetchall()

    cursor.close()
    conn.close()

    return render_template('admin_dashboard.html', yeu_cau_list=yeu_cau_list, sach_dang_muon_admin=sach_dang_muon_admin)

@app.route('/xu_ly_yeu_cau/<int:ma_yeu_cau>/<action>', methods=['POST'])
def xu_ly_yeu_cau(ma_yeu_cau, action):
    if 'role' not in session or session['role'] != 'admin':
        return redirect(url_for('login'))

    ma_staff = session['user_id']
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    try:
        cursor.execute("SELECT * FROM YEUCAU_MUON WHERE MaYeuCau = %s", (ma_yeu_cau,))
        yeu_cau = cursor.fetchone()

        if not yeu_cau or yeu_cau['TrangThai'] != 'Chờ duyệt':
            flash('Yêu cầu không hợp lệ hoặc đã được xử lý!', 'danger')
            return redirect(url_for('admin_dashboard'))

        ma_ban_sao = yeu_cau['MaBanSao']
        ma_user = yeu_cau['MaUser']

        if action == 'duyet':
            cursor.execute("UPDATE YEUCAU_MUON SET TrangThai = 'Đã duyệt' WHERE MaYeuCau = %s", (ma_yeu_cau,))
            ma_muon = f"M_YC{ma_yeu_cau}" 
            ngay_muon = datetime.date.today()
            ngay_tra_du_kien = ngay_muon + datetime.timedelta(days=7)
            cursor.execute("INSERT INTO MUON (MaMuon, MaUser, MaStaff, NgayMuon, NgayTraDuKien) VALUES (%s, %s, %s, %s, %s)", 
                           (ma_muon, ma_user, ma_staff, ngay_muon, ngay_tra_du_kien))
            cursor.execute("INSERT INTO CHITIETMUON (MaMuon, MaBanSao) VALUES (%s, %s)", (ma_muon, ma_ban_sao))
            cursor.execute("UPDATE BANSAOSACH SET TrangThai = 'Đang mượn' WHERE MaBanSao = %s", (ma_ban_sao,))
            flash(f'Đã duyệt thành công yêu cầu #{ma_yeu_cau}.', 'success')

        elif action == 'tuchoi':
            cursor.execute("UPDATE YEUCAU_MUON SET TrangThai = 'Từ chối' WHERE MaYeuCau = %s", (ma_yeu_cau,))
            cursor.execute("UPDATE BANSAOSACH SET TrangThai = 'Sẵn sàng' WHERE MaBanSao = %s", (ma_ban_sao,))
            flash(f'Đã từ chối yêu cầu #{ma_yeu_cau}.', 'warning')

        conn.commit()
    except Exception as e:
        conn.rollback()
        flash(f'Lỗi hệ thống: {str(e)}', 'danger')
    finally:
        cursor.close()
        conn.close()

    return redirect(url_for('admin_dashboard'))

# TÍNH NĂNG MỚI: Xử lý trả sách
@app.route('/tra_sach/<ma_ban_sao>', methods=['POST'])
def tra_sach(ma_ban_sao):
    if 'role' not in session or session['role'] != 'admin':
        return redirect(url_for('login'))

    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        # Cập nhật trạng thái bản sao sách về lại "Sẵn sàng"
        cursor.execute("UPDATE BANSAOSACH SET TrangThai = 'Sẵn sàng' WHERE MaBanSao = %s", (ma_ban_sao,))
        conn.commit()
        flash(f'Đã nhận trả bản sao sách {ma_ban_sao} thành công!', 'success')
    except Exception as e:
        conn.rollback()
        flash(f'Lỗi khi trả sách: {str(e)}', 'danger')
    finally:
        cursor.close()
        conn.close()

    return redirect(url_for('admin_dashboard'))

if __name__ == '__main__':
    app.run(debug=True)