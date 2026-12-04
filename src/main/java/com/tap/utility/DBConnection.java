
package com.tap.utility;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;

public class DBConnection {

    private static final String URL =
        "jdbc:mysql://mysql-3c7b1aaa-abhishekp08280-d600.e.aivencloud.com:12946/tap_foods?sslMode=REQUIRED&serverTimezone=UTC";

    private static volatile boolean schemaInitialized = false;

    private static final String[] SCHEMA_DDL = {
        "CREATE TABLE IF NOT EXISTS users ("
            + "user_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "full_name VARCHAR(150) NOT NULL,"
            + "email VARCHAR(150) UNIQUE,"
            + "phone VARCHAR(30),"
            + "password VARCHAR(255),"
            + "gender VARCHAR(20),"
            + "dob DATE,"
            + "profile_image VARCHAR(500),"
            + "role VARCHAR(50) DEFAULT 'CUSTOMER',"
            + "status VARCHAR(30) DEFAULT 'ACTIVE',"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,"
            + "INDEX idx_users_phone (phone)"
            + ")",
        "CREATE TABLE IF NOT EXISTS admin ("
            + "admin_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "name VARCHAR(150),"
            + "username VARCHAR(150),"
            + "email VARCHAR(150),"
            + "password VARCHAR(255),"
            + "phone_number VARCHAR(30),"
            + "role VARCHAR(50) DEFAULT 'ADMIN',"
            + "active BOOLEAN DEFAULT TRUE,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS admins ("
            + "admin_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "name VARCHAR(150),"
            + "username VARCHAR(150),"
            + "email VARCHAR(150),"
            + "password VARCHAR(255),"
            + "phone_number VARCHAR(30),"
            + "role VARCHAR(50) DEFAULT 'ADMIN',"
            + "active BOOLEAN DEFAULT TRUE,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS admin_log ("
            + "log_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "admin_id INT,"
            + "action VARCHAR(100),"
            + "description TEXT,"
            + "log_time TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS auth_token ("
            + "token_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "token VARCHAR(255),"
            + "expiry_time TIMESTAMP NULL DEFAULT NULL,"
            + "active BOOLEAN DEFAULT TRUE"
            + ")",
        "CREATE TABLE IF NOT EXISTS restaurants ("
            + "restaurant_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "owner_id INT DEFAULT 0,"
            + "restaurant_name VARCHAR(150) NOT NULL,"
            + "description TEXT,"
            + "cuisine_type VARCHAR(100),"
            + "phone VARCHAR(30),"
            + "email VARCHAR(150),"
            + "address VARCHAR(255),"
            + "city VARCHAR(100),"
            + "state VARCHAR(100),"
            + "pincode VARCHAR(20),"
            + "opening_time VARCHAR(30),"
            + "closing_time VARCHAR(30),"
            + "image VARCHAR(500),"
            + "rating DOUBLE DEFAULT 4.5,"
            + "is_active BOOLEAN DEFAULT TRUE,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS restaurant_images ("
            + "image_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "restaurant_id INT,"
            + "image_url VARCHAR(500),"
            + "image_type VARCHAR(50),"
            + "display_order INT DEFAULT 0,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS menu ("
            + "menu_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "restaurant_id INT,"
            + "item_name VARCHAR(150) NOT NULL,"
            + "description TEXT,"
            + "price DOUBLE NOT NULL DEFAULT 0,"
            + "is_available BOOLEAN DEFAULT TRUE,"
            + "category VARCHAR(100),"
            + "image_path VARCHAR(500),"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,"
            + "deleted_at TIMESTAMP NULL DEFAULT NULL"
            + ")",
        "CREATE TABLE IF NOT EXISTS menu_items ("
            + "menu_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "restaurant_id INT,"
            + "item_name VARCHAR(150) NOT NULL,"
            + "description TEXT,"
            + "price DOUBLE NOT NULL DEFAULT 0,"
            + "is_available BOOLEAN DEFAULT TRUE,"
            + "category VARCHAR(100),"
            + "image VARCHAR(500),"
            + "image_path VARCHAR(500),"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,"
            + "deleted_at TIMESTAMP NULL DEFAULT NULL"
            + ")",
        "CREATE TABLE IF NOT EXISTS menu_category ("
            + "category_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "restaurant_id INT,"
            + "category_name VARCHAR(150),"
            + "description TEXT,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,"
            + "deleted_at TIMESTAMP NULL DEFAULT NULL"
            + ")",
        "CREATE TABLE IF NOT EXISTS menu_item ("
            + "menu_item_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "restaurant_id INT,"
            + "category_id INT,"
            + "item_name VARCHAR(150),"
            + "description TEXT,"
            + "price DOUBLE DEFAULT 0,"
            + "image_url VARCHAR(500),"
            + "is_available BOOLEAN DEFAULT TRUE,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,"
            + "deleted_at TIMESTAMP NULL DEFAULT NULL"
            + ")",
        "CREATE TABLE IF NOT EXISTS cart ("
            + "cart_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS cart_items ("
            + "cart_item_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "cart_id INT,"
            + "menu_id INT,"
            + "quantity INT DEFAULT 1,"
            + "price DOUBLE DEFAULT 0"
            + ")",
        "CREATE TABLE IF NOT EXISTS address ("
            + "address_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "address_line1 VARCHAR(255),"
            + "address_line2 VARCHAR(255),"
            + "city VARCHAR(100),"
            + "state VARCHAR(100),"
            + "pincode VARCHAR(20),"
            + "landmark VARCHAR(150),"
            + "is_default BOOLEAN DEFAULT FALSE"
            + ")",
        "CREATE TABLE IF NOT EXISTS user_addresses ("
            + "address_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "address_line VARCHAR(255),"
            + "city VARCHAR(100),"
            + "state VARCHAR(100),"
            + "pincode VARCHAR(20),"
            + "address_type VARCHAR(50),"
            + "is_default BOOLEAN DEFAULT FALSE"
            + ")",
        "CREATE TABLE IF NOT EXISTS user_address ("
            + "address_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "house_no VARCHAR(100),"
            + "street VARCHAR(255),"
            + "city VARCHAR(100),"
            + "state VARCHAR(100),"
            + "pincode VARCHAR(20),"
            + "landmark VARCHAR(150),"
            + "address_type VARCHAR(50),"
            + "is_default BOOLEAN DEFAULT FALSE"
            + ")",
        "CREATE TABLE IF NOT EXISTS coupons ("
            + "coupon_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "coupon_code VARCHAR(50) UNIQUE,"
            + "discount_percentage DOUBLE DEFAULT 0,"
            + "expiry_date DATE,"
            + "minimum_order_amount DOUBLE DEFAULT 0,"
            + "is_active BOOLEAN DEFAULT TRUE"
            + ")",
        "CREATE TABLE IF NOT EXISTS user_coupons ("
            + "id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "coupon_id INT,"
            + "is_used BOOLEAN DEFAULT FALSE,"
            + "assigned_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS orders ("
            + "order_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "restaurant_id INT,"
            + "address_id INT,"
            + "order_date TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "total_amount DOUBLE DEFAULT 0,"
            + "payment_status VARCHAR(50),"
            + "order_status VARCHAR(50),"
            + "payment_mode VARCHAR(50) DEFAULT 'COD'"
            + ")",
        "CREATE TABLE IF NOT EXISTS order_items ("
            + "order_item_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "order_id INT,"
            + "menu_id INT,"
            + "quantity INT DEFAULT 1,"
            + "price DOUBLE DEFAULT 0,"
            + "subtotal DOUBLE DEFAULT 0"
            + ")",
        "CREATE TABLE IF NOT EXISTS order_history ("
            + "order_history_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "order_id INT,"
            + "user_id INT,"
            + "total_amount DOUBLE DEFAULT 0,"
            + "status VARCHAR(50),"
            + "created_date TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS payments ("
            + "payment_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "order_id INT,"
            + "amount DOUBLE DEFAULT 0,"
            + "payment_method VARCHAR(50),"
            + "payment_status VARCHAR(50),"
            + "transaction_id VARCHAR(150),"
            + "payment_date TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS delivery_agents ("
            + "agent_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "full_name VARCHAR(150),"
            + "phone VARCHAR(30),"
            + "email VARCHAR(150),"
            + "vehicle_number VARCHAR(50),"
            + "vehicle_type VARCHAR(50),"
            + "status VARCHAR(50) DEFAULT 'AVAILABLE'"
            + ")",
        "CREATE TABLE IF NOT EXISTS delivery_tracking ("
            + "tracking_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "order_id INT,"
            + "agent_id INT DEFAULT 0,"
            + "current_location VARCHAR(255),"
            + "estimated_delivery VARCHAR(100),"
            + "delivery_status VARCHAR(50),"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS login_history ("
            + "login_history_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "login_time TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "logout_time TIMESTAMP NULL DEFAULT NULL,"
            + "ip_address VARCHAR(100),"
            + "device_info VARCHAR(255),"
            + "login_status VARCHAR(50)"
            + ")",
        "CREATE TABLE IF NOT EXISTS reviews ("
            + "review_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "restaurant_id INT,"
            + "rating INT,"
            + "review_text TEXT,"
            + "review_date TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS wishlist ("
            + "wishlist_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "menu_item_id INT,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS support_tickets ("
            + "ticket_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "subject VARCHAR(255),"
            + "message TEXT,"
            + "status VARCHAR(50) DEFAULT 'OPEN',"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS system_settings ("
            + "setting_key VARCHAR(100) PRIMARY KEY,"
            + "setting_value TEXT,"
            + "description TEXT,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS email_otp ("
            + "id INT AUTO_INCREMENT PRIMARY KEY,"
            + "email VARCHAR(150),"
            + "otp VARCHAR(20),"
            + "expiry_time TIMESTAMP NULL DEFAULT NULL"
            + ")",
        "CREATE TABLE IF NOT EXISTS email_verification ("
            + "id INT AUTO_INCREMENT PRIMARY KEY,"
            + "email VARCHAR(150),"
            + "is_verified BOOLEAN DEFAULT FALSE,"
            + "verified_at TIMESTAMP NULL DEFAULT NULL"
            + ")",
        "CREATE TABLE IF NOT EXISTS password_reset ("
            + "id INT AUTO_INCREMENT PRIMARY KEY,"
            + "email VARCHAR(150),"
            + "reset_token VARCHAR(255),"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,"
            + "expires_at TIMESTAMP NULL DEFAULT NULL"
            + ")",
        "CREATE TABLE IF NOT EXISTS otp ("
            + "otp_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "otp_code VARCHAR(20),"
            + "expiry_time TIMESTAMP NULL DEFAULT NULL,"
            + "is_verified BOOLEAN DEFAULT FALSE,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")",
        "CREATE TABLE IF NOT EXISTS notification ("
            + "notification_id INT AUTO_INCREMENT PRIMARY KEY,"
            + "user_id INT,"
            + "title VARCHAR(255),"
            + "message TEXT,"
            + "is_read BOOLEAN DEFAULT FALSE,"
            + "created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP"
            + ")"
    };

    /**
     * Ensures required tables exist once per JVM so a fresh database works automatically.
     */
    private static void ensureSchema(Connection con) {
        if (schemaInitialized || con == null) {
            return;
        }
        synchronized (DBConnection.class) {
            if (schemaInitialized) {
                return;
            }
            boolean allOk = true;
            try (Statement stmt = con.createStatement()) {
                for (String ddl : SCHEMA_DDL) {
                    try {
                        stmt.executeUpdate(ddl);
                    } catch (SQLException ex) {
                        allOk = false;
                        System.err.println("Schema init warning: " + ex.getMessage());
                    }
                }
            } catch (SQLException ex) {
                allOk = false;
                System.err.println("Schema init failed: " + ex.getMessage());
            }
            if (allOk) {
                schemaInitialized = true;
                System.out.println("Database schema verified on tap_foods.");
            }
        }
    }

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

            Connection con = DriverManager.getConnection(
                URL,
                USER,
                PASSWORD
            );

            System.out.println("Database Connected Successfully to Aiven MySQL!");
            ensureSchema(con);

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
