package com.collectx.iam.config;

import com.collectx.iam.entity.Role;
import com.collectx.iam.entity.User;
import com.collectx.iam.entity.UserStatus;
import com.collectx.iam.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * Seeds default users into the database on startup if the users table is empty.
 * This ensures the app is usable immediately after a fresh install.
 *
 * Default credentials:
 *   admin@collectx.com  / Admin@1234    (ADMIN)
 *   riya@gmail.com      / Riya@1234     (ADMIN)
 *   agent@collectx.com  / Agent@1234    (AGENT)
 *   super@collectx.com  / Super@1234    (SUPERVISOR)
 *   field@collectx.com  / Field@1234    (FIELD)
 *   recovery@collectx.com / Recov@1234  (RECOVERY)
 *   compliance@collectx.com / Comp@1234 (COMPLIANCE)
 */
@Component
@RequiredArgsConstructor
public class DataSeeder implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(DataSeeder.class);

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) {
        if (userRepository.count() > 0) {
            log.info("DataSeeder: users table already has data — skipping seed.");
            return;
        }

        log.info("DataSeeder: seeding default users...");

        seed("Riya Sharma",        "riya@gmail.com",           "Riya@1234",   Role.ADMIN,      "9000000001");
        seed("Admin User",         "admin@collectx.com",       "Admin@1234",  Role.ADMIN,      "9000000002");
        seed("Agent One",          "agent@collectx.com",       "Agent@1234",  Role.AGENT,      "9000000003");
        seed("Supervisor One",     "super@collectx.com",       "Super@1234",  Role.SUPERVISOR, "9000000004");
        seed("Field Officer",      "field@collectx.com",       "Field@1234",  Role.FIELD,      "9000000005");
        seed("Recovery Officer",   "recovery@collectx.com",    "Recov@1234",  Role.RECOVERY,   "9000000006");
        seed("Compliance Officer", "compliance@collectx.com",  "Comp@1234",   Role.COMPLIANCE, "9000000007");

        log.info("DataSeeder: {} default users created.", userRepository.count());
    }

    private void seed(String name, String email, String password, Role role, String phone) {
        User u = new User();
        u.setName(name);
        u.setEmail(email);
        u.setPassword(passwordEncoder.encode(password));
        u.setRole(role);
        u.setStatus(UserStatus.ACTIVE);
        u.setPhone(phone);
        userRepository.save(u);
        log.info("  Created user: {} [{}]", email, role);
    }
}
