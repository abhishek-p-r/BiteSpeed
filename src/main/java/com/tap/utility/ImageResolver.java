package com.tap.utility;

import java.util.Locale;

/**
 * Resolves accurate image filenames for food items and restaurants based on their names.
 */
public class ImageResolver {

    private static String extractFilename(String rawImg) {
        if (rawImg == null) {
            return "";
        }
        String trimmed = rawImg.trim();
        if (trimmed.isEmpty()) {
            return "";
        }
        String lower = trimmed.toLowerCase(Locale.ROOT);
        if (lower.startsWith("http://") || lower.startsWith("https://") || lower.startsWith("data:")) {
            return trimmed;
        }
        if (trimmed.startsWith("../images/")) {
            return trimmed.substring(10);
        }
        if (trimmed.startsWith("/images/")) {
            return trimmed.substring(8);
        }
        if (trimmed.startsWith("images/") || trimmed.startsWith("images\\")) {
            return trimmed.substring(7);
        }
        if (trimmed.startsWith("/")) {
            return trimmed.substring(1);
        }
        return trimmed;
    }

    public static String matchFoodFilename(String itemName) {
        if (itemName == null) {
            return null;
        }
        String n = itemName.toLowerCase(Locale.ROOT);

        if (n.contains("thatte") || n.contains("idli") || n.contains("idle") || n.contains("vada")) {
            return "7.jpg";
        }
        if (n.contains("dosa") || n.contains("uttapam")) {
            return "6.jpg";
        }
        if (n.contains("coffee") || n.contains("latte") || n.contains("cappuccino") || n.contains("shake")) {
            return "10.jpg";
        }
        if (n.contains("fries") || n.contains("french")) {
            return "9.jpg";
        }
        if (n.contains("bacon") || n.contains("smokehouse") || n.contains("cheeseburger")) {
            return "bacon_cheeseburger.png";
        }
        if (n.contains("burger")) {
            return "8.jpg";
        }
        if (n.contains("mutton") && n.contains("biryani")) {
            return "2.jpg";
        }
        if (n.contains("veg") && n.contains("biryani")) {
            return "3.png";
        }
        if (n.contains("biryani") || n.contains("pulao")) {
            return "1.jpg";
        }
        if (n.contains("paneer tikka")) {
            return "paneer_tikka.png";
        }
        if (n.contains("paneer")) {
            return "4.jpg";
        }
        if (n.contains("butter chicken") || n.contains("chicken curry") || n.contains("chicken masala")) {
            return "5.jpg";
        }
        if (n.contains("margherita")) {
            return "margherita_pizza.png";
        }
        if (n.contains("pizza")) {
            return "pizza.jpg";
        }
        if (n.contains("ramen") || n.contains("noodle") || n.contains("hakka") || n.contains("chowmein") || n.contains("wok")) {
            return "ramen_bowl.png";
        }
        if (n.contains("pasta") || n.contains("spaghetti") || n.contains("carbonara") || n.contains("alfredo")) {
            return "spaghetti_carbonara.png";
        }
        if (n.contains("sushi")) {
            return "sushi_platter.png";
        }
        if (n.contains("salad") || n.contains("avocado") || n.contains("healthy")) {
            return "avocado_salad.png";
        }
        if (n.contains("gulab") || n.contains("jamun") || n.contains("dessert")) {
            return "gulab_jamun.png";
        }
        if (n.contains("thali") || n.contains("meal")) {
            return "indian_thali.png";
        }
        return null;
    }

    public static String resolveFoodImageUrl(String contextPath, String itemName, String rawImg) {
        String extracted = extractFilename(rawImg);
        String lower = extracted.toLowerCase(Locale.ROOT);
        if (lower.startsWith("http://") || lower.startsWith("https://") || lower.startsWith("data:")) {
            return extracted;
        }

        String matched = matchFoodFilename(itemName);
        if (matched != null) {
            boolean isGenericOrNumbered = extracted.isEmpty()
                    || lower.equals("food1.jpg")
                    || lower.equals("default.jpg")
                    || lower.matches("^(1|2|3|4|5|6|7|8|9|10)\\.(jpg|png|jpeg)$");
            if (isGenericOrNumbered || !lower.equals(matched)) {
                extracted = matched;
            }
        } else if (extracted.isEmpty() || lower.equals("food1.jpg")) {
            extracted = "indian_thali.png";
        }
        return contextPath + "/images/" + extracted;
    }

    public static String resolveRestaurantImageUrl(String contextPath, String restaurantName, String rawImg) {
        String extracted = extractFilename(rawImg);
        String lower = extracted.toLowerCase(Locale.ROOT);
        if (lower.startsWith("http://") || lower.startsWith("https://") || lower.startsWith("data:")) {
            return extracted;
        }

        String rLower = restaurantName == null ? "" : restaurantName.toLowerCase(Locale.ROOT);
        String matched = null;
        if (rLower.contains("empire")) {
            matched = "empire.png";
        } else if (rLower.contains("udupi")) {
            matched = "udupi.png";
        } else if (rLower.contains("pizza hub")) {
            matched = "pizzahub.png";
        } else if (rLower.contains("chinese") || rLower.contains("wok")) {
            matched = "chinesewok.png";
        } else if (rLower.contains("bbq")) {
            matched = "bbqnation.png";
        } else if (rLower.contains("domino")) {
            matched = "dominos.jpg";
        }

        if (matched != null && (extracted.isEmpty() || lower.equals("res.jpeg") || lower.equals("restaurant1.jpg"))) {
            extracted = matched;
        } else if (extracted.isEmpty() || lower.equals("res.jpeg")) {
            extracted = matched != null ? matched : "restaurant1.jpg";
        }
        return contextPath + "/images/" + extracted;
    }
}
