-- ============================================================================
-- EnglishHub - Complete English Learning Platform Database Schema (MySQL 8.0)
-- Full CEFR Roadmap: A1, A2, B1, B2, C1 (10 Lessons, 60 Vocabs, 20 Grammars, 40 Quizzes)
-- Charset: utf8mb4 (Full support for IPA, English, Vietnamese)
-- ============================================================================

SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS english_hub
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE english_hub;
SET NAMES utf8mb4;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('USER', 'ADMIN') NOT NULL DEFAULT 'USER',
    target_level ENUM('A1', 'A2', 'B1', 'B2', 'C1') NOT NULL DEFAULT 'A1',
    xp_points INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_email (email),
    INDEX idx_users_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Lessons Table (English CEFR A1-C1)
CREATE TABLE IF NOT EXISTS lessons (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    level_code ENUM('A1', 'A2', 'B1', 'B2', 'C1') NOT NULL DEFAULT 'A1',
    lesson_number INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    native_title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    estimated_minutes INT NOT NULL DEFAULT 15,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_level_lesson (level_code, lesson_number),
    INDEX idx_lessons_level (level_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Vocabularies Table (term=English word, reading=IPA, phonetic=Stress guide)
CREATE TABLE IF NOT EXISTS vocabularies (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    lesson_id BIGINT NOT NULL,
    term VARCHAR(100) NOT NULL,
    reading VARCHAR(120) NOT NULL,
    phonetic VARCHAR(120) DEFAULT NULL,
    meaning_vi VARCHAR(255) NOT NULL,
    part_of_speech VARCHAR(50) NOT NULL DEFAULT 'Noun',
    example_sentence VARCHAR(255) DEFAULT NULL,
    example_vi VARCHAR(255) DEFAULT NULL,
    CONSTRAINT fk_vocab_lesson FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE,
    INDEX idx_vocab_lesson (lesson_id),
    INDEX idx_vocab_term (term)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Grammars Table
CREATE TABLE IF NOT EXISTS grammars (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    lesson_id BIGINT NOT NULL,
    pattern VARCHAR(150) NOT NULL,
    meaning_vi VARCHAR(255) NOT NULL,
    explanation TEXT NOT NULL,
    example_sentence VARCHAR(255) NOT NULL,
    example_vi VARCHAR(255) NOT NULL,
    CONSTRAINT fk_grammar_lesson FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE,
    INDEX idx_grammar_lesson (lesson_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Quiz Questions Table
CREATE TABLE IF NOT EXISTS quiz_questions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    lesson_id BIGINT NOT NULL,
    question_text VARCHAR(255) NOT NULL,
    option_a VARCHAR(150) NOT NULL,
    option_b VARCHAR(150) NOT NULL,
    option_c VARCHAR(150) NOT NULL,
    option_d VARCHAR(150) NOT NULL,
    correct_option CHAR(1) NOT NULL,
    explanation VARCHAR(255) DEFAULT NULL,
    CONSTRAINT fk_quiz_lesson FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE,
    INDEX idx_quiz_lesson (lesson_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. User Vocabulary Progress Table
CREATE TABLE IF NOT EXISTS user_vocab_progress (
    user_id BIGINT NOT NULL,
    vocab_id BIGINT NOT NULL,
    status ENUM('LEARNING', 'MASTERED') NOT NULL DEFAULT 'LEARNING',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, vocab_id),
    CONSTRAINT fk_uvp_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_uvp_vocab FOREIGN KEY (vocab_id) REFERENCES vocabularies(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Quiz Attempts History Table
CREATE TABLE IF NOT EXISTS quiz_attempts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    lesson_id BIGINT NOT NULL,
    score INT NOT NULL,
    total_questions INT NOT NULL,
    attempted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_qa_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_qa_lesson FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE,
    INDEX idx_qa_user_time (user_id, attempted_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- Seed Data: 10 English Lessons (CEFR A1 -> C1)
-- Demo users (admin@englishhub.vn & hocvien@englishhub.vn / Admin@123) and
-- initial demo progress are seeded automatically by AppStartupListener.
-- ============================================================================

INSERT IGNORE INTO lessons (id, level_code, lesson_number, title, native_title, description, estimated_minutes) VALUES
-- A1 Beginner
(1, 'A1', 1, 'Chào hỏi & Giới thiệu bản thân', 'Greetings & Self-Introduction', 'Làm quen với mẫu câu chào hỏi tự nhiên, giới thiệu tên, nghề nghiệp, quê hương và cách dùng động từ to be.', 15),
(2, 'A1', 2, 'Gia đình, Bạn bè & Hỏi đường', 'Family, Friends & Asking Directions', 'Từ vựng giao tiếp hằng ngày về người thân, địa điểm quen thuộc và cách hỏi đường lịch sự khi du lịch.', 15),
-- A2 Elementary
(3, 'A2', 1, 'Thói quen hàng ngày & Công việc', 'Daily Routine & Workplace', 'Mô tả lịch trình mỗi ngày, đi lại, thời gian biểu và phân biệt Hiện tại đơn với Hiện tại tiếp diễn.', 20),
(4, 'A2', 2, 'Ẩm thực, Mua sắm & Trải nghiệm', 'Dining, Shopping & Past Experiences', 'Gọi món tại nhà hàng, hỏi giá khi mua sắm và kể lại trải nghiệm cuối tuần bằng thì Quá khứ đơn.', 20),
-- B1 Intermediate
(5, 'B1', 1, 'Tiếng Anh Công sở & Họp nhóm', 'Business Communication & Meetings', 'Từ vựng và cấu trúc trình bày đề xuất, cộng tác nhóm và thảo luận bằng Hiện tại hoàn thành & Động từ khuyết thiếu.', 25),
(6, 'B1', 2, 'Công nghệ & Quản lý Dự án', 'Technology & Project Management', 'Giao tiếp trong môi trường công nghệ, báo cáo tiến độ dự án, sử dụng Câu bị động và Câu điều kiện loại 1 & 2.', 25),
-- B2 Upper-Intermediate
(7, 'B2', 1, 'Thuyết trình & Nghệ thuật Thuyết phục', 'Presentations & Persuasion', 'Cách dẫn dắt bài thuyết trình chuyên nghiệp, đưa dẫn chứng thuyết phục và sử dụng Mệnh đề quan hệ không xác định.', 30),
(8, 'B2', 2, 'Tư duy Phản biện & Giải quyết Vấn đề', 'Critical Thinking & Problem Solving', 'Phân tích nguyên nhân – hệ quả, phản biện lịch sự trong tranh luận bằng Câu điều kiện hỗn hợp và Đảo ngữ cơ bản.', 30),
-- C1 Advanced
(9, 'C1', 1, 'Lãnh đạo & Chiến lược Doanh nghiệp', 'Executive Leadership & Strategy', 'Ngôn ngữ cấp quản lý, đàm phán chiến lược, sử dụng Đảo ngữ phủ định và Cụm phân từ học thuật.', 35),
(10, 'C1', 2, 'Đổi mới Sáng tạo & Kinh tế Toàn cầu', 'Global Innovation & Economics', 'Thảo luận chuyên sâu về chuyển đổi số, bền vững và kinh tế vĩ mô bằng Cấu trúc nhấn mạnh (Cleft Sentences) và Giả định thức.', 35);

-- ============================================================================
-- Seed Data: 60 Vocabularies (6 per lesson)
-- ============================================================================

INSERT IGNORE INTO vocabularies (id, lesson_id, term, reading, phonetic, meaning_vi, part_of_speech, example_sentence, example_vi) VALUES
-- Lesson 1 (A1-1)
(1, 1, 'Greeting', '/ˈɡriː.tɪŋ/', 'GREE-ting', 'Lời chào hỏi', 'Noun', 'A warm greeting makes a great first impression.', 'Một lời chào nồng nhiệt tạo ấn tượng đầu tiên tuyệt vời.'),
(2, 1, 'Introduce', '/ˌɪn.trəˈdjuːs/', 'in-truh-DYOOS', 'Giới thiệu', 'Verb', 'Let me introduce myself to the whole class.', 'Hãy để tôi tự giới thiệu bản thân với cả lớp.'),
(3, 1, 'Engineer', '/ˌen.dʒɪˈnɪər/', 'en-juh-NEER', 'Kỹ sư', 'Noun', 'She works as a software engineer in Da Nang.', 'Cô ấy làm kỹ sư phần mềm tại Đà Nẵng.'),
(4, 1, 'Hometown', '/ˈhoʊm.taʊn/', 'HOHM-town', 'Quê hương', 'Noun', 'My hometown is famous for its peaceful beaches.', 'Quê hương tôi nổi tiếng với những bãi biển yên bình.'),
(5, 1, 'Friendly', '/ˈfrend.li/', 'FREND-lee', 'Thân thiện', 'Adjective', 'Everyone in my new office is very friendly.', 'Mọi người ở văn phòng mới của tôi đều rất thân thiện.'),
(6, 1, 'Nationality', '/ˌnæʃ.əˈnæl.ə.ti/', 'nash-uh-NAL-uh-tee', 'Quốc tịch', 'Noun', 'Please write your full name and nationality on the form.', 'Vui lòng ghi rõ họ tên và quốc tịch vào biểu mẫu.'),

-- Lesson 2 (A1-2)
(7, 2, 'Neighbor', '/ˈneɪ.bər/', 'NAY-ber', 'Hàng xóm', 'Noun', 'Our neighbor helped us carry the heavy boxes.', 'Người hàng xóm đã giúp chúng tôi khiêng những thùng đồ nặng.'),
(8, 2, 'Intersection', '/ˌɪn.tərˈsek.ʃən/', 'in-ter-SEK-shun', 'Ngã tư, giao lộ', 'Noun', 'Turn left at the next intersection to reach the station.', 'Rẽ trái ở ngã tư tiếp theo để đến nhà ga.'),
(9, 2, 'Opposite', '/ˈɒp.ə.zɪt/', 'OP-uh-zit', 'Đối diện', 'Preposition', 'The bookstore is directly opposite the central park.', 'Hiệu sách nằm ngay đối diện công viên trung tâm.'),
(10, 2, 'Relatives', '/ˈrel.ə.tɪvz/', 'REL-uh-tivz', 'Họ hàng, người thân', 'Noun', 'We visit our relatives during the Lunar New Year.', 'Chúng tôi đi thăm họ hàng vào dịp Tết Nguyên Đán.'),
(11, 2, 'Straight', '/streɪt/', 'STRAYT', 'Thẳng (đi thẳng)', 'Adverb', 'Go straight ahead for two hundred meters.', 'Hãy đi thẳng về phía trước khoảng hai trăm mét.'),
(12, 2, 'Subway', '/ˈsʌb.weɪ/', 'SUB-way', 'Tàu điện ngầm', 'Noun', 'Taking the subway is the fastest way to travel downtown.', 'Đi tàu điện ngầm là cách nhanh nhất để vào trung tâm thành phố.'),

-- Lesson 3 (A2-1)
(13, 3, 'Commute', '/kəˈmjuːt/', 'kuh-MYOOT', 'Đi lại (giữa nhà và nơi làm)', 'Verb', 'I commute to the office by motorbike every morning.', 'Tôi đi làm bằng xe máy mỗi sáng.'),
(14, 3, 'Schedule', '/ˈskedʒ.uːl/', 'SKEJ-ool', 'Lịch trình, thời gian biểu', 'Noun', 'My schedule is quite busy this week.', 'Lịch trình tuần này của tôi khá bận rộn.'),
(15, 3, 'Deadline', '/ˈded.laɪn/', 'DED-line', 'Hạn chót', 'Noun', 'We need to submit the report before Friday deadline.', 'Chúng ta cần nộp báo cáo trước hạn chót thứ Sáu.'),
(16, 3, 'Colleague', '/ˈkɒl.iːɡ/', 'KOL-eeg', 'Đồng nghiệp', 'Noun', 'I usually have lunch with my colleagues near the office.', 'Tôi thường ăn trưa cùng các đồng nghiệp gần văn phòng.'),
(17, 3, 'Productive', '/prəˈdʌk.tɪv/', 'pruh-DUK-tiv', 'Hiệu quả, năng suất', 'Adjective', 'Morning is my most productive time of the day.', 'Buổi sáng là khoảng thời gian làm việc năng suất nhất của tôi.'),
(18, 3, 'Organize', '/ˈɔːr.ɡə.naɪz/', 'OR-guh-nize', 'Sắp xếp, tổ chức', 'Verb', 'She uses a digital calendar to organize her daily tasks.', 'Cô ấy dùng lịch điện tử để sắp xếp công việc hằng ngày.'),

-- Lesson 4 (A2-2)
(19, 4, 'Reservation', '/ˌrez.ərˈveɪ.ʃən/', 'rez-er-VAY-shun', 'Đặt bàn, đặt chỗ trước', 'Noun', 'I would like to make a dinner reservation for four people.', 'Tôi muốn đặt bàn ăn tối cho bốn người.'),
(20, 4, 'Recommend', '/ˌrek.əˈmend/', 'rek-uh-MEND', 'Gợi ý, đề xuất', 'Verb', 'Could you recommend a popular local dish here?', 'Bạn có thể gợi ý một món đặc sản địa phương ở đây không?'),
(21, 4, 'Receipt', '/rɪˈsiːt/', 'ri-SEET', 'Hóa đơn, biên lai', 'Noun', 'Please keep your receipt in case you want to exchange the shirt.', 'Vui lòng giữ lại hóa đơn phòng khi bạn muốn đổi áo.'),
(22, 4, 'Discount', '/ˈdɪs.kaʊnt/', 'DIS-kownt', 'Giảm giá, chiết khấu', 'Noun', 'Students receive a twenty percent discount on all books.', 'Sinh viên được giảm giá hai mươi phần trăm cho tất cả các sách.'),
(23, 4, 'Delicious', '/dɪˈlɪʃ.əs/', 'di-LISH-us', 'Ngon miệng', 'Adjective', 'The grilled seafood we had last night was absolutely delicious.', 'Món hải sản nướng chúng tôi ăn tối qua thực sự rất ngon.'),
(24, 4, 'Affordable', '/əˈfɔːr.də.bəl/', 'uh-FOR-duh-bul', 'Giá cả phải chăng', 'Adjective', 'This cafe serves great coffee at an affordable price.', 'Quán cà phê này phục vụ cà phê ngon với mức giá phải chăng.'),

-- Lesson 5 (B1-1)
(25, 5, 'Collaborate', '/kəˈlæb.ə.reɪt/', 'kuh-LAB-uh-rayt', 'Hợp tác, cộng tác', 'Verb', 'Our engineering and design teams collaborate closely on every sprint.', 'Đội kỹ thuật và thiết kế hợp tác chặt chẽ trong mỗi giai đoạn.'),
(26, 5, 'Proposal', '/prəˈpoʊ.zəl/', 'pruh-POH-zul', 'Bản đề xuất', 'Noun', 'The client approved our project proposal yesterday afternoon.', 'Khách hàng đã phê duyệt bản đề xuất dự án vào chiều hôm qua.'),
(27, 5, 'Accomplish', '/əˈkɑːm.plɪʃ/', 'uh-KOM-plish', 'Hoàn thành, đạt được', 'Verb', 'We accomplished all our quarterly targets ahead of schedule.', 'Chúng tôi đã hoàn thành toàn bộ mục tiêu quý trước thời hạn.'),
(28, 5, 'Agenda', '/əˈdʒen.də/', 'uh-JEN-duh', 'Chương trình nghị sự, nội dung họp', 'Noun', 'Please review the meeting agenda before ten o clock.', 'Vui lòng xem trước nội dung cuộc họp trước mười giờ.'),
(29, 5, 'Negotiate', '/nɪˈɡoʊ.ʃi.eɪt/', 'ni-GOH-shee-ayt', 'Đàm phán, thương lượng', 'Verb', 'Both companies agreed to negotiate a long-term partnership.', 'Cả hai công ty đồng ý đàm phán một quan hệ đối tác dài hạn.'),
(30, 5, 'Feedback', '/ˈfiːd.bæk/', 'FEED-bak', 'Phản hồi, góp ý', 'Noun', 'Constructive feedback helps every team member improve faster.', 'Phản hồi mang tính xây dựng giúp mọi thành viên tiến bộ nhanh hơn.'),

-- Lesson 6 (B1-2)
(31, 6, 'Deploy', '/dɪˈplɔɪ/', 'di-PLOY', 'Triển khai (hệ thống/phần mềm)', 'Verb', 'The backend service will be deployed to production tonight.', 'Dịch vụ máy chủ sẽ được triển khai lên hệ thống chính tối nay.'),
(32, 6, 'Milestone', '/ˈmaɪl.stoʊn/', 'MYL-stohn', 'Cột mốc quan trọng', 'Noun', 'Reaching ten thousand active users is a major milestone for us.', 'Đạt mười nghìn người dùng hoạt động là một cột mốc lớn của chúng tôi.'),
(33, 6, 'Troubleshoot', '/ˈtrʌb.əl.ʃuːt/', 'TRUB-ul-shoot', 'Khắc phục sự cố', 'Verb', 'It took two hours to troubleshoot the database connection issue.', 'Chúng tôi mất hai tiếng để khắc phục sự cố kết nối cơ sở dữ liệu.'),
(34, 6, 'Scalable', '/ˈskeɪ.lə.bəl/', 'SKAY-luh-bul', 'Có khả năng mở rộng', 'Adjective', 'We designed a scalable architecture to handle high traffic.', 'Chúng tôi thiết kế một kiến trúc có khả năng mở rộng để chịu tải cao.'),
(35, 6, 'Automate', '/ˈɔː.tə.meɪt/', 'AW-tuh-mayt', 'Tự động hóa', 'Verb', 'Modern teams automate testing to catch software bugs early.', 'Các nhóm hiện đại tự động hóa kiểm thử để phát hiện lỗi sớm.'),
(36, 6, 'Efficiency', '/ɪˈfɪʃ.ən.si/', 'i-FISH-un-see', 'Hiệu suất, tính hiệu quả', 'Noun', 'Cloud tools significantly improved our workflow efficiency.', 'Các công cụ đám mây đã cải thiện đáng kể hiệu suất làm việc.'),

-- Lesson 7 (B2-1)
(37, 7, 'Compelling', '/kəmˈpel.ɪŋ/', 'kum-PEL-ing', 'Thuyết phục, lôi cuốn', 'Adjective', 'She delivered a compelling presentation backed by real data.', 'Cô ấy đã có một bài thuyết trình đầy thuyết phục với số liệu thực tế.'),
(38, 7, 'Emphasize', '/ˈem.fə.saɪz/', 'EM-fuh-size', 'Nhấn mạnh', 'Verb', 'I want to emphasize the importance of user security.', 'Tôi muốn nhấn mạnh tầm quan trọng của bảo mật người dùng.'),
(39, 7, 'Audience', '/ˈɔː.di.əns/', 'AW-dee-uns', 'Khán giả, người nghe', 'Noun', 'A good speaker always adapts the message to the audience.', 'Một diễn giả giỏi luôn điều chỉnh thông điệp cho phù hợp với người nghe.'),
(40, 7, 'Clarify', '/ˈklær.ə.faɪ/', 'KLAR-uh-fy', 'Làm rõ, giải thích rõ', 'Verb', 'Could you clarify the budget breakdown on slide five?', 'Bạn có thể làm rõ bảng phân bổ ngân sách ở trang chiếu thứ năm không?'),
(41, 7, 'Insight', '/ˈɪn.saɪt/', 'IN-site', 'Góc nhìn sâu sắc, hiểu biết sâu', 'Noun', 'Customer interviews provided valuable insights for our roadmap.', 'Các cuộc phỏng vấn khách hàng mang lại nhiều góc nhìn giá trị cho lộ trình.'),
(42, 7, 'Persuasive', '/pərˈsweɪ.sɪv/', 'per-SWAY-siv', 'Có sức thuyết phục', 'Adjective', 'His persuasive arguments convinced the board to invest.', 'Những lập luận thuyết phục của anh ấy đã khiến hội đồng quyết định đầu tư.'),

-- Lesson 8 (B2-2)
(43, 8, 'Hypothesis', '/haɪˈpɒθ.ə.sɪs/', 'hy-POTH-uh-sis', 'Giả thuyết', 'Noun', 'We ran three experiments to test our initial hypothesis.', 'Chúng tôi đã thực hiện ba thử nghiệm để kiểm chứng giả thuyết ban đầu.'),
(44, 8, 'Evaluate', '/ɪˈvæl.ju.eɪt/', 'i-VAL-yoo-ayt', 'Đánh giá', 'Verb', 'Managers should evaluate every option objectively before deciding.', 'Người quản lý nên đánh giá khách quan mọi phương án trước khi quyết định.'),
(45, 8, 'Inevitable', '/ɪnˈev.ɪ.tə.bəl/', 'in-EV-i-tuh-bul', 'Không thể tránh khỏi', 'Adjective', 'Rapid change is inevitable in the software industry.', 'Sự thay đổi nhanh chóng là điều không thể tránh khỏi trong ngành phần mềm.'),
(46, 8, 'Mitigate', '/ˈmɪt.ɪ.ɡeɪt/', 'MIT-i-gayt', 'Giảm nhẹ, giảm thiểu (rủi ro)', 'Verb', 'Regular backups help mitigate the risk of unexpected data loss.', 'Sao lưu định kỳ giúp giảm thiểu rủi ro mất dữ liệu ngoài ý muốn.'),
(47, 8, 'Perspective', '/pərˈspek.tɪv/', 'per-SPEK-tiv', 'Quan điểm, góc nhìn', 'Noun', 'Working abroad gave him a fresh perspective on teamwork.', 'Làm việc ở nước ngoài mang lại cho anh ấy góc nhìn mới về làm việc nhóm.'),
(48, 8, 'Consensus', '/kənˈsen.səs/', 'kun-SEN-sus', 'Sự đồng thuận', 'Noun', 'After a long discussion, the committee finally reached a consensus.', 'Sau cuộc thảo luận dài, ủy ban cuối cùng đã đạt được sự đồng thuận.'),

-- Lesson 9 (C1-1)
(49, 9, 'Alignment', '/əˈlaɪn.mənt/', 'uh-LYNE-munt', 'Sự thống nhất, đồng bộ mục tiêu', 'Noun', 'Strategic alignment across departments accelerates execution.', 'Sự thống nhất chiến lược giữa các phòng ban giúp tăng tốc thực thi.'),
(50, 9, 'Resilience', '/rɪˈzɪl.jəns/', 'ri-ZIL-yuns', 'Khả năng phục hồi, sự kiên cường', 'Noun', 'Organizational resilience is essential during economic uncertainty.', 'Khả năng phục hồi của tổ chức là yếu tố thiết yếu khi kinh tế bất ổn.'),
(51, 9, 'Spearhead', '/ˈspɪər.hed/', 'SPEER-hed', 'Dẫn đầu, tiên phong (một sáng kiến)', 'Verb', 'She was chosen to spearhead the digital transformation initiative.', 'Cô ấy được chọn dẫn đầu sáng kiến chuyển đổi số.'),
(52, 9, 'Pragmatic', '/præɡˈmæt.ɪk/', 'prag-MAT-ik', 'Thực tế, thực dụng theo hướng hiệu quả', 'Adjective', 'Leaders need a pragmatic approach when resources are limited.', 'Nhà lãnh đạo cần cách tiếp cận thực tế khi nguồn lực có hạn.'),
(53, 9, 'Accountability', '/əˌkaʊn.təˈbɪl.ə.ti/', 'uh-kown-tuh-BIL-uh-tee', 'Trách nhiệm giải trình', 'Noun', 'Clear ownership fosters a strong culture of accountability.', 'Phân công rõ ràng nuôi dưỡng văn hóa trách nhiệm cao.'),
(54, 9, 'Benchmark', '/ˈbentʃ.mɑːrk/', 'BENCH-mark', 'Chuẩn mực so sánh, tiêu chuẩn', 'Noun', 'Their customer service sets the industry benchmark for quality.', 'Dịch vụ khách hàng của họ thiết lập chuẩn mực chất lượng cho toàn ngành.'),

-- Lesson 10 (C1-2)
(55, 10, 'Sustainable', '/səˈsteɪ.nə.bəl/', 'suh-STAY-nuh-bul', 'Bền vững', 'Adjective', 'Investors increasingly prioritize sustainable business models.', 'Các nhà đầu tư ngày càng ưu tiên những mô hình kinh doanh bền vững.'),
(56, 10, 'Disruptive', '/dɪsˈrʌp.tɪv/', 'dis-RUP-tiv', 'Đột phá, làm thay đổi cuộc chơi', 'Adjective', 'Generative AI has emerged as a truly disruptive technology.', 'AI tạo sinh đã nổi lên như một công nghệ mang tính đột phá thực sự.'),
(57, 10, 'Macroeconomic', '/ˌmæk.roʊ.iː.kəˈnɒm.ɪk/', 'mak-roh-ee-kuh-NOM-ik', 'Thuộc kinh tế vĩ mô', 'Adjective', 'Macroeconomic trends strongly influence global hiring plans.', 'Các xu hướng kinh tế vĩ mô ảnh hưởng mạnh đến kế hoạch tuyển dụng toàn cầu.'),
(58, 10, 'Catalyst', '/ˈkæt.əl.ɪst/', 'KAT-uh-list', 'Chất xúc tác, nhân tố thúc đẩy', 'Noun', 'Open education platforms act as a catalyst for lifelong learning.', 'Các nền tảng giáo dục mở đóng vai trò chất xúc tác cho việc học suốt đời.'),
(59, 10, 'Unprecedented', '/ʌnˈpres.ɪ.den.tɪd/', 'un-PRES-i-den-tid', 'Chưa từng có tiền lệ', 'Adjective', 'Remote collaboration grew at an unprecedented pace worldwide.', 'Làm việc cộng tác từ xa phát triển với tốc độ chưa từng có trên toàn cầu.'),
(60, 10, 'Viable', '/ˈvaɪ.ə.bəl/', 'VY-uh-bul', 'Khả thi, có thể tồn tại và phát triển', 'Adjective', 'Renewable energy is now an economically viable alternative to coal.', 'Năng lượng tái tạo hiện là giải pháp thay thế khả thi về mặt kinh tế cho than đá.');

-- ============================================================================
-- Seed Data: 20 Grammars (2 per lesson)
-- ============================================================================

INSERT IGNORE INTO grammars (id, lesson_id, pattern, meaning_vi, explanation, example_sentence, example_vi) VALUES
-- Lesson 1 (A1-1)
(1, 1, 'S + am / is / are + Noun / Adj', 'Chủ ngữ là / thì ...', 'Động từ "to be" dùng để giới thiệu tên, nghề nghiệp, quốc tịch và miêu tả trạng thái ở hiện tại. I đi với am; He/She/It đi với is; You/We/They đi với are.', 'I am a university student from Vietnam.', 'Tôi là sinh viên đại học đến từ Việt Nam.'),
(2, 1, 'Wh-word + am/is/are + S?', 'Câu hỏi thông tin với to be', 'Đảo động từ "to be" lên trước chủ ngữ để hỏi tên (What), quê quán (Where), nghề nghiệp hoặc cảm xúc (How).', 'Where is your hometown located?', 'Quê hương của bạn nằm ở đâu?'),

-- Lesson 2 (A1-2)
(3, 2, 'There is + Singular / There are + Plural', 'Có một ... / Có nhiều ...', 'Dùng để giới thiệu sự tồn tại của địa điểm, đồ vật xung quanh. Phủ định thêm "not" (There isn''t / There aren''t).', 'There is a modern library opposite the subway station.', 'Có một thư viện hiện đại đối diện ga tàu điện ngầm.'),
(4, 2, 'Imperatives for Directions (Turn / Go / Take)', 'Câu mệnh lệnh chỉ đường', 'Bắt đầu trực tiếp bằng động từ nguyên mẫu (không có chủ ngữ) để hướng dẫn đường đi ngắn gọn, rõ ràng.', 'Go straight ahead and turn right at the intersection.', 'Đi thẳng về phía trước rồi rẽ phải ở ngã tư.'),

-- Lesson 3 (A2-1)
(5, 3, 'Present Simple vs. Present Continuous', 'Thói quen lặp lại vs. Đang diễn ra', 'Dùng Present Simple (V/Vs) cho thói quen hằng ngày; dùng Present Continuous (am/is/are + V-ing) cho hành động đang xảy ra ngay lúc nói.', 'I usually drink coffee, but today I am drinking green tea.', 'Tôi thường uống cà phê, nhưng hôm nay tôi đang uống trà xanh.'),
(6, 3, 'Adverbs of Frequency (always, usually, often, rarely)', 'Trạng từ chỉ tần suất', 'Trạng từ tần suất đứng TRƯỚC động từ thường và SAU động từ "to be".', 'She is always punctual and usually finishes tasks early.', 'Cô ấy luôn đúng giờ và thường hoàn thành nhiệm vụ sớm.'),

-- Lesson 4 (A2-2)
(7, 4, 'Past Simple (S + V2/V-ed / did not + V)', 'Thì Quá khứ đơn', 'Diễn tả hành động đã xảy ra và kết thúc hoàn toàn tại một thời điểm xác định trong quá khứ (yesterday, last night, two days ago).', 'We visited a cozy seafood restaurant last weekend.', 'Chúng tôi đã ghé một nhà hàng hải sản ấm cúng cuối tuần trước.'),
(8, 4, 'Would like + to V / Noun', 'Muốn ... (lịch sự)', 'Cấu trúc lịch sự thay cho "want" khi gọi món ăn, đặt bàn hoặc đưa ra yêu cầu trong mua sắm.', 'I would like to order grilled salmon and fresh orange juice.', 'Tôi muốn gọi cá hồi nướng và nước cam ép tươi.'),

-- Lesson 5 (B1-1)
(9, 5, 'S + have/has + V3 (Present Perfect)', 'Đã làm gì (còn liên quan hiện tại)', 'Dùng để nói về kinh nghiệm, thành tích hoặc kết quả công việc đã hoàn thành tính đến hiện tại (already, just, yet, since, for).', 'We have already finalized the proposal for our client.', 'Chúng tôi đã hoàn tất bản đề xuất cho khách hàng rồi.'),
(10, 5, 'Modal Verbs (should, must, could, might)', 'Động từ khuyết thiếu trong giao tiếp', 'Dùng "should" để khuyên, "must/have to" để nhấn mạnh nghĩa vụ, "could/might" để đưa ra gợi ý lịch sự trong cuộc họp.', 'We should review the agenda before starting the negotiation.', 'Chúng ta nên xem lại nội dung họp trước khi bắt đầu đàm phán.'),

-- Lesson 6 (B1-2)
(11, 6, 'Passive Voice (S + be + V3 + by O)', 'Câu bị động trong báo cáo kỹ thuật', 'Dùng khi muốn nhấn mạnh vào hành động hoặc kết quả kỹ thuật hơn là người thực hiện.', 'The new payment module was deployed without any downtime.', 'Mô-đun thanh toán mới đã được triển khai mà không bị gián đoạn.'),
(12, 6, 'First & Second Conditionals (If + ...)', 'Câu điều kiện loại 1 & loại 2', 'Loại 1 (If + Hiện tại đơn, will + V) cho tình huống có thật; Loại 2 (If + Quá khứ đơn, would + V) cho giả định không có thật ở hiện tại.', 'If we automate the tests, the team will save ten hours every week.', 'Nếu chúng ta tự động hóa kiểm thử, nhóm sẽ tiết kiệm mười giờ mỗi tuần.'),

-- Lesson 7 (B2-1)
(13, 7, 'Non-defining Relative Clauses (, which / , who ...)', 'Mệnh đề quan hệ không xác định', 'Thêm thông tin bổ sung vào danh từ đã xác định, luôn tách bằng dấu phẩy và KHÔNG dùng "that".', 'Our Q4 report, which includes fresh user insights, will be shared today.', 'Báo cáo quý 4 của chúng tôi, bao gồm các góc nhìn người dùng mới, sẽ được chia sẻ hôm nay.'),
(14, 7, 'Signposting Expressions in Presentations', 'Cụm từ dẫn dắt thuyết trình', 'Dùng các cụm như "To begin with", "Moving on to", "To sum up" để giúp khán giả dễ theo dõi mạch lập luận.', 'Moving on to our next point, I would like to emphasize data security.', 'Chuyển sang điểm tiếp theo, tôi muốn nhấn mạnh về bảo mật dữ liệu.'),

-- Lesson 8 (B2-2)
(15, 8, 'Mixed Conditionals (If + Past Perfect, would + V)', 'Câu điều kiện hỗn hợp', 'Kết hợp giả thiết trái ngược với quá khứ (Loại 3) và kết quả kéo dài đến hiện tại (Loại 2).', 'If we had backed up the server earlier, we would not face this issue now.', 'Nếu chúng ta sao lưu máy chủ sớm hơn, bây giờ ta đã không gặp sự cố này.'),
(16, 8, 'Concession Clauses (Although / Despite / In spite of)', 'Mệnh đề nhượng bộ', 'Although / Even though + S + V; trong khi Despite / In spite of + Danh từ hoặc V-ing.', 'Despite facing tight deadlines, the team maintained high quality.', 'Mặc dù đối mặt với thời hạn gấp rút, cả nhóm vẫn duy trì chất lượng cao.'),

-- Lesson 9 (C1-1)
(17, 9, 'Negative Inversion (Not only + Aux + S + V, but also...)', 'Đảo ngữ phủ định trang trọng', 'Đưa trạng từ phủ định/hạn chế (Not only, Seldom, Rarely, Never) lên đầu câu và đảo trợ động từ để tăng sức nặng học thuật.', 'Not only did she spearhead the project, but she also mentored five juniors.', 'Cô ấy không chỉ dẫn đầu dự án mà còn hướng dẫn năm nhân sự mới.'),
(18, 9, 'Participle Clauses (Having + V3 / V-ing, S + V)', 'Mệnh đề phân từ rút gọn', 'Rút gọn hai mệnh đề cùng chủ ngữ giúp câu văn súc tích, mang sắc thái điều hành và học thuật cao.', 'Having achieved strategic alignment, the company expanded into two new markets.', 'Sau khi đạt được sự thống nhất chiến lược, công ty đã mở rộng sang hai thị trường mới.'),

-- Lesson 10 (C1-2)
(19, 10, 'Cleft Sentences (It is/was ... that / What ... is ...)', 'Câu chẻ nhấn mạnh trọng tâm', 'Dùng để nhấn mạnh một chủ thể, nguyên nhân hoặc yếu tố then chốt trong bài phân tích kinh tế – công nghệ.', 'It is sustainable innovation that drives long-term competitive advantage.', 'Chính sự đổi mới bền vững mới là yếu tố tạo nên lợi thế cạnh tranh dài hạn.'),
(20, 10, 'Subjunctive Mood (suggest / insist / essential that S + V0)', 'Thức giả định trang trọng', 'Sau các động từ/tính từ yêu cầu (recommend, insist, vital, crucial + that), động từ giữ nguyên mẫu không chia (V0) cho mọi ngôi.', 'The board recommended that every division adopt a viable green strategy.', 'Hội đồng quản trị khuyến nghị mọi bộ phận áp dụng một chiến lược xanh khả thi.');

-- ============================================================================
-- Seed Data: 40 Quiz Questions (4 per lesson)
-- ============================================================================

INSERT IGNORE INTO quiz_questions (id, lesson_id, question_text, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
-- Lesson 1 (A1-1)
(1, 1, 'Chọn động từ "to be" đúng: She ___ a software engineer in Da Nang.', 'am', 'is', 'are', 'be', 'B', 'Chủ ngữ ngôi thứ ba số ít "She" đi với "is".'),
(2, 1, 'Từ "Introduce" (/ˌɪn.trəˈdjuːs/) có nghĩa tiếng Việt là gì?', 'Quê hương', 'Giới thiệu', 'Quốc tịch', 'Lời chào', 'B', '"Introduce" là động từ mang nghĩa giới thiệu.'),
(3, 1, 'Câu nào sau đây dùng để tự giới thiệu bản thân tự nhiên nhất?', 'Let me introduce myself.', 'I am hometown Vietnam.', 'She are very friendly.', 'My nationality am student.', 'A', '"Let me introduce myself." là mẫu câu mở lời tự giới thiệu rất tự nhiên.'),
(4, 1, 'Điền từ để hỏi đúng: ___ is your nationality?', 'Who', 'What', 'Where', 'When', 'B', 'Dùng "What is your nationality?" để hỏi quốc tịch.'),

-- Lesson 2 (A1-2)
(5, 2, 'Chọn đáp án đúng: ___ a large park opposite the subway station.', 'There are', 'There is', 'They is', 'It are', 'B', '"a large park" là danh từ số ít nên dùng "There is".'),
(6, 2, 'Từ "Intersection" có nghĩa là gì?', 'Hàng xóm', 'Tàu điện ngầm', 'Ngã tư, giao lộ', 'Họ hàng', 'C', '"Intersection" nghĩa là ngã tư hoặc giao lộ.'),
(7, 2, 'Hoàn thành câu chỉ đường: Go ___ ahead for two hundred meters.', 'opposite', 'straight', 'relatives', 'friendly', 'B', '"Go straight ahead" là cụm từ chuẩn nghĩa là đi thẳng về phía trước.'),
(8, 2, 'Nếu hiệu sách nằm đối diện ngân hàng, ta dùng giới từ nào?', 'under', 'between', 'opposite', 'into', 'C', '"Opposite" nghĩa là đối diện.'),

-- Lesson 3 (A2-1)
(9, 3, 'Điền dạng đúng: Look! He ___ a presentation right now.', 'gives', 'give', 'is giving', 'gave', 'C', 'Dấu hiệu "Look!" và "right now" dùng thì Hiện tại tiếp diễn (is giving).'),
(10, 3, 'Từ "Deadline" mang nghĩa nào sau đây?', 'Hạn chót', 'Đồng nghiệp', 'Lịch trình', 'Hiệu suất', 'A', '"Deadline" nghĩa là hạn chót hoàn thành công việc.'),
(11, 3, 'Chọn vị trí đúng của trạng từ tần suất "usually":', 'She goes usually to work by bus.', 'She usually goes to work by bus.', 'Usually she is go to work by bus.', 'She goes to work usually by bus.', 'B', 'Trạng từ tần suất đứng trước động từ thường: "usually goes".'),
(12, 3, 'Động từ "Commute" có nghĩa là gì?', 'Sắp xếp lịch trình', 'Đi lại giữa nhà và nơi làm việc', 'Tổ chức sự kiện', 'Hợp tác dự án', 'B', '"Commute" chỉ việc đi lại đều đặn hằng ngày giữa nhà và nơi làm việc/học tập.'),

-- Lesson 4 (A2-2)
(13, 4, 'Chọn dạng đúng ở thì Quá khứ đơn: We ___ a great restaurant last night.', 'visit', 'visiting', 'visited', 'visits', 'C', 'Có mốc "last night" nên dùng Quá khứ đơn: "visited".'),
(14, 4, 'Khi muốn đặt bàn trước tại nhà hàng, bạn dùng danh từ nào?', 'Receipt', 'Discount', 'Reservation', 'Schedule', 'C', '"Make a reservation" nghĩa là đặt bàn/đặt chỗ trước.'),
(15, 4, 'Cách gọi món lịch sự nào sau đây là đúng ngữ pháp?', 'I would like to order grilled salmon.', 'I would like ordering grilled salmon.', 'I like to ordering grilled salmon.', 'I would to order grilled salmon.', 'A', 'Cấu trúc chuẩn là "would like + to V" hoặc "would like + Noun".'),
(16, 4, 'Tính từ "Affordable" có nghĩa là gì?', 'Rất đắt đỏ', 'Ngon miệng', 'Giá cả phải chăng', 'Đã hết hàng', 'C', '"Affordable" nghĩa là có giá cả hợp lý, vừa túi tiền.'),

-- Lesson 5 (B1-1)
(17, 5, 'Chọn đáp án đúng: We ___ this project ahead of schedule.', 'has accomplished', 'have accomplished', 'accomplishing', 'was accomplish', 'B', 'Chủ ngữ "We" đi với "have + V3" (have accomplished) trong Hiện tại hoàn thành.'),
(18, 5, 'Từ "Collaborate" có nghĩa là gì?', 'Đàm phán', 'Hợp tác, cộng tác', 'Phê duyệt', 'Phản hồi', 'B', '"Collaborate" nghĩa là hợp tác, cộng tác cùng nhau.'),
(19, 5, 'Tài liệu liệt kê các mục cần thảo luận trong cuộc họp gọi là gì?', 'Agenda', 'Receipt', 'Milestone', 'Hypothesis', 'A', '"Agenda" là chương trình nghị sự / danh sách nội dung cuộc họp.'),
(20, 5, 'Chọn động từ khuyết thiếu phù hợp để đưa ra lời khuyên: You ___ check the slides again.', 'should', 'musts', 'did', 'having', 'A', '"Should + V0" dùng để đưa ra lời khuyên hoặc đề nghị hợp lý.'),

-- Lesson 6 (B1-2)
(21, 6, 'Chuyển sang câu bị động đúng: The new update ___ to production last night.', 'deployed', 'was deployed', 'is deploy', 'has deploying', 'B', 'Bị động ở quá khứ đơn có cấu trúc "was/were + V3": "was deployed".'),
(22, 6, 'Hoàn thành câu điều kiện loại 1: If we automate testing, we ___ fewer bugs.', 'will have', 'would had', 'had', 'having', 'A', 'Điều kiện loại 1: If + Hiện tại đơn, S + will + V0.'),
(23, 6, 'Động từ "Troubleshoot" trong CNTT nghĩa là gì?', 'Tự động hóa', 'Khắc phục sự cố, tìm và sửa lỗi', 'Mở rộng hệ thống', 'Đặt lịch họp', 'B', '"Troubleshoot" nghĩa là chẩn đoán và xử lý sự cố kỹ thuật.'),
(24, 6, 'Một kiến trúc có khả năng mở rộng khi lượng truy cập tăng cao được gọi là:', 'Affordable', 'Scalable', 'Inevitable', 'Friendly', 'B', '"Scalable" nghĩa là có khả năng mở rộng linh hoạt.'),

-- Lesson 7 (B2-1)
(25, 7, 'Chọn đại từ quan hệ đúng cho mệnh đề không xác định: Our Q4 report, ___ is attached below, shows strong growth.', 'that', 'which', 'who', 'what', 'B', 'Trong mệnh đề quan hệ không xác định (có dấu phẩy), dùng "which" cho vật, không dùng "that".'),
(26, 7, 'Từ "Emphasize" có nghĩa là gì?', 'Làm mờ nhạt', 'Nhấn mạnh', 'Phản đối', 'Tạm hoãn', 'B', '"Emphasize" nghĩa là nhấn mạnh một điểm quan trọng.'),
(27, 7, 'Cụm từ nào dùng để chuyển sang phần tiếp theo khi thuyết trình?', 'Moving on to our next point,', 'In spite of the receipt,', 'Turn left at the corner,', 'Go straight ahead,', 'A', '"Moving on to..." là cụm dẫn dắt (signposting) chuẩn trong thuyết trình.'),
(28, 7, 'Một bài thuyết trình lôi cuốn, giàu tính thuyết phục được mô tả bằng tính từ:', 'Compelling', 'Subway', 'Opposite', 'Pragmatic', 'A', '"Compelling" nghĩa là rất lôi cuốn và có sức thuyết phục cao.'),

-- Lesson 8 (B2-2)
(29, 8, 'Hoàn thành câu điều kiện hỗn hợp: If we had tested earlier, we ___ this outage right now.', 'will not face', 'would not face', 'did not face', 'have not faced', 'B', 'Điều kiện hỗn hợp (quá khứ -> hiện tại): If + had + V3, S + would + V0.'),
(30, 8, 'Chọn liên từ đúng: ___ facing a tight schedule, the team delivered on time.', 'Although', 'Even though', 'Despite', 'Because', 'C', 'Sau "Despite" là Danh từ hoặc V-ing ("facing...").'),
(31, 8, 'Động từ "Mitigate" thường đi với danh từ "risk" mang nghĩa gì?', 'Làm tăng rủi ro', 'Giảm nhẹ, giảm thiểu rủi ro', 'Bỏ qua rủi ro', 'Tạo ra giả thuyết', 'B', '"Mitigate risk" là cụm từ chuẩn mang nghĩa giảm thiểu rủi ro.'),
(32, 8, 'Khi cả ủy ban thống nhất chung một quyết định, họ đã đạt được:', 'Hypothesis', 'Consensus', 'Deadline', 'Discount', 'B', '"Reach a consensus" nghĩa là đạt được sự đồng thuận.'),

-- Lesson 9 (C1-1)
(33, 9, 'Chọn câu đảo ngữ phủ định đúng ngữ pháp:', 'Not only she spearheaded the project, but also mentored juniors.', 'Not only did she spearhead the project, but she also mentored juniors.', 'Not only did she spearheaded the project, but also mentored.', 'Not only was she spearhead the project, she mentored.', 'B', 'Đảo ngữ với "Not only": Not only + trợ động từ (did) + S + V0.'),
(34, 9, 'Rút gọn mệnh đề phân từ đúng: ___ strategic alignment, the firm expanded globally.', 'Having achieved', 'Have achieved', 'Achieve', 'To achieving', 'A', '"Having + V3" diễn tả hành động xảy ra hoàn tất trước hành động ở mệnh đề chính.'),
(35, 9, 'Động từ "Spearhead" mang nghĩa nào trong môi trường lãnh đạo?', 'Từ chối tham gia', 'Dẫn đầu, tiên phong một sáng kiến', 'Cắt giảm ngân sách', 'Kiểm tra lỗi chính tả', 'B', '"Spearhead an initiative" nghĩa là dẫn dắt, tiên phong triển khai một sáng kiến.'),
(36, 9, 'Từ "Resilience" dùng để chỉ phẩm chất nào của tổ chức?', 'Khả năng phục hồi và vượt qua biến động', 'Sự phụ thuộc vào một khách hàng', 'Chi phí vận hành cố định', 'Tốc độ giảm giá sản phẩm', 'A', '"Resilience" là khả năng thích ứng và phục hồi mạnh mẽ trước khó khăn.'),

-- Lesson 10 (C1-2)
(37, 10, 'Chọn câu chẻ (Cleft Sentence) nhấn mạnh đúng:', 'It is sustainable innovation that drives long-term growth.', 'It is sustainable innovation who drives long-term growth.', 'It are sustainable innovation that drive long-term growth.', 'Is sustainable innovation what driving growth.', 'A', 'Cấu trúc câu chẻ chuẩn: "It is/was + [thành phần nhấn mạnh] + that + ...".'),
(38, 10, 'Chia động từ đúng ở thức giả định (Subjunctive): The board recommended that every team ___ a green policy.', 'adopts', 'adopted', 'adopt', 'adopting', 'C', 'Trong thức giả định sau "recommend that", động từ luôn ở dạng nguyên mẫu (adopt).'),
(39, 10, 'Từ "Catalyst" trong bối cảnh giáo dục và kinh tế mang nghĩa bóng là gì?', 'Rào cản lớn', 'Chất xúc tác, nhân tố thúc đẩy thay đổi', 'Chi phí phát sinh', 'Báo cáo tài chính', 'B', '"Catalyst" mang nghĩa chất xúc tác giúp quá trình phát triển diễn ra nhanh hơn.'),
(40, 10, 'Tính từ "Unprecedented" có nghĩa là gì?', 'Quen thuộc hằng ngày', 'Chưa từng có tiền lệ', 'Không khả thi', 'Mang tính tạm thời', 'B', '"Unprecedented" nghĩa là chưa từng xảy ra trước đây / chưa từng có tiền lệ.');
