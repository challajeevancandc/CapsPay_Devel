package com.capspay.utils;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Comprehensive unit tests for {@link AsciiNameSanitizer}.
 *
 * <p>Tests cover:</p>
 * <ul>
 *   <li>Latin American names with diacritics</li>
 *   <li>Names with apostrophes and hyphens</li>
 *   <li>Idempotency verification</li>
 *   <li>Security validation (malicious patterns)</li>
 *   <li>Edge cases (null, empty, whitespace)</li>
 *   <li>Middle initial extraction</li>
 *   <li>Unicode detection</li>
 * </ul>
 *
 * @author CAPS Security Team
 * @see AsciiNameSanitizer
 * @see <a href="https://jira.company.com/browse/CPY-4036">CPY-4036</a>
 * @since 2.0.24
 */
@DisplayName("AsciiNameSanitizer Tests")
class AsciiNameSanitizerTest {

    // ==================== Latin American Names ====================

    @Test
    @DisplayName("Should sanitize common Latin American names with diacritics")
    void testLatinAmericanNames() {
        // Spanish names
        assertEquals("Jose", AsciiNameSanitizer.sanitizeName("José"));
        assertEquals("Maria", AsciiNameSanitizer.sanitizeName("María"));
        assertEquals("Raul", AsciiNameSanitizer.sanitizeName("Raúl"));
        assertEquals("Jesus", AsciiNameSanitizer.sanitizeName("Jesús"));
        assertEquals("Angel", AsciiNameSanitizer.sanitizeName("Ángel"));

        // Double names (common in Latin America)
        assertEquals("Maria Jose", AsciiNameSanitizer.sanitizeName("María José"));
        assertEquals("Juan Carlos", AsciiNameSanitizer.sanitizeName("Juan Carlos"));
        assertEquals("Ana Sofia", AsciiNameSanitizer.sanitizeName("Ana Sofía"));

        // Names with tilde ñ
        assertEquals("Nino", AsciiNameSanitizer.sanitizeName("Niño"));
        assertEquals("Munoz", AsciiNameSanitizer.sanitizeName("Muñoz"));
        assertEquals("Pena", AsciiNameSanitizer.sanitizeName("Peña"));
    }

    @Test
    @DisplayName("Should sanitize Portuguese/Brazilian names")
    void testPortugueseNames() {
        assertEquals("Joao", AsciiNameSanitizer.sanitizeName("João"));
        assertEquals("Sao Paulo", AsciiNameSanitizer.sanitizeName("São Paulo"));
        assertEquals("Conceicao", AsciiNameSanitizer.sanitizeName("Conceição"));
    }

    @Test
    @DisplayName("Should sanitize French names")
    void testFrenchNames() {
        assertEquals("Francois", AsciiNameSanitizer.sanitizeName("François"));
        assertEquals("Rene", AsciiNameSanitizer.sanitizeName("René"));
        assertEquals("Chloe", AsciiNameSanitizer.sanitizeName("Chloé"));
        assertEquals("Helene", AsciiNameSanitizer.sanitizeName("Hélène"));
    }

    @Test
    @DisplayName("Should sanitize German names")
    void testGermanNames() {
        assertEquals("Muller", AsciiNameSanitizer.sanitizeName("Müller"));
        assertEquals("Grossmann", AsciiNameSanitizer.sanitizeName("Großmann"));
        assertEquals("Schroder", AsciiNameSanitizer.sanitizeName("Schröder"));
    }

    @Test
    @DisplayName("Should sanitize Nordic/Slavic names")
    void testNordicAndSlavicNames() {
        assertEquals("Lukasz", AsciiNameSanitizer.sanitizeName("Łukasz"));
        assertEquals("Olga", AsciiNameSanitizer.sanitizeName("Øłga"));
        assertEquals("Bjork", AsciiNameSanitizer.sanitizeName("Björk"));
        assertEquals("Soren", AsciiNameSanitizer.sanitizeName("Søren"));
    }

    // ==================== Names with Apostrophes ====================

    @Test
    @DisplayName("Should preserve apostrophes in names")
    void testApostrophes() {
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
        assertEquals("O'Brien", AsciiNameSanitizer.sanitizeName("O'Brien"));
        assertEquals("D'Angelo", AsciiNameSanitizer.sanitizeName("D'Angelo"));
        assertEquals("O'Reilly", AsciiNameSanitizer.sanitizeName("O'Reilly"));
    }

    @Test
    @DisplayName("Should convert Unicode apostrophes to ASCII")
    void testUnicodeApostrophes() {
        // Unicode right single quotation mark (U+2019)
        assertEquals("O'Brien", AsciiNameSanitizer.sanitizeName("O'Brien"));
        // Unicode left single quotation mark (U+2018)
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
    }

    // ==================== Names with Hyphens ====================

    @Test
    @DisplayName("Should preserve hyphens in names")
    void testHyphens() {
        assertEquals("Smith-Jones", AsciiNameSanitizer.sanitizeName("Smith-Jones"));
        assertEquals("Garcia-Lopez", AsciiNameSanitizer.sanitizeName("García-López"));
        assertEquals("Jean-Pierre", AsciiNameSanitizer.sanitizeName("Jean-Pierre"));
    }

    @Test
    @DisplayName("Should convert Unicode dashes to ASCII hyphens")
    void testUnicodeDashes() {
        // Em dash (U+2014)
        assertEquals("Smith-Jones", AsciiNameSanitizer.sanitizeName("Smith—Jones"));
        // En dash (U+2013)
        assertEquals("Garcia-Lopez", AsciiNameSanitizer.sanitizeName("García–López"));
    }

    // ==================== Idempotency ====================

    @Test
    @DisplayName("Should be idempotent - repeated sanitization produces same result")
    void testIdempotency() {
        String[] names = {
            "José María",
            "O'Brien",
            "François",
            "Müller",
            "Smith-Jones"
        };

        for (String name : names) {
            String sanitized1 = AsciiNameSanitizer.sanitizeName(name);
            String sanitized2 = AsciiNameSanitizer.sanitizeName(sanitized1);
            String sanitized3 = AsciiNameSanitizer.sanitizeName(sanitized2);

            assertEquals(sanitized1, sanitized2,
                "Second sanitization should match first for: " + name);
            assertEquals(sanitized2, sanitized3,
                "Third sanitization should match second for: " + name);
        }
    }

    @Test
    @DisplayName("Should not modify already ASCII-only names")
    void testPureAsciiNames() {
        String[] names = {
            "John Smith",
            "Mary Johnson",
            "Robert Williams",
            "Jennifer Brown",
            "Michael Davis"
        };

        for (String name : names) {
            assertEquals(name, AsciiNameSanitizer.sanitizeName(name),
                "ASCII-only name should not be modified: " + name);
        }
    }

    // ==================== Security - Malicious Patterns ====================

    @Test
    @DisplayName("Should reject names with angle brackets (HTML tags)")
    void testRejectAngleBrackets() {
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("<script>alert('xss')</script>"));
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("John<img src=x>"));
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("<div>Smith</div>"));
    }

    @Test
    @DisplayName("Should reject names with curly braces")
    void testRejectCurlyBraces() {
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("Smith{test}"));
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("{John}"));
    }

    @Test
    @DisplayName("Should reject names with backslashes")
    void testRejectBackslashes() {
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("Smith\\Jones"));
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("\\' OR '1'='1"));
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "script",
        "onclick",
        "onerror",
        "onload",
        "javascript",
        "eval",
        "expression",
        "vbscript",
        "SCRIPT",
        "onClick",
        "JavaScript"
    })
    @DisplayName("Should reject names containing script-related keywords")
    void testRejectScriptKeywords(String keyword) {
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("John" + keyword),
            "Should reject name containing: " + keyword);
    }

    // ==================== Middle Initial ====================

    @Test
    @DisplayName("Should extract and uppercase middle initials")
    void testMiddleInitials() {
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("J"));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("j"));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("M."));
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("A."));
    }

    @Test
    @DisplayName("Should extract first letter from full middle names")
    void testMiddleNameToInitial() {
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("Marie"));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("Alexander"));
    }

    @Test
    @DisplayName("Should sanitize Unicode in middle initials")
    void testMiddleInitialUnicode() {
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("María"));
    }

    @Test
    @DisplayName("Should handle middle initial with punctuation")
    void testMiddleInitialPunctuation() {
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("J."));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("M-"));
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("A'"));
    }

    @Test
    @DisplayName("Should return empty string for invalid middle initials")
    void testInvalidMiddleInitials() {
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial(""));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("   "));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("..."));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("123"));
    }

    // ==================== Edge Cases ====================

    @Test
    @DisplayName("Should handle null input")
    void testNullInput() {
        assertNull(AsciiNameSanitizer.sanitizeName(null));
        assertNull(AsciiNameSanitizer.sanitizeMiddleInitial(null));
    }

    @Test
    @DisplayName("Should handle empty strings")
    void testEmptyString() {
        assertEquals("", AsciiNameSanitizer.sanitizeName(""));
        assertEquals("", AsciiNameSanitizer.sanitizeName("   "));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial(""));
    }

    @Test
    @DisplayName("Should normalize multiple spaces to single space")
    void testWhitespaceNormalization() {
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John    Smith"));
        assertEquals("Maria Jose", AsciiNameSanitizer.sanitizeName("Maria   Jose"));
        assertEquals("Jean Pierre", AsciiNameSanitizer.sanitizeName("Jean  Pierre"));
    }

    @Test
    @DisplayName("Should trim leading and trailing whitespace")
    void testTrimming() {
        assertEquals("John", AsciiNameSanitizer.sanitizeName("  John  "));
        assertEquals("Maria", AsciiNameSanitizer.sanitizeName("\tMaría\n"));
        assertEquals("Smith", AsciiNameSanitizer.sanitizeName(" Smith "));
    }

    @Test
    @DisplayName("Should remove numbers from names")
    void testNumberRemoval() {
        // According to spec: no numbers allowed in names
        // Note: Spaces are preserved only if they exist in the original input
        assertEquals("JohnSmith", AsciiNameSanitizer.sanitizeName("John123Smith"));
        assertEquals("Maria", AsciiNameSanitizer.sanitizeName("Maria456"));
        assertEquals("Smith", AsciiNameSanitizer.sanitizeName("99Smith"));

        // With spaces in original input
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John 123 Smith"));
        assertEquals("Maria Lopez", AsciiNameSanitizer.sanitizeName("Maria456 Lopez"));
    }

    @Test
    @DisplayName("Should remove special characters except hyphens and apostrophes")
    void testSpecialCharacterRemoval() {
        // Note: Spaces are preserved only if they exist in the original input
        assertEquals("JohnSmith", AsciiNameSanitizer.sanitizeName("John@Smith"));
        assertEquals("Maria", AsciiNameSanitizer.sanitizeName("María#"));
        assertEquals("SmithJones", AsciiNameSanitizer.sanitizeName("Smith&Jones"));
        assertEquals("Garcia", AsciiNameSanitizer.sanitizeName("García$"));

        // With spaces in original input
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John @ Smith"));
        assertEquals("Smith Jones", AsciiNameSanitizer.sanitizeName("Smith & Jones"));
    }

    @Test
    @DisplayName("Should handle names with only invalid characters")
    void testOnlyInvalidCharacters() {
        assertEquals("", AsciiNameSanitizer.sanitizeName("@#$%"));
        assertEquals("", AsciiNameSanitizer.sanitizeName("12345"));
        assertEquals("", AsciiNameSanitizer.sanitizeName("!!!"));
    }

    // ==================== Unicode Detection ====================

    @Test
    @DisplayName("Should detect non-ASCII characters")
    void testContainsNonAscii() {
        assertTrue(AsciiNameSanitizer.containsNonAscii("José"));
        assertTrue(AsciiNameSanitizer.containsNonAscii("María"));
        assertTrue(AsciiNameSanitizer.containsNonAscii("Müller"));
        assertTrue(AsciiNameSanitizer.containsNonAscii("Łukasz"));

        assertFalse(AsciiNameSanitizer.containsNonAscii("John"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("Smith"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("O'Brien"));
    }

    @Test
    @DisplayName("Should not flag ASCII-only content as Unicode")
    void testNoFalsePositivesForAscii() {
        assertFalse(AsciiNameSanitizer.containsNonAscii(null));
        assertFalse(AsciiNameSanitizer.containsNonAscii(""));
        assertFalse(AsciiNameSanitizer.containsNonAscii("ABC123"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("Test-Name"));
    }

    // ==================== Complex Real-World Cases ====================

    @Test
    @DisplayName("Should handle complex real-world names")
    void testComplexRealWorldNames() {
        // Hyphenated name with accents
        assertEquals("Garcia-Lopez",
            AsciiNameSanitizer.sanitizeName("García-López"));

        // Name with apostrophe and accent
        assertEquals("D'Angelo",
            AsciiNameSanitizer.sanitizeName("D'Ángelo"));

        // Triple-barrel name
        assertEquals("Smith-Jones-Williams",
            AsciiNameSanitizer.sanitizeName("Smith-Jones-Williams"));

        // Name with multiple accents
        assertEquals("Gonzalez Rodriguez",
            AsciiNameSanitizer.sanitizeName("González Rodríguez"));
    }

    @Test
    @DisplayName("Should handle names with mixed Unicode and ASCII")
    void testMixedUnicodeAscii() {
        assertEquals("Maria Smith",
            AsciiNameSanitizer.sanitizeName("María Smith"));
        assertEquals("John Gonzalez",
            AsciiNameSanitizer.sanitizeName("John González"));
    }

    @Test
    @DisplayName("Should handle suffixes properly (Jr, Sr, etc)")
    void testSuffixes() {
        // Note: No periods or commas allowed per spec
        assertEquals("Smith Jr", AsciiNameSanitizer.sanitizeName("Smith Jr"));
        assertEquals("Jones Sr", AsciiNameSanitizer.sanitizeName("Jones Sr"));
        assertEquals("Williams III", AsciiNameSanitizer.sanitizeName("Williams III"));
    }

    // ==================== Performance/Stress Tests ====================

    @Test
    @DisplayName("Should handle very long names")
    void testVeryLongNames() {
        StringBuilder longName = new StringBuilder();
        for (int i = 0; i < 50; i++) {
            longName.append("María");
        }
        String sanitized = AsciiNameSanitizer.sanitizeName(longName.toString());

        assertNotNull(sanitized);
        assertFalse(AsciiNameSanitizer.containsNonAscii(sanitized));
        assertTrue(sanitized.contains("Maria"));
    }

    @Test
    @DisplayName("Should handle names with every type of diacritic")
    void testAllDiacritics() {
        // Acute accents
        assertEquals("aeiouAEIOU",
            AsciiNameSanitizer.sanitizeName("áéíóúÁÉÍÓÚ"));

        // Grave accents
        assertEquals("aeiouAEIOU",
            AsciiNameSanitizer.sanitizeName("àèìòùÀÈÌÒÙ"));

        // Circumflex
        assertEquals("aeiouAEIOU",
            AsciiNameSanitizer.sanitizeName("âêîôûÂÊÎÔÛ"));

        // Tilde
        assertEquals("anAN",
            AsciiNameSanitizer.sanitizeName("ãñÃÑ"));

        // Umlaut
        assertEquals("aeiouAEIOU",
            AsciiNameSanitizer.sanitizeName("äëïöüÄËÏÖÜ"));
    }
}

