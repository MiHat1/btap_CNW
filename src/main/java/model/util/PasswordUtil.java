package model.util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Password hashing utility using BCrypt with cost factor 12.
 */
public final class PasswordUtil {
    private static final int BCRYPT_COST = 12;

    private PasswordUtil() {
    }

    public static String hash(String plainPassword) {
        return BCrypt.hashpw(plainPassword, BCrypt.gensalt(BCRYPT_COST));
    }

    public static boolean verify(String plainPassword, String hashedPassword) {
        if (plainPassword == null || hashedPassword == null || !hashedPassword.startsWith("$2")) {
            return false;
        }
        return BCrypt.checkpw(plainPassword, hashedPassword);
    }
}
