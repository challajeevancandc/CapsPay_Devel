package com.capspay.utils;

public class LongUtils {

    private LongUtils() {
        // Prevent instantiation
    }

    public static Long parseLong(String value) {
        if (value == null || value.isEmpty()) {
            return null;
        }
        try {
            return Long.parseLong(value);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public static boolean isNull(Long value) {
        return value == null;
    }

    public static boolean isNotNull(Long value) {
        return value != null;
    }

    public static boolean isNullOrZero(Long value) {
        return value == null || value == 0L;
    }

    public static boolean isNullOrNegative(Long value) {
        return value == null || value < 0L;
    }

    public static boolean isNullOrNonPositive(Long value) {
        return value == null || value <= 0L;
    }

    public static boolean isPositive(Long value) {
        return value != null && value > 0L;
    }

    public static boolean isZero(Long value) {
        return value != null && value == 0L;
    }

    public static boolean isNonZero(Long value) {
        return value != null && value != 0L;
    }

    public static boolean isNegative(Long value) {
        return value != null && value < 0L;
    }

    public static boolean isNonNegative(Long value) {
        return value != null && value >= 0L;
    }
}
