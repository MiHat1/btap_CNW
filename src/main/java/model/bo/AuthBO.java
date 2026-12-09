package model.bo;

import model.bean.User;
import model.dao.ProgressDAO;
import model.dao.QuizDAO;
import model.dao.UserDAO;
import model.util.PasswordUtil;

import java.sql.SQLException;
import java.util.Optional;

public class AuthBO {
    private final UserDAO userDAO = new UserDAO();
    private final ProgressDAO progressDAO = new ProgressDAO();
    private final QuizDAO quizDAO = new QuizDAO();

    public Optional<User> authenticate(String identifier, String rawPassword) throws SQLException {
        if (identifier == null || identifier.isBlank() || rawPassword == null) {
            return Optional.empty();
        }
        Optional<User> userOpt = userDAO.findByEmailOrUsername(identifier.trim());
        if (userOpt.isEmpty() || !PasswordUtil.verify(rawPassword, userOpt.get().getPasswordHash())) {
            return Optional.empty();
        }
        User user = userOpt.get();
        user.setPasswordHash(null);
        return Optional.of(user);
    }

    public String registerUser(String username, String email, String fullName, String rawPassword, String targetLevel)
            throws SQLException {
        String cleanUser = username == null ? "" : username.trim();
        String cleanEmail = email == null ? "" : email.trim().toLowerCase();
        String cleanName = fullName == null ? "" : fullName.trim();
        String cleanLevel = targetLevel == null ? "A1" : targetLevel.trim().toUpperCase();

        if (cleanUser.length() < 3 || !cleanUser.matches("^[a-zA-Z0-9_]{3,30}$")) {
            return "Tên đăng nhập phải dài 3-30 ký tự, chỉ gồm chữ, số và dấu gạch dưới.";
        }
        if (rawPassword == null || rawPassword.length() < 8) {
            return "Mật khẩu phải có ít nhất 8 ký tự.";
        }
        if (userDAO.existsByUsernameOrEmail(cleanUser, cleanEmail)) {
            return "Email hoặc tên đăng nhập đã tồn tại trên hệ thống.";
        }
        if (!cleanLevel.matches("^(A1|A2|B1|B2|C1)$")) {
            cleanLevel = "A1";
        }

        User user = new User();
        user.setUsername(cleanUser);
        user.setEmail(cleanEmail);
        user.setFullName(cleanName.isEmpty() ? cleanUser : cleanName);
        user.setPasswordHash(PasswordUtil.hash(rawPassword));
        user.setRole("USER");
        user.setTargetLevel(cleanLevel);
        user.setXpPoints(0);

        userDAO.createUser(user);
        return null;
    }

    public String updateProfile(User sessionUser, String fullName, String targetLevel) throws SQLException {
        String cleanName = fullName == null ? "" : fullName.trim();
        String cleanLevel = targetLevel == null ? "A1" : targetLevel.trim().toUpperCase();
        if (cleanName.length() < 2 || cleanName.length() > 100) {
            return "Họ và tên phải có độ dài từ 2 đến 100 ký tự.";
        }
        if (!cleanLevel.matches("^(A1|A2|B1|B2|C1)$")) {
            cleanLevel = "A1";
        }
        userDAO.updateProfile(sessionUser.getId(), cleanName, cleanLevel);
        sessionUser.setFullName(cleanName);
        sessionUser.setTargetLevel(cleanLevel);
        return null;
    }

    public String changePassword(long userId, String currentPassword, String newPassword, String confirmPassword)
            throws SQLException {
        if (newPassword == null || newPassword.length() < 8) {
            return "Mật khẩu mới phải có ít nhất 8 ký tự.";
        }
        if (!newPassword.equals(confirmPassword)) {
            return "Mật khẩu xác nhận không khớp.";
        }
        Optional<User> userOpt = userDAO.findById(userId);
        if (userOpt.isEmpty() || !PasswordUtil.verify(currentPassword, userOpt.get().getPasswordHash())) {
            return "Mật khẩu hiện tại không chính xác.";
        }
        userDAO.updatePassword(userId, PasswordUtil.hash(newPassword));
        return null;
    }

    public User getFreshUser(User sessionUser) throws SQLException {
        User freshUser = userDAO.findById(sessionUser.getId()).orElse(sessionUser);
        freshUser.setPasswordHash(null);
        return freshUser;
    }

    public int countUsers() throws SQLException {
        return userDAO.countAll();
    }

    public void seedDemoUsersIfMissing() throws SQLException {
        String defaultHash = PasswordUtil.hash("Admin@123");
        userDAO.ensureSeedUser("admin_en", "admin@englishhub.vn", defaultHash, "Quản trị viên EnglishHub", "ADMIN", "C1", 1250);
        userDAO.ensureSeedUser("hocvien_en", "hocvien@englishhub.vn", defaultHash, "Trần Hoàng Nam", "USER", "B1", 460);

        // Seed realistic demo progress & quiz attempts for demo learner so Dashboard is rich on first login
        Optional<User> learnerOpt = userDAO.findByEmailOrUsername("hocvien@englishhub.vn");
        if (learnerOpt.isPresent()) {
            long uid = learnerOpt.get().getId();
            if (progressDAO.countMasteredByUserId(uid) == 0) {
                long[] sampleMasteredVocabs = {1, 2, 3, 4, 7, 8, 13, 14, 15, 25, 26};
                for (long vid : sampleMasteredVocabs) {
                    try {
                        progressDAO.toggleMastered(uid, vid, true);
                    } catch (SQLException ignored) {
                    }
                }
            }
            if (quizDAO.countAttemptsByUser(uid) == 0) {
                try {
                    quizDAO.saveAttempt(uid, 1L, 4, 4);
                    quizDAO.saveAttempt(uid, 2L, 3, 4);
                    quizDAO.saveAttempt(uid, 3L, 4, 4);
                    quizDAO.saveAttempt(uid, 5L, 3, 4);
                } catch (SQLException ignored) {
                }
            }
        }
    }
}
