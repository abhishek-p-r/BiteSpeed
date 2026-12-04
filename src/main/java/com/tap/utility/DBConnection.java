
package com.tap.utility;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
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
                seedStarterData(con);
                schemaInitialized = true;
                System.out.println("Database schema verified on tap_foods.");
            }
        }
    }

    /**
     * Seeds starter restaurants, menu items, coupons, and delivery agent only when empty.
     */
    private static void seedStarterData(Connection con) {
        try (Statement st = con.createStatement()) {
            int restCount = 0;
            try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM restaurants")) {
                if (rs.next()) {
                    restCount = rs.getInt(1);
                }
            }
            if (restCount == 0) {
                String insertRest = "INSERT INTO restaurants "
                    + "(owner_id, restaurant_name, description, cuisine_type, phone, email, address, city, state, pincode, opening_time, closing_time, image, rating, is_active) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                Object[][] restaurants = {
                    {0, "Empire Restaurant", "Enjoy premium North Indian delicacies crafted by world-class culinary experts at Empire Restaurant.", "North Indian", "+91 8040112201", "empire@bitespeed.in", "80 Feet Rd, Indiranagar", "Bengaluru", "Karnataka", "560038", "09:00 AM", "11:30 PM", "empire.png", 4.5, true},
                    {0, "Udupi Grand", "Enjoy premium South Indian delicacies crafted by world-class culinary experts at Udupi Grand.", "South Indian", "+91 8040112202", "udupi@bitespeed.in", "Jayanagar 4th Block", "Bengaluru", "Karnataka", "560011", "07:00 AM", "10:30 PM", "udupi.png", 4.5, true},
                    {0, "Pizza Hub", "Neapolitan stone-baked pizzas, garlic knots & wood-fired Italian classics.", "Italian", "+91 8040112203", "pizzahub@bitespeed.in", "Church Street, MG Road", "Bengaluru", "Karnataka", "560001", "10:00 AM", "11:59 PM", "pizzahub.png", 4.6, true},
                    {0, "Chinese Wok", "Hand-pulled ramen bowls, crispy dim sum & smoky wok specialties.", "Chinese", "+91 8040112204", "wok@bitespeed.in", "12th Main, Koramangala", "Bengaluru", "Karnataka", "560034", "11:00 AM", "11:00 PM", "chinesewok.png", 4.4, true},
                    {0, "BBQ Nation", "Live-grill smoky barbecue platters, kebabs & festive buffets.", "Barbecue", "+91 8040112205", "bbq@bitespeed.in", "100 Feet Rd, Indiranagar", "Bengaluru", "Karnataka", "560038", "12:00 PM", "11:30 PM", "bbqnation.png", 4.8, true},
                    {0, "Domino's Pizza", "Hot oven-fresh gourmet pizzas delivered in 30 minutes or less.", "Italian", "+91 8040112206", "dominos@bitespeed.in", "Brigade Road", "Bengaluru", "Karnataka", "560001", "10:00 AM", "11:59 PM", "dominos.jpg", 4.7, true}
                };
                int[] restIds = new int[restaurants.length];
                try (PreparedStatement ps = con.prepareStatement(insertRest, Statement.RETURN_GENERATED_KEYS)) {
                    for (int i = 0; i < restaurants.length; i++) {
                        Object[] r = restaurants[i];
                        ps.setInt(1, (Integer) r[0]);
                        ps.setString(2, (String) r[1]);
                        ps.setString(3, (String) r[2]);
                        ps.setString(4, (String) r[3]);
                        ps.setString(5, (String) r[4]);
                        ps.setString(6, (String) r[5]);
                        ps.setString(7, (String) r[6]);
                        ps.setString(8, (String) r[7]);
                        ps.setString(9, (String) r[8]);
                        ps.setString(10, (String) r[9]);
                        ps.setString(11, (String) r[10]);
                        ps.setString(12, (String) r[11]);
                        ps.setString(13, (String) r[12]);
                        ps.setDouble(14, (Double) r[13]);
                        ps.setBoolean(15, (Boolean) r[14]);
                        ps.executeUpdate();
                        try (ResultSet keys = ps.getGeneratedKeys()) {
                            restIds[i] = keys.next() ? keys.getInt(1) : (i + 1);
                        }
                    }
                }

                int menuCount = 0;
                try (ResultSet rsM = st.executeQuery("SELECT COUNT(*) FROM menu")) {
                    if (rsM.next()) {
                        menuCount = rsM.getInt(1);
                    }
                }
                if (menuCount == 0) {
                    Object[][] menus = {
                        {restIds[0], "Mutton Biryani", "Authentic slow-cooked Dum Mutton Biryani with saffron basmati rice & raita.", 350.0, "Indian", "2.jpg"},
                        {restIds[0], "Old Delhi Butter Chicken", "Charred tandoori chicken simmered in velvety makhani tomato gravy.", 380.0, "Indian", "5.jpg"},
                        {restIds[0], "Paneer Butter Masala", "Cottage cheese cubes simmered in rich creamy spiced tomato gravy.", 220.0, "Indian", "4.jpg"},
                        {restIds[1], "Thatte Idle", "Signature plate-sized steamed South Indian rice cakes served with butter & chutneys.", 180.0, "South Indian", "7.jpg"},
                        {restIds[1], "Idli Vada", "Soft fluffy idlis paired with crispy medu vada, sambar & coconut chutney.", 90.0, "South Indian", "7.jpg"},
                        {restIds[1], "Cold Coffee", "Chilled signature coffee blended with creamy milk and vanilla ice cream.", 120.0, "Beverages", "10.jpg"},
                        {restIds[2], "Margherita Classica", "San Marzano tomato sauce, fior di latte mozzarella & sweet basil.", 329.0, "Italian", "margherita_pizza.png"},
                        {restIds[2], "French Fries", "Crispy golden salted potato fries served with herbed dip.", 100.0, "Snacks", "9.jpg"},
                        {restIds[3], "Tokyo Shoyu Ramen Bowl", "Rich slow-simmered broth, springy noodles, nori & soft-boiled egg.", 359.0, "Chinese", "ramen_bowl.png"},
                        {restIds[4], "Chicken Burger", "Juicy grilled chicken patty burger layered with cheddar & house sauce.", 180.0, "Snacks", "8.jpg"},
                        {restIds[4], "Warm Saffron Gulab Jamun", "Cardamom-infused milk dumplings soaked in rose sugar syrup.", 129.0, "Desserts", "gulab_jamun.png"},
                        {restIds[5], "Farmhouse Artisan Pizza", "Loaded wood-fired crust topped with mozzarella, peppers & mushrooms.", 399.0, "Italian", "pizza.jpg"}
                    };
                    String insertMenu = "INSERT INTO menu (restaurant_id, item_name, description, price, is_available, category, image_path) VALUES (?, ?, ?, ?, true, ?, ?)";
                    String insertMenuItems = "INSERT INTO menu_items (restaurant_id, item_name, description, price, is_available, category, image, image_path) VALUES (?, ?, ?, ?, true, ?, ?, ?)";
                    try (PreparedStatement psM = con.prepareStatement(insertMenu);
                         PreparedStatement psMi = con.prepareStatement(insertMenuItems)) {
                        for (Object[] m : menus) {
                            psM.setInt(1, (Integer) m[0]);
                            psM.setString(2, (String) m[1]);
                            psM.setString(3, (String) m[2]);
                            psM.setDouble(4, (Double) m[3]);
                            psM.setString(5, (String) m[4]);
                            psM.setString(6, (String) m[5]);
                            psM.executeUpdate();

                            psMi.setInt(1, (Integer) m[0]);
                            psMi.setString(2, (String) m[1]);
                            psMi.setString(3, (String) m[2]);
                            psMi.setDouble(4, (Double) m[3]);
                            psMi.setString(5, (String) m[4]);
                            psMi.setString(6, (String) m[5]);
                            psMi.setString(7, (String) m[5]);
                            psMi.executeUpdate();
                        }
                    }
                }
            }

            fixMismatchedFoodImages(con);

            int couponCount = 0;
            try (ResultSet rsC = st.executeQuery("SELECT COUNT(*) FROM coupons")) {
                if (rsC.next()) {
                    couponCount = rsC.getInt(1);
                }
            }
            if (couponCount == 0) {
                st.executeUpdate("INSERT INTO coupons (coupon_code, discount_percentage, expiry_date, minimum_order_amount, is_active) VALUES ('SAVE20', 20.0, '2028-12-31', 299.0, true)");
                st.executeUpdate("INSERT INTO coupons (coupon_code, discount_percentage, expiry_date, minimum_order_amount, is_active) VALUES ('BITESPEED150', 15.0, '2028-12-31', 499.0, true)");
            }

            int agentCount = 0;
            try (ResultSet rsA = st.executeQuery("SELECT COUNT(*) FROM delivery_agents")) {
                if (rsA.next()) {
                    agentCount = rsA.getInt(1);
                }
            }
            if (agentCount == 0) {
                st.executeUpdate("INSERT INTO delivery_agents (full_name, phone, email, vehicle_number, vehicle_type, status) VALUES ('Vikram Drone Alpha', '+91 9876543210', 'courier@bitespeed.in', 'BS-01', 'Quantum Drone', 'AVAILABLE')");
            }
        } catch (SQLException ex) {
            System.err.println("Starter data seed warning: " + ex.getMessage());
        }
    }

    /**
     * Ensures stored menu image paths match dish names on existing databases.
     */
    private static void fixMismatchedFoodImages(Connection con) {
        try (Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT menu_id, item_name, image_path FROM menu");
             PreparedStatement psMenu = con.prepareStatement("UPDATE menu SET image_path=? WHERE menu_id=?");
             PreparedStatement psItems = con.prepareStatement("UPDATE menu_items SET image=?, image_path=? WHERE menu_id=?")) {
            while (rs.next()) {
                int id = rs.getInt("menu_id");
                String name = rs.getString("item_name");
                String curImg = rs.getString("image_path");
                String matched = ImageResolver.matchFoodFilename(name);
                if (matched != null) {
                    String lower = curImg == null ? "" : curImg.trim().toLowerCase();
                    if (!lower.startsWith("http://") && !lower.startsWith("https://") && !lower.startsWith("data:")
                            && !lower.equals(matched)) {
                        psMenu.setString(1, matched);
                        psMenu.setInt(2, id);
                        psMenu.addBatch();

                        psItems.setString(1, matched);
                        psItems.setString(2, matched);
                        psItems.setInt(3, id);
                        psItems.addBatch();
                    }
                }
            }
            psMenu.executeBatch();
            psItems.executeBatch();
        } catch (SQLException ex) {
            System.err.println("Food image sync warning: " + ex.getMessage());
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
