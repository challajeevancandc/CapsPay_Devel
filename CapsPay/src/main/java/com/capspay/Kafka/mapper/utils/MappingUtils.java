package com.capspay.Kafka.mapper.utils;

public class MappingUtils {

    private MappingUtils() {}

    public static String safeString(String value) {
        return value != null ? value : "";
    }

    public static Integer safeInteger(Integer value) {
        return value != null ? value : 0;
    }

    public static Long safeLong(Long value) {
        return value != null ? value : 0;
    }

    public static String maskSsn(String ssn) {
        if (ssn == null || ssn.length() < 4) {
            return "";
        }
        return "***-**-" + ssn.substring(ssn.length() - 4);
    }

    public static String trim(String value) {
        return value != null ? value.trim() : "";
    }

    public static String safeTrim(String value) {
        return value != null ? value.trim() : "";
    }
}
