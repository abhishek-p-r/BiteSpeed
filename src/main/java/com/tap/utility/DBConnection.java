
package com.tap.utility;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String URL =
        "jdbc:mysql://mysql-3c7b1aaa-abhishekp08280-d600.e.aivencloud.com:12946/tap_foods?sslMode=REQUIRED&serverTimezone=UTC";

    public static Connection getConnection() {

        String user = System.getenv("DB_USERNAME");
        String password = System.getenv("DB_PASSWORD");

        if (user == null || password == null) {
            System.err.println("Database credentials missing!");
            return null;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                URL, user, password
            );

            System.out.println("Aiven MySQL Connected Successfully!");

            return con;

        } catch (ClassNotFoundException | SQLException e) {
            System.err.println("Database connection failed!");
            e.printStackTrace();
            return null;
        }
    }
}
