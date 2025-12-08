package com.capspay.utils;

import org.apache.commons.validator.routines.EmailValidator;

public class EmailValidatorUtil {

    /**
     * Validates if the provided email address is in a valid format using Apache Commons Validator.
     *
     * @param email the email address to validate
     * @return true if valid, false otherwise
     */
    public static boolean isValidEmail(String email) {
        if (email == null || email.trim().isEmpty()) {
            return false;
        }

        // Use the RFC-compliant validator, allows local domains as option if needed
        EmailValidator validator = EmailValidator.getInstance();
        return validator.isValid(email.trim());
    }

}
