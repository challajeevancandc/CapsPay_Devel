package com.capspay.utils;

public class BooleanUtils {

    public static boolean toBoolean(Integer value) {
        return value != null && value.equals(1);
    }
}
