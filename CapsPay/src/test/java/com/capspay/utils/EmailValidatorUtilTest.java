package com.capspay.utils;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import static org.assertj.core.api.Assertions.assertThat;

class EmailValidatorUtilTest {

    @ParameterizedTest
    @ValueSource(strings = {
            "",
            " ",
            "plainaddress",
            "@missingusername.com",
            "username@.com",
            "username@com",
            "username@.com.",
            "username@domain..com",
            "username@domain,com",
            "username@domain@domain.com",
            ".username@yahoo.com",
            "username@yahoo.com.",
            "username@yahoo..com",
            "username@-yahoo.com",
            "username@domain.com (Joe Smith)",
            "username@domain",
            "username@.",
            "username@",
            "username@domain..com",
            "username@.domain.com",
            "username@domain.com."
    })
    void testIsValidEmail_invalidEmail(String email) {
        assertThat(EmailValidatorUtil.isValidEmail(email)).isFalse();
    }

    @ParameterizedTest
    @ValueSource(strings = {
            "simple@example.com",
            "user.name+tag+sorting@example.com",
            "user_name@example.co.uk",
            "\"user@name\"@example.com",
            "user%example.com@example.org",
            "customer/department=shipping@example.com"
    })
    void testIsValidEmail_validEmail(String email) {
        assertThat(EmailValidatorUtil.isValidEmail(email)).isTrue();
    }


}