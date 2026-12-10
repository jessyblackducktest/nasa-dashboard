// INTENTIONALLY VULNERABLE: demo code for Polaris multi-language SAST
// (docs/POLARIS-USECASES.md). No build file on purpose: Java is a
// build-required language for full SAST, so Polaris shows its build guidance.
// Not part of the app. Do not fix.
package com.nasa.dashboard;

import java.security.MessageDigest;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.Random;

public class MissionLookup {

    // CWE-89: SQL injection
    public ResultSet findMission(Connection conn, String name) throws Exception {
        Statement st = conn.createStatement();
        return st.executeQuery("SELECT * FROM missions WHERE name = '" + name + "'");
    }

    // CWE-328: weak hash for credentials
    public byte[] hashPassword(String password) throws Exception {
        return MessageDigest.getInstance("MD5").digest(password.getBytes("UTF-8"));
    }

    // CWE-330: predictable random for a session token
    public String sessionToken() {
        return Long.toHexString(new Random().nextLong());
    }

    // CWE-798: hardcoded credential
    private static final String TELEMETRY_DB_PASSWORD = "apollo11-demo-password";
}
