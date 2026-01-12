package com.capspay.utils;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.text.Normalizer;
import java.util.regex.Pattern;

public final class AsciiNameSanitizer {

    private static final Logger logger = LoggerFactory.getLogger(AsciiNameSanitizer.class);

    // Regex patterns
    private static final Pattern DIACRITICS = Pattern.compile("\\p{M}+");
    private static final Pattern NON_ASCII = Pattern.compile("[^\\x00-\\x7F]");
    private static final Pattern MULTI_WS = Pattern.compile("\\s+");

    // Malicious pattern detection
    private static final Pattern MALICIOUS_CHARS = Pattern.compile("[<>{}\\\\]");
    private static final Pattern SCRIPT_KEYWORDS = Pattern.compile(
        "(?i)(script|onclick|onerror|onload|javascript|eval|expression|vbscript)",
        Pattern.CASE_INSENSITIVE
    );

    // More restrictive character set for names (no numbers, commas, or periods in base names)
    // Allows: letters, spaces, hyphens, apostrophes only
    private static final Pattern ALLOWED_NAME_CHARS = Pattern.compile("[A-Za-z \\-']");

    private AsciiNameSanitizer() {
        // utility class - prevent instantiation
    }

    public static String sanitizeName(String input) {
        if (input == null) {
            return null;
        }

        String s = input.trim();
        if (s.isEmpty()) {
            return s;
        }

        // Security: Validate against malicious patterns first
        validateNotMalicious(s, "name");

        // Log if Unicode detected (using safe escaping for logs only)
        if (containsNonAscii(s)) {
            if (logger.isDebugEnabled()) {
                // Use custom escaping ONLY for logging to prevent log injection
                String safeOriginal = escapeJavaForLogging(s);
                logger.debug("Sanitizing name with Unicode characters. Original (escaped): {}", safeOriginal);
            }
        }

        // Perform sanitization
        s = replaceUnicodePunctuation(s);
        s = mapSpecialLetters(s);

        // Normalize and strip diacritics
        s = Normalizer.normalize(s, Normalizer.Form.NFKD);
        s = DIACRITICS.matcher(s).replaceAll("");

        // Remove any remaining non-ASCII
        s = NON_ASCII.matcher(s).replaceAll("");

        // More restrictive: Allow only letters, spaces, hyphens, and apostrophes
        // NO numbers, periods, or commas
        s = s.replaceAll("[^A-Za-z \\-']", "");

        // Normalize whitespace
        s = MULTI_WS.matcher(s).replaceAll(" ").trim();

        // Log result if transformation occurred
        if (containsNonAscii(input) && logger.isDebugEnabled()) {
            String safeSanitized = escapeJavaForLogging(s);
            logger.debug("Name sanitized. Result (escaped): {}", safeSanitized);
        }

        return s;
    }

    /**
     * Sanitizes middle initial to a single ASCII letter.
     *
     * <p>Extracts the first letter after sanitization and converts to uppercase.
     * All punctuation, spaces, and diacritics are removed.</p>
     *
     * @param input raw middle initial
     * @return uppercase ASCII letter, empty string, or null if input is null
     * @throws IllegalArgumentException if input contains malicious patterns
     */
    public static String sanitizeMiddleInitial(String input) {
        if (input == null) {
            return null;
        }

        String s = input.trim();
        if (s.isEmpty()) {
            return "";
        }

        // Security validation
        validateNotMalicious(s, "middle initial");

        // Use sanitizeName first
        s = sanitizeName(input);
        if (s == null || s.isEmpty()) {
            return "";
        }

        // Remove all punctuation and spaces
        s = s.replaceAll("[\\s.\\-']", "");

        if (s.isEmpty()) {
            return "";
        }

        // Get first character and validate it's a letter
        char c = s.charAt(0);
        if (c >= 'A' && c <= 'Z') {
            return String.valueOf(c);
        }
        if (c >= 'a' && c <= 'z') {
            return String.valueOf((char) (c - 32)); // Convert to uppercase
        }

        return "";
    }

    /**
     * Returns true if the input contains any non-ASCII characters.
     *
     * <p>Useful for conditional logging or metrics tracking.</p>
     *
     * @param input string to check
     * @return true if non-ASCII characters are present
     */
    public static boolean containsNonAscii(String input) {
        if (input == null || input.isEmpty()) {
            return false;
        }
        return NON_ASCII.matcher(input).find();
    }

    /**
     * Validates that input does not contain obviously malicious patterns.
     *
     * <p>This is a security layer to detect potential XSS, HTML injection,
     * or script injection attempts before sanitization occurs.</p>
     *
     * <h3>Rejected patterns:</h3>
     * <ul>
     *   <li>Angle brackets: &lt; &gt;</li>
     *   <li>Curly braces: { }</li>
     *   <li>Backslashes: \</li>
     *   <li>Script-related keywords: script, onclick, onerror, onload, javascript, eval, etc.</li>
     * </ul>
     *
     * @param input string to validate
     * @param fieldName name of field being validated (for error message)
     * @throws IllegalArgumentException if malicious patterns are detected
     */
    private static void validateNotMalicious(String input, String fieldName) {
        if (input == null || input.isEmpty()) {
            return;
        }

        // Check for dangerous characters
        if (MALICIOUS_CHARS.matcher(input).find()) {
            logger.warn("Rejected {} with malicious characters: {}",
                fieldName,
                escapeJavaForLogging(input.substring(0, Math.min(50, input.length()))));
            throw new IllegalArgumentException(
                "Invalid " + fieldName + ": contains prohibited characters (<>{}\\\\)"
            );
        }

        // Check for script keywords
        if (SCRIPT_KEYWORDS.matcher(input).find()) {
            logger.warn("Rejected {} with script-related keywords: {}",
                fieldName,
                escapeJavaForLogging(input.substring(0, Math.min(50, input.length()))));
            throw new IllegalArgumentException(
                "Invalid " + fieldName + ": contains prohibited script-related content"
            );
        }
    }

    // ---------------- Private Helper Methods ----------------

    /**
     * Replaces Unicode punctuation with ASCII equivalents.
     *
     * <p>Handles various Unicode quotation marks, dashes, and spaces.</p>
     */
    private static String replaceUnicodePunctuation(String s) {
        return s
            // Apostrophes / quotes
            .replace('\u2018', '\'')  // Left single quotation mark
            .replace('\u2019', '\'')  // Right single quotation mark
            .replace('\u201B', '\'')  // Single high-reversed-9 quotation mark
            .replace('\u2032', '\'')  // Prime
            .replace('\u201C', '"')   // Left double quotation mark
            .replace('\u201D', '"')   // Right double quotation mark
            .replace('\u201F', '"')   // Double high-reversed-9 quotation mark
            // Dashes
            .replace('\u2010', '-')   // Hyphen
            .replace('\u2011', '-')   // Non-breaking hyphen
            .replace('\u2012', '-')   // Figure dash
            .replace('\u2013', '-')   // En dash
            .replace('\u2014', '-')   // Em dash
            .replace('\u2212', '-')   // Minus sign
            // Spaces
            .replace('\u00A0', ' ');  // Non-breaking space
    }

    /**
     * Handles characters that do not decompose cleanly via NFKD.
     *
     * <p>Covers common European and Latin American letters that require
     * explicit mapping to ASCII equivalents.</p>
     *
     * <p>Extend conservatively as real-world cases appear.</p>
     */
    private static String mapSpecialLetters(String s) {
        return s
            // German
            .replace("ß", "ss")
            .replace("ẞ", "SS")
            // Nordic / Slavic
            .replace("Ø", "O")
            .replace("ø", "o")
            .replace("Ł", "L")
            .replace("ł", "l")
            .replace("Đ", "D")
            .replace("đ", "d")
            .replace("Þ", "Th")
            .replace("þ", "th")
            // Ligatures
            .replace("Æ", "AE")
            .replace("æ", "ae")
            .replace("Œ", "OE")
            .replace("œ", "oe");
    }

    /**
     * Escapes Java strings for safe logging (replacement for deprecated StringEscapeUtils).
     *
     * <p>This method prevents log injection attacks by escaping special characters.
     * It is intended ONLY for logging purposes, never for data storage.</p>
     *
     * <p>Escapes the following:</p>
     * <ul>
     *   <li>Newlines (\n, \r)</li>
     *   <li>Tabs (\t)</li>
     *   <li>Backslashes (\\)</li>
     *   <li>Quotes (\")</li>
     *   <li>Non-printable characters</li>
     * </ul>
     *
     * @param str string to escape for logging
     * @return escaped string safe for log output
     */
    private static String escapeJavaForLogging(String str) {
        if (str == null) {
            return null;
        }

        StringBuilder sb = new StringBuilder(str.length() + 20);

        for (int i = 0; i < str.length(); i++) {
            char c = str.charAt(i);

            // Escape special characters for log safety
            switch (c) {
                case '\n':
                    sb.append("\\n");
                    break;
                case '\r':
                    sb.append("\\r");
                    break;
                case '\t':
                    sb.append("\\t");
                    break;
                case '\\':
                    sb.append("\\\\");
                    break;
                case '"':
                    sb.append("\\\"");
                    break;
                case '\b':
                    sb.append("\\b");
                    break;
                case '\f':
                    sb.append("\\f");
                    break;
                default:
                    // Escape non-printable ASCII characters
                    if (c < 32 || c > 126) {
                        sb.append("\\u");
                        String hex = Integer.toHexString(c);
                        // Pad with zeros to make it 4 digits
                        for (int j = hex.length(); j < 4; j++) {
                            sb.append('0');
                        }
                        sb.append(hex);
                    } else {
                        sb.append(c);
                    }
                    break;
            }
        }

        return sb.toString();
    }
}

