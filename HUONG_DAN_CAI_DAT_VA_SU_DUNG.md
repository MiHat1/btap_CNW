# Hướng Dẫn Cài Đặt & Sử Dụng — EnglishHub (`btap_CNW`)

**EnglishHub** là nền tảng học **Tiếng Anh theo lộ trình chuẩn CEFR (A1 → C1)** xây dựng theo kiến trúc **MVC Servlet / JSP / JSTL** phân tầng rõ ràng (`config`, `controller`, `model.bean`, `model.bo`, `model.dao`, `model.util`, `WEB-INF/view`), tương thích hoàn toàn **Apache Tomcat 8.5** và **MySQL 8.0**.

---

## 1. Cấu Trúc Thư Mục Chuẩn MVC (`btap_CNW`)

```text
btap_CNW/
├── database/
│   └── init.sql                         # Schema CSDL english_hub + 10 bài A1-C1, 60 từ, 20 ngữ pháp, 40 quiz
├── src/main/
│   ├── java/
│   │   ├── config/                      # Cấu hình kết nối DB, Startup Listener & Security Filters
│   │   │   ├── DBConnectionPool.java    # HikariCP Connection Pool (mặc định DB: english_hub)
│   │   │   ├── AppStartupListener.java  # Khởi tạo Pool, tạo tài khoản + tiến độ demo, dọn dẹp khi tắt
│   │   │   ├── AuthFilter.java          # Phân quyền RBAC (/dashboard, /admin, /progress, /profile)
│   │   │   ├── CsrfFilter.java          # Bảo vệ CSRF cho mọi request POST
│   │   │   └── SecurityHeadersFilter.java # Ép UTF-8 & HTTP Security Headers (CSP, X-Frame-Options...)
│   │   ├── controller/                  # Tầng Controller (12 Servlets — chỉ gọi model.bo)
│   │   │   ├── HomeServlet.java         # Trang chủ (/, /home)
│   │   │   ├── AuthServlet.java         # Đăng nhập (/login), Đăng ký (/register), Đăng xuất (/logout)
│   │   │   ├── LessonServlet.java       # Danh sách bài học + tìm kiếm (/lessons) & chi tiết (/lesson)
│   │   │   ├── DictionaryServlet.java   # Tra cứu từ điển toàn hệ thống (/dictionary)
│   │   │   ├── FlashcardServlet.java    # Ôn tập Flashcard 3D (/flashcards)
│   │   │   ├── ListeningServlet.java    # Luyện Nghe – Chép chính tả (/listening)
│   │   │   ├── QuizServlet.java         # Kiểm tra trắc nghiệm & chấm điểm (/quiz)
│   │   │   ├── ProgressServlet.java     # Đánh dấu từ đã thuộc & cộng XP (/progress)
│   │   │   ├── DashboardServlet.java    # Theo dõi tiến độ cá nhân (/dashboard)
│   │   │   ├── ProfileServlet.java      # Hồ sơ cá nhân & Đổi mật khẩu (/profile)
│   │   │   ├── AdminServlet.java        # Quản trị CRUD 4 tab (/admin)
│   │   │   └── HealthCheckServlet.java  # Kiểm tra trạng thái kết nối DB (/health)
│   │   └── model/
│   │       ├── bean/                    # JavaBeans: User, Lesson, Vocabulary, Grammar, QuizQuestion, QuizAttempt
│   │       ├── bo/                      # Business Object: AuthBO, LessonBO, QuizBO, ProgressBO
│   │       ├── dao/                     # Data Access Object: UserDAO, LessonDAO, VocabularyDAO, GrammarDAO, QuizDAO, ProgressDAO
│   │       └── util/                    # Tiện ích bảo mật: PasswordUtil (BCrypt), CsrfUtil
│   └── webapp/
│       ├── assets/
│       │   ├── css/style.css            # Design System (Light/Dark Mode, Responsive Mobile Drawer, Tabs, Toast)
│       │   └── js/app.js                # Theme toggle, Speech US/UK + tốc độ, Flashcard 3D, Listening, Quiz Timer
│       └── WEB-INF/
│           ├── lib/                     # Thư viện .jar (MySQL Connector/J, HikariCP, JSTL 1.2, BCrypt, SLF4J)
│           ├── view/                    # Tầng View (15 file JSP: fragments, học tập, từ điển, luyện nghe, hồ sơ, admin)
│           └── web.xml                  # Cấu hình Servlet 3.1, Session Cookie & Error Pages
└── HUONG_DAN_CAI_DAT_VA_SU_DUNG.md
```

---

## 2. Cơ Sở Dữ Liệu Demo (`english_hub`)

File `database/init.sql` đã được nạp sẵn vào MySQL local với database **`english_hub`** (đặt tên theo chuẩn SQL không dùng dấu gạch ngang), gồm:

| Bảng dữ liệu | Số lượng mẫu | Mô tả |
| :--- | :---: | :--- |
| `lessons` | **10 bài** | Phủ đủ 5 cấp độ **CEFR A1, A2, B1, B2, C1** (2 bài/cấp độ) |
| `vocabularies` | **60 từ** | Đầy đủ phiên âm **IPA**, trọng âm, từ loại, nghĩa Việt, câu ví dụ & bản dịch |
| `grammars` | **20 cấu trúc** | 2 chủ điểm ngữ pháp trọng tâm/bài kèm giải thích chi tiết |
| `quiz_questions` | **40 câu** | 4 câu trắc nghiệm/bài có đáp án đúng và giải thích |
| `users` + tiến độ | Tự động tạo | Khi Tomcat chạy, tự tạo 2 tài khoản mẫu + tiến độ học & 4 lượt Quiz mẫu |

---

## 3. Hướng Dẫn Chạy Trên Local (Eclipse + Tomcat 8.5)

1. **Cơ sở dữ liệu MySQL:**
   - Database **`english_hub`** đã được tạo và nạp sẵn dữ liệu từ `database/init.sql`.
   - Cấu hình kết nối nằm tại `src/main/java/config/DBConnectionPool.java` (mặc định `localhost:3306`, database `english_hub`, user `root`).
2. **Trong Eclipse IDE:**
   - Chuột phải vào project **`btap_CNW`** → chọn **Refresh (`F5`)**.
   - Chọn menu **Project → Clean...** → chọn **`btap_CNW`** → nhấn **Clean**.
   - Trong tab **Servers** → chuột phải vào **Tomcat v8.5 Server at localhost** → chọn **Add and Remove...** → đảm bảo chỉ giữ **`btap_CNW`** (gỡ `final-exam2` nếu còn gắn).
   - Chuột phải vào **Tomcat v8.5 Server at localhost** → chọn **Restart** (hoặc **Start**).
3. **Truy cập ứng dụng:**
   - **Trang chủ:** `http://localhost:8080/btap_CNW/`
   - **Health Check:** `http://localhost:8080/btap_CNW/health`

---

## 4. Hướng Dẫn Sử Dụng Các Chức Năng

### Tài khoản demo (Mật khẩu chung: `Admin@123`)

| Vai trò | Email đăng nhập | Mật khẩu | Ghi chú |
| :--- | :--- | :--- | :--- |
| **Quản trị viên (ADMIN)** | `admin@englishhub.vn` | `Admin@123` | Toàn quyền truy cập `/admin` (CRUD 4 tab) |
| **Học viên Tiếng Anh** | `hocvien@englishhub.vn` | `Admin@123` | Đã có sẵn 11 từ đã thuộc & 4 lượt Quiz trên Dashboard |

### Danh sách chức năng chính
1. **Lộ trình Bài học CEFR (`/lessons`, `/lesson?id=...`):**
   - Tìm kiếm bài học theo từ khóa, lọc theo **A1–C1**, xem thanh tiến độ hoàn thành từng bài.
   - Chuyển đổi giọng phát âm **US / UK** và tốc độ đọc **0.8x / 1.0x**.
   - Đánh dấu từ vựng **Đã thuộc (+10 XP)**.
2. **Tra cứu Từ điển (`/dictionary`):**
   - Tìm nhanh từ tiếng Anh, nghĩa tiếng Việt hoặc ví dụ; lọc theo cấp độ CEFR và từ loại (`Noun`, `Verb`, `Adjective`, `Adverb`, `Preposition`).
3. **Flashcard 3D (`/flashcards`):**
   - Chuyển bài học trực tiếp ngay trên trang, thanh tiến độ thẻ, nút **Trộn thẻ (Shuffle)**, phím tắt `Space` (lật), `←`/`→` (chuyển), `S` (phát âm).
4. **Luyện Nghe – Chép Chính Tả (`/listening`):**
   - Chọn chế độ **Nghe Từ vựng** hoặc **Nghe Câu ví dụ**, nghe tốc độ thường hoặc chậm (`0.7x`), xem gợi ý chữ cái đầu, chấm điểm tự động và lưu **+15 XP/câu đúng**.
5. **Quiz Trắc nghiệm (`/quiz`):**
   - Bộ đếm số câu đã chọn, đồng hồ bấm giờ trực tiếp, highlight đáp án đang chọn, chấm điểm tức thì kèm giải thích chi tiết (**+20 XP/câu đúng**).
6. **Dashboard & Hồ sơ cá nhân (`/dashboard`, `/profile`):**
   - Theo dõi XP, tỷ lệ thuộc từ toàn khóa và từng bài học, lịch sử làm Quiz.
   - Chỉnh sửa họ tên, mục tiêu CEFR và đổi mật khẩu (xác thực BCrypt).
7. **Quản trị Hệ thống CRUD (`/admin`):**
   - Thống kê nhanh hệ thống (Users, Lessons, Vocabs, Grammars, Quizzes, Attempts, HikariCP Pool).
   - 4 Tab quản trị: **Bài học** (Thêm/Sửa/Xóa), **Từ vựng** (Thêm/Sửa/Xóa), **Ngữ pháp** (Thêm/Xóa), **Câu hỏi Quiz** (Thêm/Xóa).
8. **Giao diện Sáng / Tối & Responsive Mobile:**
   - Nút **☾ / ☀** trên thanh điều hướng để chuyển Dark Mode / Light Mode (tự lưu trên trình duyệt).
   - Menu Hamburger tự động hiển thị trên màn hình nhỏ / điện thoại.
