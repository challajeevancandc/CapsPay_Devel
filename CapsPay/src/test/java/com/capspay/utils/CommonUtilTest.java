package com.capspay.utils;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import static org.assertj.core.api.Assertions.assertThat;

public class CommonUtilTest {

    @ParameterizedTest
    @ValueSource(strings = {"null", "NULL", "Null", "  null  ", "  NULL  "})
    void emptyIfNullOrLiteralNull_literalNull_returnsEmptyString(String input) {
        assertThat(CommonUtil.emptyIfNullOrLiteralNull(input)).isEqualTo("");
    }

    @ParameterizedTest
    @ValueSource(strings = {"", " ", "validString", "123", "nullValue"})
    void emptyIfNullOrLiteralNull_nonNullValues_returnsTrimmedValue(String input) {
        assertThat(CommonUtil.emptyIfNullOrLiteralNull(input)).isEqualTo(input.trim());
    }

    @Test
    void emptyIfNullOrLiteralNull_nullInput_returnsEmptyString() {
        assertThat(CommonUtil.emptyIfNullOrLiteralNull(null)).isEqualTo("");
    }
}
