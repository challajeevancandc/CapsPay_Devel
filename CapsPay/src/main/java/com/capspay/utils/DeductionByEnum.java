package com.capspay.utils;

public enum DeductionByEnum {

    FLAT_RATE("FLAT_RATE"),

    PERCENTAGE("PERCENTAGE");

    private String value;

    DeductionByEnum(String value) {
        this.value = value;
    }

    public static DeductionByEnum fromValue(String value) {
        for (DeductionByEnum b : DeductionByEnum.values()) {
            if (b.value.equals(value)) {
                return b;
            }
        }
        throw new IllegalArgumentException("Unexpected value '" + value + "'");
    }

    public String getValue() {
        return value;
    }

    @Override
    public String toString() {
        return String.valueOf(value);
    }
}