package model.bo;

import model.bean.User;
import model.dao.ProgressDAO;
import model.dao.UserDAO;

import java.sql.SQLException;

public class ProgressBO {
    private final ProgressDAO progressDAO = new ProgressDAO();
    private final UserDAO userDAO = new UserDAO();

    public void updateVocabProgress(User currentUser, long vocabId, boolean mastered) throws SQLException {
        progressDAO.toggleMastered(currentUser.getId(), vocabId, mastered);
        if (mastered) {
            userDAO.addXp(currentUser.getId(), 10);
            currentUser.setXpPoints(currentUser.getXpPoints() + 10);
        }
    }

    public int awardListeningXp(User currentUser, int correctCount) throws SQLException {
        int earnedXp = Math.max(0, Math.min(correctCount, 20)) * 15;
        if (currentUser != null && earnedXp > 0) {
            userDAO.addXp(currentUser.getId(), earnedXp);
            currentUser.setXpPoints(currentUser.getXpPoints() + earnedXp);
        }
        return earnedXp;
    }

    public int countMastered(long userId) throws SQLException {
        return progressDAO.countMasteredByUserId(userId);
    }

    public int calculateMasteryPercent(int mastered, int total) {
        return total > 0 ? (int) Math.round((mastered * 100.0) / total) : 0;
    }
}
