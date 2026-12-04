
package com.tap.utility;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String URL =
        "jdbc:mysql://mysql-3c7b1aaa-abhishekp08280-d600.e.aivencloud.com:12946/tap_foods?sslMode=REQUIRED&serverTimezone=UTC";

    public static Connection getConnection() {

        String USER = System.getenv("DB_USERNAME");
        String PASSWORD = System.getenv("DB_PASSWORD");

        if (USER == null || USER.trim().isEmpty()
                || PASSWORD == null || PASSWORD.isEmpty()) {

            System.err.println("ERROR: Database credentials are missing!");
            return null;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            if (DriverManager.getLoginTimeout() == 0) {
                DriverManager.setLoginTimeout(5);
            }

            Connection con = DriverManager.getConnection(
                URL,
                USER,
                PASSWORD
            );

            System.out.println("Database Connected Successfully to Aiven MySQL!");

            return con;

        } catch (ClassNotFoundException e) {

            System.err.println("ERROR: MySQL JDBC Driver not found!");
            e.printStackTrace();

        } catch (SQLException e) {

            System.err.println("ERROR: Aiven MySQL connection failed!");
            e.printStackTrace();
        }

        return null;
    }
}
