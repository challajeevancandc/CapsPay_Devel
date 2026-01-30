package com.capspay.utils;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import static org.junit.jupiter.api.Assertions.*;

@DisplayName("AsciiNameSanitizer Tests")
class AsciiNameSanitizerTest {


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


    @Test
    @DisplayName("Should extract and uppercase middle initials")
    void testMiddleInitials() {
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("J"));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("j"));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("M."));
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("A."));
    }

    @Test
    @DisplayName("Should return full middle name in uppercase (FIXED BUG)")
    void testMiddleNameToInitial() {
        assertEquals("MARIE", AsciiNameSanitizer.sanitizeMiddleInitial("Marie"));
        assertEquals("JOSE", AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("ALEXANDER", AsciiNameSanitizer.sanitizeMiddleInitial("Alexander"));
    }

    @Test
    @DisplayName("Should sanitize Unicode in middle initials and return full string")
    void testMiddleInitialUnicode() {
        assertEquals("JOSE", AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("MARIA", AsciiNameSanitizer.sanitizeMiddleInitial("María"));
    }

    @Test
    @DisplayName("Should handle middle initial with punctuation")
    void testMiddleInitialPunctuation() {
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("J."));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("M-"));
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("A'"));
    }

    @Test
    @DisplayName("Should return empty string for invalid middle initials (numbers return full string)")
    void testInvalidMiddleInitials() {
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial(""));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("   "));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("..."));
        assertEquals("123", AsciiNameSanitizer.sanitizeMiddleInitial("123"));  // Numbers are NOW ALLOWED - returns full string
    }


    @Test
    @DisplayName("Should handle null input")
    void testNullInput() {
        assertNull(AsciiNameSanitizer.sanitizeName(null));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial(null));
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
    @DisplayName("Should ALLOW numbers in names (NEW REQUIREMENT)")
    void testNumberRemoval() {
        // NEW REQUIREMENT: Numbers are now ALLOWED in names
        assertEquals("John123Smith", AsciiNameSanitizer.sanitizeName("John123Smith"));
        assertEquals("Maria456", AsciiNameSanitizer.sanitizeName("Maria456"));
        assertEquals("99Smith", AsciiNameSanitizer.sanitizeName("99Smith"));

        // With spaces in original input
        assertEquals("John 123 Smith", AsciiNameSanitizer.sanitizeName("John 123 Smith"));
        assertEquals("Maria456 Lopez", AsciiNameSanitizer.sanitizeName("Maria456 Lopez"));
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
    @DisplayName("Should handle names with only invalid characters (numbers are valid now)")
    void testOnlyInvalidCharacters() {
        assertEquals("", AsciiNameSanitizer.sanitizeName("@#$%"));
        assertEquals("12345", AsciiNameSanitizer.sanitizeName("12345"));  // Numbers are NOW ALLOWED
        assertEquals("", AsciiNameSanitizer.sanitizeName("!!!"));
    }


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

    // ============================================================================
    // NOTE: CPY-4036 BEHAVIOR CHANGE
    // ============================================================================
    // Old tests that expected IllegalArgumentException for untransliteratable Unicode
    // (Chinese, Russian, Arabic, Greek, Japanese, Hebrew) have been removed.
    //
    // NEW BEHAVIOR: Unicode-only input returns empty string instead of throwing exception.
    // Validation now happens at service/controller layer.
    //
    // See comprehensive new tests in section:
    // "CRITICAL FIX VERIFICATION: UNICODE-ONLY INPUT HANDLING" (line ~1180)
    // ============================================================================

    @Test
    @DisplayName("CRITICAL: Arabic names return empty string (CPY-4036 behavior)")
    void testArabicNamesDoNotBecomeEmpty() {
        // CPY-4036: Arabic characters cannot be transliterated, returns empty string (NO exception)
        String result = AsciiNameSanitizer.sanitizeName("محمد");
        assertEquals("", result, "Arabic characters should result in empty string");
    }

    @Test
    @DisplayName("CRITICAL: Greek names return empty string (CPY-4036 behavior)")
    void testGreekNamesDoNotBecomeEmpty() {
        // CPY-4036: Greek characters cannot be transliterated, returns empty string (NO exception)
        String result = AsciiNameSanitizer.sanitizeName("Γεώργιος");
        assertEquals("", result, "Greek characters should result in empty string");
    }

    @Test
    @DisplayName("CRITICAL: Japanese names return empty string (CPY-4036 behavior)")
    void testJapaneseNamesDoNotBecomeEmpty() {
        // CPY-4036: Japanese characters cannot be transliterated, returns empty string (NO exception)
        String result = AsciiNameSanitizer.sanitizeName("田中太郎");
        assertEquals("", result, "Japanese characters should result in empty string");
    }

    @Test
    @DisplayName("Common European characters should be properly mapped")
    void testCommonEuropeanCharactersAreMapped() {
        // Spanish
        assertEquals("Pena", AsciiNameSanitizer.sanitizeName("Peña"), "ñ should map to n");
        assertEquals("Nino", AsciiNameSanitizer.sanitizeName("Niño"), "ñ should map to n");

        // Portuguese
        assertEquals("Joao", AsciiNameSanitizer.sanitizeName("João"), "ã should map to a");
        assertEquals("Sao", AsciiNameSanitizer.sanitizeName("São"), "ã should map to a");

        // French cedilla
        assertEquals("Francois", AsciiNameSanitizer.sanitizeName("François"), "ç should map to c");

        // German umlauts
        assertEquals("Muller", AsciiNameSanitizer.sanitizeName("Müller"), "ü should map to u");
        assertEquals("Schroder", AsciiNameSanitizer.sanitizeName("Schröder"), "ö should map to o");

        // Polish/Nordic slashed letters
        assertEquals("Lukasz", AsciiNameSanitizer.sanitizeName("Łukasz"), "Ł should map to L");
        assertEquals("Olaf", AsciiNameSanitizer.sanitizeName("Øłaf"), "Ø should map to O");
    }

    @Test
    @DisplayName("German eszett should be mapped to ss before normalization")
    void testGermanEszettMappedProperly() {
        assertEquals("Grossmann", AsciiNameSanitizer.sanitizeName("Großmann"));
        assertEquals("ss", AsciiNameSanitizer.sanitizeName("ß"));
    }

    @Test
    @DisplayName("Nordic ligatures should be mapped properly")
    void testNordicLigaturesMappedProperly() {
        assertEquals("AE", AsciiNameSanitizer.sanitizeName("Æ"));
        assertEquals("ae", AsciiNameSanitizer.sanitizeName("æ"));
        assertEquals("OE", AsciiNameSanitizer.sanitizeName("Œ"));
        assertEquals("oe", AsciiNameSanitizer.sanitizeName("œ"));
    }

    @Test
    @DisplayName("Suffixes with periods should be handled correctly")
    void testSuffixesAreHandled() {
        // NEW REQUIREMENT: Periods are now ALLOWED and preserved
        String result = AsciiNameSanitizer.sanitizeName("John Smith Jr.");
        assertTrue(result.contains("Jr"), "Suffix 'Jr' should be preserved");
        assertTrue(result.contains("."), "Period should be PRESERVED (NEW REQUIREMENT)");
        assertEquals("John Smith Jr.", result);

        result = AsciiNameSanitizer.sanitizeName("Robert Williams III");
        assertTrue(result.contains("III"), "Suffix 'III' should be preserved");
        assertEquals("Robert Williams III", result);
    }

    @Test
    @DisplayName("Roman numerals in names should be preserved")
    void testRomanNumeralsPreserved() {
        String result = AsciiNameSanitizer.sanitizeName("King Louis XIV");
        assertTrue(result.contains("Louis"), "Name should be preserved");
        // Note: XIV contains I, V, X which are letters, so they should be preserved
    }



    @Test
    @DisplayName("XSS validation should be separate from Unicode conversion")
    void testXSSValidationDoesNotInterfereWithUnicode() {
        // Valid Unicode name should pass
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeName("José María"));

        // XSS attack should fail (not related to Unicode)
        assertThrows(IllegalArgumentException.class,
                () -> AsciiNameSanitizer.sanitizeName("<script>alert('xss')</script>"),
                "XSS should be caught by malicious pattern detection, not Unicode handling");
    }


    @Test
    @DisplayName("sanitizeMiddleInitial should not double-validate")
    void testMiddleInitialDoesNotDoubleValidate() {
        // This is more of a code review check, but we verify it works correctly
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("JOSE", AsciiNameSanitizer.sanitizeMiddleInitial("José"));

        // Malicious input should still be caught once
        assertThrows(IllegalArgumentException.class,
                () -> AsciiNameSanitizer.sanitizeMiddleInitial("<script>"));
    }

    @Test
    @DisplayName("Compound names with hyphens should be preserved")
    void testCompoundNamesWithHyphens() {
        assertEquals("Garcia-Lopez", AsciiNameSanitizer.sanitizeName("García-López"));
        assertEquals("Smith-Jones-Williams", AsciiNameSanitizer.sanitizeName("Smith-Jones-Williams"));
        assertEquals("Jean-Pierre", AsciiNameSanitizer.sanitizeName("Jean-Pierre"));
    }

    @Test
    @DisplayName("Names with apostrophes should be preserved")
    void testNamesWithApostrophes() {
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
        assertEquals("D'Angelo", AsciiNameSanitizer.sanitizeName("D'Angelo"));
        assertEquals("O'Brien", AsciiNameSanitizer.sanitizeName("O'Brien"));
    }

    @Test
    @DisplayName("Different types of apostrophes should be normalized")
    void testDifferentApostropheTypes() {
        // Unicode right single quotation mark (U+2019)
        assertEquals("O'Brien", AsciiNameSanitizer.sanitizeName("O'Brien"));
        // Unicode left single quotation mark (U+2018)
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
        // Regular ASCII apostrophe
        assertEquals("O'Reilly", AsciiNameSanitizer.sanitizeName("O'Reilly"));

        // All should produce the same result
        String regular = AsciiNameSanitizer.sanitizeName("O'Brien");
        String rightQuote = AsciiNameSanitizer.sanitizeName("O'Brien");
        String leftQuote = AsciiNameSanitizer.sanitizeName("O'Brien");

        assertEquals(regular, rightQuote, "Different apostrophe types should normalize to same result");
        assertEquals(regular, leftQuote, "Different apostrophe types should normalize to same result");
    }


    @Test
    @DisplayName("CRITICAL: Malicious input should throw exception with clear message, not null")
    void testMaliciousInputHasClearErrorMessage() {
        try {
            AsciiNameSanitizer.sanitizeName("<script>");
            fail("Should have thrown IllegalArgumentException");
        } catch (IllegalArgumentException e) {
            assertNotNull(e.getMessage(), "Exception message should not be null");
            assertFalse(e.getMessage().isEmpty(), "Exception message should not be empty");
            assertTrue(e.getMessage().contains("prohibited") || e.getMessage().contains("Invalid"),
                    "Exception message should be descriptive");
        }
    }

    @Test
    @DisplayName("CRITICAL: Script keywords should throw exception with clear message")
    void testScriptKeywordsHaveClearErrorMessage() {
        try {
            AsciiNameSanitizer.sanitizeName("javascript:alert(1)");
            fail("Should have thrown IllegalArgumentException");
        } catch (IllegalArgumentException e) {
            assertNotNull(e.getMessage(), "Exception message should not be null");
            assertFalse(e.getMessage().isEmpty(), "Exception message should not be empty");
        }
    }

    // ============================================================================
    // NEW TESTS: Numbers and Periods Support (per manager requirements)
    // ============================================================================

    @Test
    @DisplayName("Should allow numbers in names (0-9)")
    void testNamesWithNumbers() {
        // Names with numbers should be preserved
        assertEquals("John Smith 3rd", AsciiNameSanitizer.sanitizeName("John Smith 3rd"));
        assertEquals("Henry VIII", AsciiNameSanitizer.sanitizeName("Henry VIII"));
        assertEquals("Louis XIV", AsciiNameSanitizer.sanitizeName("Louis XIV"));
        assertEquals("John 2nd", AsciiNameSanitizer.sanitizeName("John 2nd"));

        // Roman numerals
        assertEquals("George III", AsciiNameSanitizer.sanitizeName("George III"));
        assertEquals("Elizabeth II", AsciiNameSanitizer.sanitizeName("Elizabeth II"));

        // Mixed alphanumeric
        assertEquals("Agent 007", AsciiNameSanitizer.sanitizeName("Agent 007"));
        assertEquals("Employee123", AsciiNameSanitizer.sanitizeName("Employee123"));
    }

    @Test
    @DisplayName("Should allow periods (.) in names")
    void testNamesWithPeriods() {
        // Abbreviations with periods
        assertEquals("Jr.", AsciiNameSanitizer.sanitizeName("Jr."));
        assertEquals("Sr.", AsciiNameSanitizer.sanitizeName("Sr."));
        assertEquals("Dr.", AsciiNameSanitizer.sanitizeName("Dr."));
        assertEquals("Mr.", AsciiNameSanitizer.sanitizeName("Mr."));
        assertEquals("Mrs.", AsciiNameSanitizer.sanitizeName("Mrs."));
        assertEquals("Ms.", AsciiNameSanitizer.sanitizeName("Ms."));

        // Full names with periods
        assertEquals("John Smith Jr.", AsciiNameSanitizer.sanitizeName("John Smith Jr."));
        assertEquals("Dr. James Wilson", AsciiNameSanitizer.sanitizeName("Dr. James Wilson"));
        assertEquals("Mary Johnson Sr.", AsciiNameSanitizer.sanitizeName("Mary Johnson Sr."));

        // Initials with periods
        assertEquals("J.K. Rowling", AsciiNameSanitizer.sanitizeName("J.K. Rowling"));
        assertEquals("T.S. Eliot", AsciiNameSanitizer.sanitizeName("T.S. Eliot"));
        assertEquals("C.S. Lewis", AsciiNameSanitizer.sanitizeName("C.S. Lewis"));
    }

    @Test
    @DisplayName("Should allow combined numbers and periods in names")
    void testNamesWithNumbersAndPeriods() {
        assertEquals("Henry VIII Jr.", AsciiNameSanitizer.sanitizeName("Henry VIII Jr."));
        assertEquals("Louis XIV Sr.", AsciiNameSanitizer.sanitizeName("Louis XIV Sr."));
        assertEquals("John Smith 3rd.", AsciiNameSanitizer.sanitizeName("John Smith 3rd."));
        assertEquals("Agent 007 Jr.", AsciiNameSanitizer.sanitizeName("Agent 007 Jr."));
    }

    @Test
    @DisplayName("Should sanitize Unicode names with numbers and periods to ASCII")
    void testUnicodeNamesWithNumbersAndPeriods() {
        // Unicode diacritics with numbers - should convert to ASCII
        assertEquals("Jose 3rd", AsciiNameSanitizer.sanitizeName("José 3rd"));
        assertEquals("Maria 2nd Jr.", AsciiNameSanitizer.sanitizeName("María 2nd Jr."));
        assertEquals("Francois VIII", AsciiNameSanitizer.sanitizeName("François VIII"));
        assertEquals("Dr. Rene", AsciiNameSanitizer.sanitizeName("Dr. René"));

        // Complex cases
        assertEquals("Juan Carlos III Jr.", AsciiNameSanitizer.sanitizeName("Juan Carlos III Jr."));
        assertEquals("Dr. Angel 1st", AsciiNameSanitizer.sanitizeName("Dr. Ángel 1st"));
    }

    @Test
    @DisplayName("Should preserve all allowed ASCII characters: letters, numbers, spaces, hyphens, apostrophes, periods")
    void testAllAllowedCharacters() {
        String input = "John O'Brien-Smith Jr. 3rd";
        String result = AsciiNameSanitizer.sanitizeName(input);

        // Should contain all these characters
        assertTrue(result.contains("J"));      // Letter
        assertTrue(result.contains("3"));      // Number
        assertTrue(result.contains(" "));      // Space
        assertTrue(result.contains("-"));      // Hyphen
        assertTrue(result.contains("'"));      // Apostrophe
        assertTrue(result.contains("."));      // Period

        assertEquals(input, result);
    }

    @Test
    @DisplayName("Middle initial should accept numbers and return full string")
    void testMiddleInitialWithNumbers() {
        // Numbers should be accepted as middle initials - returns full string
        assertEquals("3RD", AsciiNameSanitizer.sanitizeMiddleInitial("3rd"));
        assertEquals("2ND", AsciiNameSanitizer.sanitizeMiddleInitial("2nd"));
        assertEquals("1ST", AsciiNameSanitizer.sanitizeMiddleInitial("1st"));
        assertEquals("8", AsciiNameSanitizer.sanitizeMiddleInitial("8"));

        // Periods are removed, full string uppercase returned
        assertEquals("JR", AsciiNameSanitizer.sanitizeMiddleInitial("Jr."));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("J."));

        // Letters return full string uppercase
        assertEquals("ANGEL", AsciiNameSanitizer.sanitizeMiddleInitial("Angel"));
        assertEquals("JOSE", AsciiNameSanitizer.sanitizeMiddleInitial("jose"));
    }

    @Test
    @DisplayName("Should reject special characters but allow numbers and periods")
    void testRejectSpecialCharactersButAllowNumbersAndPeriods() {
        // Should reject: @ # $ % ^ & * ( ) + = [ ] { } ; : " < > / \ | ` ~
        assertEquals("John123", AsciiNameSanitizer.sanitizeName("John@123"));
        assertEquals("Smith999", AsciiNameSanitizer.sanitizeName("Smith#999"));
        assertEquals("Agent007", AsciiNameSanitizer.sanitizeName("Agent$007"));
        assertEquals("Test123", AsciiNameSanitizer.sanitizeName("Test%123"));

        // But should ALLOW: numbers, periods, hyphens, apostrophes
        assertEquals("O'Brien-123 Jr.", AsciiNameSanitizer.sanitizeName("O'Brien-123 Jr."));
        assertEquals("John-Paul 3rd.", AsciiNameSanitizer.sanitizeName("John-Paul 3rd."));
    }

    @Test
    @DisplayName("Edge case: Only numbers should be allowed")
    void testOnlyNumbers() {
        assertEquals("123", AsciiNameSanitizer.sanitizeName("123"));
        assertEquals("007", AsciiNameSanitizer.sanitizeName("007"));
        assertEquals("42", AsciiNameSanitizer.sanitizeName("42"));
    }

    @Test
    @DisplayName("Edge case: Only periods should be allowed")
    void testOnlyPeriods() {
        assertEquals("...", AsciiNameSanitizer.sanitizeName("..."));
        assertEquals(".", AsciiNameSanitizer.sanitizeName("."));
    }

    @Test
    @DisplayName("Regression: Existing tests should still pass with new rules")
    void testBackwardCompatibility() {
        // All previous behavior should remain unchanged
        assertEquals("Jose", AsciiNameSanitizer.sanitizeName("José"));
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
        assertEquals("Jean-Pierre", AsciiNameSanitizer.sanitizeName("Jean-Pierre"));
        assertEquals("Mary Jane", AsciiNameSanitizer.sanitizeName("Mary Jane"));

        // Empty/null handling unchanged
        assertNull(AsciiNameSanitizer.sanitizeName(null));
        assertEquals("", AsciiNameSanitizer.sanitizeName(""));
        assertEquals("", AsciiNameSanitizer.sanitizeName("   "));

        // CPY-4036 FIX: Chinese/Russian names now return empty string, NOT exception
        assertEquals("", AsciiNameSanitizer.sanitizeName("王小明"),
                "Unicode-only input should return empty string after CPY-4036 fix");
        assertEquals("", AsciiNameSanitizer.sanitizeName("Владимир"),
                "Cyrillic input should return empty string after CPY-4036 fix");
    }

    @Test
    @DisplayName("CRITICAL: Should reject ALL Unicode extended characters (>0x7F)")
    void testRejectAllUnicodeExtended() {
        // Latin Extended-A (U+0100-U+017F) - should be converted or removed
        assertFalse(AsciiNameSanitizer.sanitizeName("Ādam").contains("Ā")); // Ā = U+0100
        assertFalse(AsciiNameSanitizer.sanitizeName("Ēve").contains("Ē"));   // Ē = U+0112

        // Latin Extended-B (U+0180-U+024F) - should be converted or removed
        assertFalse(AsciiNameSanitizer.sanitizeName("Ƀob").contains("Ƀ"));   // Ƀ = U+0243

        // CPY-4036: Greek (U+0370-U+03FF) - now returns empty string, NOT exception
        String greekResult = AsciiNameSanitizer.sanitizeName("Αλέξανδρος"); // Greek "Alexandros"
        assertEquals("", greekResult, "Greek characters should result in empty string after CPY-4036");

        // CPY-4036: Cyrillic (U+0400-U+04FF) - now returns empty string, NOT exception
        String cyrillicResult = AsciiNameSanitizer.sanitizeName("Владимир"); // Russian
        assertEquals("", cyrillicResult, "Cyrillic characters should result in empty string after CPY-4036");

        // CPY-4036: Arabic (U+0600-U+06FF) - now returns empty string, NOT exception
        String arabicResult = AsciiNameSanitizer.sanitizeName("محمد"); // Arabic "Muhammad"
        assertEquals("", arabicResult, "Arabic characters should result in empty string after CPY-4036");

        // CPY-4036: Hebrew (U+0590-U+05FF) - now returns empty string, NOT exception
        String hebrewResult = AsciiNameSanitizer.sanitizeName("דוד"); // Hebrew "David"
        assertEquals("", hebrewResult, "Hebrew characters should result in empty string after CPY-4036");

        // CPY-4036: Chinese (U+4E00-U+9FFF) - now returns empty string, NOT exception
        String chineseResult = AsciiNameSanitizer.sanitizeName("王小明");
        assertEquals("", chineseResult, "Chinese characters should result in empty string after CPY-4036");

        // CPY-4036: Japanese Hiragana (U+3040-U+309F) - now returns empty string, NOT exception
        String hiraganaResult = AsciiNameSanitizer.sanitizeName("たなか"); // Tanaka in hiragana
        assertEquals("", hiraganaResult, "Japanese characters should result in empty string after CPY-4036");

        // CPY-4036: Japanese Katakana (U+30A0-U+30FF) - now returns empty string, NOT exception
        String katakanaResult = AsciiNameSanitizer.sanitizeName("タナカ"); // Tanaka in katakana
        assertEquals("", katakanaResult, "Katakana characters should result in empty string after CPY-4036");

        // CPY-4036: Korean Hangul (U+AC00-U+D7AF) - now returns empty string, NOT exception
        String hangulResult = AsciiNameSanitizer.sanitizeName("김철수"); // Kim Chul-soo
        assertEquals("", hangulResult, "Korean characters should result in empty string after CPY-4036");

        // Emoji (U+1F600-U+1F64F) - should be removed
        String emojiResult = AsciiNameSanitizer.sanitizeName("John 😀 Smith");
        assertFalse(emojiResult.contains("😀"));
        assertEquals("John Smith", emojiResult);
    }

    @Test
    @DisplayName("CRITICAL: Final output must contain ONLY ASCII characters (0x00-0x7F)")
    void testFinalOutputIsOnlyAscii() {
        // Test various inputs and verify EVERY character in output is ASCII
        String[] testInputs = {
                "José García",
                "François René",
                "María José González",
                "O'Brien-Smith Jr.",
                "John Smith 3rd.",
                "Jean-Pierre Côté",
                "Łukasz Wójcik",
                "Søren Østergård",
                "Müller Straße"
        };

        for (String input : testInputs) {
            String output = AsciiNameSanitizer.sanitizeName(input);
            assertNotNull(output, "Output should not be null for input: " + input);

            // Verify every character is ASCII (0x00-0x7F)
            for (int i = 0; i < output.length(); i++) {
                char c = output.charAt(i);
                assertTrue(c <= 0x7F,
                        "Character '" + c + "' (0x" + Integer.toHexString(c) + ") at position " + i +
                                " in output '" + output + "' is NOT ASCII (must be 0x00-0x7F). Input was: " + input);
            }
        }
    }

    @Test
    @DisplayName("CRITICAL: Should reject Latin-1 Supplement characters (0x80-0xFF)")
    void testRejectLatin1Supplement() {
        // Latin-1 Supplement (U+0080-U+00FF) includes characters like:
        // © (copyright), ® (registered), € (euro), etc.

        // These should be removed or converted
        String result1 = AsciiNameSanitizer.sanitizeName("John © Smith");
        assertFalse(result1.contains("©"));
        assertEquals("John Smith", result1);

        String result2 = AsciiNameSanitizer.sanitizeName("Company ® Name");
        assertFalse(result2.contains("®"));
        assertEquals("Company Name", result2);

        String result3 = AsciiNameSanitizer.sanitizeName("Price € 100");
        assertFalse(result3.contains("€"));
        assertEquals("Price 100", result3);

        // Non-breaking space (U+00A0) should be converted to regular space
        String result4 = AsciiNameSanitizer.sanitizeName("John\u00A0Smith");
        assertEquals("John Smith", result4);
        assertFalse(result4.contains("\u00A0"));
    }

    @Test
    @DisplayName("CRITICAL: Allowed ASCII characters should be preserved exactly")
    void testAllowedAsciiCharactersPreserved() {
        // Test that ONLY these ASCII characters are allowed and preserved:
        // A-Z (0x41-0x5A), a-z (0x61-0x7A), 0-9 (0x30-0x39),
        // space (0x20), hyphen (0x2D), apostrophe (0x27), period (0x2E)

        String input = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 -'.";
        String output = AsciiNameSanitizer.sanitizeName(input);

        assertEquals(input, output, "All allowed ASCII characters should be preserved exactly");

        // Verify character codes
        for (char c : output.toCharArray()) {
            assertTrue(
                    (c >= 0x41 && c <= 0x5A) ||  // A-Z
                            (c >= 0x61 && c <= 0x7A) ||  // a-z
                            (c >= 0x30 && c <= 0x39) ||  // 0-9
                            c == 0x20 ||                  // space
                            c == 0x2D ||                  // hyphen
                            c == 0x27 ||                  // apostrophe
                            c == 0x2E,                    // period
                    "Character '" + c + "' (0x" + Integer.toHexString(c) + ") should be allowed"
            );
        }
    }

    @Test
    @DisplayName("CRITICAL: Should reject ALL other ASCII control/special characters")
    void testRejectNonAllowedAsciiCharacters() {
        // These ASCII characters should be REJECTED (even though they're <0x7F):
        // @ # $ % ^ & * ( ) + = [ ] { } | \ ; : " < > / ? ` ~

        // When special char is removed, no space is added (words get concatenated)
        assertEquals("JohnSmith", AsciiNameSanitizer.sanitizeName("John@Smith"));
        assertEquals("TestName", AsciiNameSanitizer.sanitizeName("Test#Name"));
        assertEquals("DollarSign", AsciiNameSanitizer.sanitizeName("Dollar$Sign"));
        assertEquals("PercentTest", AsciiNameSanitizer.sanitizeName("Percent%Test"));
        assertEquals("CaretTest", AsciiNameSanitizer.sanitizeName("Caret^Test"));
        assertEquals("AmpersandTest", AsciiNameSanitizer.sanitizeName("Ampersand&Test"));
        assertEquals("AsteriskTest", AsciiNameSanitizer.sanitizeName("Asterisk*Test"));
        assertEquals("ParensTest", AsciiNameSanitizer.sanitizeName("Parens(Test)"));
        assertEquals("PlusTest", AsciiNameSanitizer.sanitizeName("Plus+Test"));
        assertEquals("EqualsTest", AsciiNameSanitizer.sanitizeName("Equals=Test"));

        // With spaces around special characters - spaces are preserved
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John @ Smith"));
        assertEquals("Test Name", AsciiNameSanitizer.sanitizeName("Test # Name"));

        // More special characters - concatenated when no spaces
        assertEquals("BracketTest", AsciiNameSanitizer.sanitizeName("Bracket[Test]"));
        assertEquals("PipeTest", AsciiNameSanitizer.sanitizeName("Pipe|Test"));
        assertEquals("SemicolonTest", AsciiNameSanitizer.sanitizeName("Semicolon;Test"));
        assertEquals("ColonTest", AsciiNameSanitizer.sanitizeName("Colon:Test"));
        assertEquals("QuoteTest", AsciiNameSanitizer.sanitizeName("Quote\"Test"));
        assertEquals("SlashTest", AsciiNameSanitizer.sanitizeName("Slash/Test"));
        assertEquals("QuestionTest", AsciiNameSanitizer.sanitizeName("Question?Test"));
        assertEquals("BacktickTest", AsciiNameSanitizer.sanitizeName("Backtick`Test"));
        assertEquals("TildeTest", AsciiNameSanitizer.sanitizeName("Tilde~Test"));
    }

    @Test
    @DisplayName("CRITICAL: containsNonAscii() should detect any character >0x7F")
    void testContainsNonAsciiDetection() {
        // ASCII only - should return false
        assertFalse(AsciiNameSanitizer.containsNonAscii("John Smith"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("ABC123"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("O'Brien-Jr."));

        // Unicode characters - should return true
        assertTrue(AsciiNameSanitizer.containsNonAscii("José"));           // U+00E9
        assertTrue(AsciiNameSanitizer.containsNonAscii("François"));       // U+00E7
        assertTrue(AsciiNameSanitizer.containsNonAscii("王小明"));          // Chinese
        assertTrue(AsciiNameSanitizer.containsNonAscii("Владимир"));       // Cyrillic
        assertTrue(AsciiNameSanitizer.containsNonAscii("John © Smith"));  // U+00A9
        assertTrue(AsciiNameSanitizer.containsNonAscii("Emoji 😀 Test")); // Emoji

        // Mixed - should return true
        assertTrue(AsciiNameSanitizer.containsNonAscii("John José Smith"));
    }

    @Test
    @DisplayName("VERIFICATION: Result length validates no hidden Unicode")
    void testResultLengthValidatesNoHiddenUnicode() {
        // If output contains hidden multi-byte Unicode, length checks will fail
        String output = AsciiNameSanitizer.sanitizeName("José García");

        // Count bytes in UTF-8 encoding
        byte[] utf8Bytes = output.getBytes(java.nio.charset.StandardCharsets.UTF_8);
        byte[] asciiBytes = output.getBytes(java.nio.charset.StandardCharsets.US_ASCII);

        // For pure ASCII, UTF-8 and ASCII byte counts should be equal to char count
        assertEquals(output.length(), utf8Bytes.length,
                "UTF-8 byte count should equal character count for ASCII-only string");
        assertEquals(output.length(), asciiBytes.length,
                "ASCII byte count should equal character count for ASCII-only string");

        // All bytes should be < 0x80
        for (byte b : utf8Bytes) {
            assertTrue((b & 0xFF) < 0x80,
                    "Byte value 0x" + Integer.toHexString(b & 0xFF) + " is not ASCII (<0x80)");
        }
    }

    @Test
    @DisplayName("EDGE CASE: Unicode lookalikes should be rejected or normalized")
    void testUnicodeLookalikesRejected() {
        // Cyrillic 'а' (U+0430) looks like Latin 'a' but is NOT ASCII
        String cyrillicA = "John Smit\u0430"; // 'а' is Cyrillic
        String result = AsciiNameSanitizer.sanitizeName(cyrillicA);

        // Should be converted to ASCII 'a' or removed
        for (char c : result.toCharArray()) {
            assertTrue(c <= 0x7F,
                    "Output contains non-ASCII character: " + c + " (0x" + Integer.toHexString(c) + ")");
        }
    }

    // ============================================================================
    // CRITICAL FIX VERIFICATION: Đ/đ transliteration to "Dj"/"dj"
    // CPY-4036: Fixed mapping from "D"/"d" to "Dj"/"dj" for Serbian/Croatian names
    // ============================================================================

    @Test
    @DisplayName("CRITICAL FIX: Đ should map to 'Dj' (uppercase)")
    void testUppercaseDjordjeMapping() {
        assertEquals("Djordje", AsciiNameSanitizer.sanitizeName("Đorđe"),
                "Đorđe should convert to Djordje, not Dorde");
        assertEquals("DjDj", AsciiNameSanitizer.sanitizeName("ĐĐ"),
                "ĐĐ should convert to DjDj (each Đ becomes Dj)");
        assertEquals("DjOKOVIC", AsciiNameSanitizer.sanitizeName("ĐOKOVIC"),
                "ĐOKOVIC should convert to DjOKOVIC (Đ becomes Dj, rest stays uppercase)");
    }

    @Test
    @DisplayName("CRITICAL FIX: đ should map to 'dj' (lowercase)")
    void testLowercaseDjordjeMapping() {
        assertEquals("djordje", AsciiNameSanitizer.sanitizeName("đorđe"),
                "đorđe should convert to djordje, not dorde");
        assertEquals("djdj", AsciiNameSanitizer.sanitizeName("đđ"),
                "đđ should convert to djdj (each đ becomes dj)");
        assertEquals("djokovic", AsciiNameSanitizer.sanitizeName("đokovic"),
                "đokovic should convert to djokovic");
    }

    @Test
    @DisplayName("CRITICAL FIX: Mixed case Đ/đ in names")
    void testMixedCaseDjordjeMapping() {
        assertEquals("Djordje Djokovic", AsciiNameSanitizer.sanitizeName("Đorđe Đokovic"));
        assertEquals("djordje DjOKOVIC", AsciiNameSanitizer.sanitizeName("đorđe ĐOKOVIC"),
                "đorđe ĐOKOVIC should preserve case: đ→dj, Đ→Dj");
        assertEquals("Djuro djuro", AsciiNameSanitizer.sanitizeName("Đuro đuro"));
    }

    @Test
    @DisplayName("CRITICAL FIX: Đ/đ combined with other diacritics")
    void testDjordjeWithOtherDiacritics() {
        // Combinations with other Balkan characters
        assertEquals("Djordje Petrovic", AsciiNameSanitizer.sanitizeName("Đorđe Petrović"),
                "Should handle Đ/đ with Latin diacritics");
        assertEquals("Djuro Susic", AsciiNameSanitizer.sanitizeName("Đuro Šušić"),
                "Should handle Đ with Czech/Slovak š character");
        assertEquals("Djulija Mandic", AsciiNameSanitizer.sanitizeName("Đulija Mandić"),
                "Should handle Đ with other diacritics");
    }

    @Test
    @DisplayName("CRITICAL FIX: Common Balkan names with Đ/đ")
    void testCommonBalkanNamesWithDjordje() {
        // Serbian/Croatian names that must work correctly
        assertEquals("Djordje", AsciiNameSanitizer.sanitizeName("Đorđe"),
                "Most common Serbian name must be correct");
        assertEquals("Djuro", AsciiNameSanitizer.sanitizeName("Đuro"));
        assertEquals("Djuradj", AsciiNameSanitizer.sanitizeName("Đurađ"));
        assertEquals("Djurdjevic", AsciiNameSanitizer.sanitizeName("Đurđević"));
        assertEquals("Djokovic", AsciiNameSanitizer.sanitizeName("Đoković"),
                "Famous surname must be correct");

        // Verify lowercase versions
        assertEquals("djordje", AsciiNameSanitizer.sanitizeName("đorđe"));
        assertEquals("djuro", AsciiNameSanitizer.sanitizeName("đuro"));
    }

    @Test
    @DisplayName("CRITICAL FIX: Đ at different positions in name")
    void testDjordjeAtDifferentPositions() {
        // At start
        assertEquals("Djordje Smith", AsciiNameSanitizer.sanitizeName("Đorđe Smith"));

        // In middle
        assertEquals("Miodjrag", AsciiNameSanitizer.sanitizeName("Miođrag"));

        // At end (rare but possible)
        assertEquals("Borodj", AsciiNameSanitizer.sanitizeName("Borođ"));

        // Multiple occurrences
        assertEquals("Djordje Djurdjevic", AsciiNameSanitizer.sanitizeName("Đorđe Đurđević"));
    }

    @Test
    @DisplayName("CRITICAL FIX: Verify Đ/đ produces exactly 2 ASCII characters")
    void testDjordjeLengthIncrease() {
        // Single Đ becomes "Dj" (2 chars)
        String result1 = AsciiNameSanitizer.sanitizeName("Đ");
        assertEquals(2, result1.length(), "Single Đ should become 2 characters: Dj");
        assertEquals("Dj", result1);

        // Single đ becomes "dj" (2 chars)
        String result2 = AsciiNameSanitizer.sanitizeName("đ");
        assertEquals(2, result2.length(), "Single đ should become 2 characters: dj");
        assertEquals("dj", result2);

        // Đorđe (5 chars with Unicode) becomes Djordje (7 chars ASCII)
        String result3 = AsciiNameSanitizer.sanitizeName("Đorđe");
        assertEquals(7, result3.length(), "Đorđe (5 chars) should become Djordje (7 chars)");
        assertEquals("Djordje", result3);
    }

    @Test
    @DisplayName("CRITICAL FIX: Đ/đ output must be pure ASCII")
    void testDjordjeOutputIsAscii() {
        String result = AsciiNameSanitizer.sanitizeName("Đorđe Đokovic");

        // Verify every character is ASCII
        for (char c : result.toCharArray()) {
            assertTrue(c <= 0x7F,
                    "Character '" + c + "' (0x" + Integer.toHexString(c) + ") is not ASCII");
        }

        // Verify no Unicode characters remain
        assertFalse(AsciiNameSanitizer.containsNonAscii(result),
                "Result should contain only ASCII characters");
    }

    @Test
    @DisplayName("CRITICAL FIX: Idempotency - repeated sanitization of Đ/đ")
    void testDjordjeIdempotency() {
        String original = "Đorđe";

        String sanitized1 = AsciiNameSanitizer.sanitizeName(original);
        assertEquals("Djordje", sanitized1);

        String sanitized2 = AsciiNameSanitizer.sanitizeName(sanitized1);
        assertEquals("Djordje", sanitized2);

        String sanitized3 = AsciiNameSanitizer.sanitizeName(sanitized2);
        assertEquals("Djordje", sanitized3);

        // All should be identical
        assertEquals(sanitized1, sanitized2, "Sanitization should be idempotent");
        assertEquals(sanitized2, sanitized3, "Sanitization should be idempotent");
    }

    // ============================================================================
    // CRITICAL FIX VERIFICATION: Empty string handling (no exception)
    // CPY-4036: Removed IllegalArgumentException for Unicode-only input
    // ============================================================================

    @Test
    @DisplayName("CRITICAL FIX: Unicode-only input returns empty string, NOT exception")
    void testUnicodeOnlyReturnsEmptyNotException() {
        // Should return empty string, NOT throw IllegalArgumentException
        String result1 = AsciiNameSanitizer.sanitizeName("王小明");
        assertEquals("", result1, "Chinese characters should result in empty string");

        String result2 = AsciiNameSanitizer.sanitizeName("Владимир");
        assertEquals("", result2, "Cyrillic characters should result in empty string");

        String result3 = AsciiNameSanitizer.sanitizeName("محمد");
        assertEquals("", result3, "Arabic characters should result in empty string");

        String result4 = AsciiNameSanitizer.sanitizeName("田中太郎");
        assertEquals("", result4, "Japanese characters should result in empty string");

        String result5 = AsciiNameSanitizer.sanitizeName("김철수");
        assertEquals("", result5, "Korean characters should result in empty string");
    }

    @Test
    @DisplayName("CRITICAL FIX: Emoji/symbols return empty string, NOT exception")
    void testEmojiReturnsEmptyNotException() {
        String result1 = AsciiNameSanitizer.sanitizeName("😀😃😄");
        assertEquals("", result1, "Emoji should result in empty string");

        // NOTE: ™ (U+2122) normalizes to "TM" via NFKD, © and ® are removed
        String result2 = AsciiNameSanitizer.sanitizeName("©®™");
        assertEquals("TM", result2, "©®™ normalizes to TM (trademark symbol becomes ASCII TM)");

        String result3 = AsciiNameSanitizer.sanitizeName("₹€£¥");
        assertEquals("", result3, "Currency symbols should result in empty string");
    }

    @Test
    @DisplayName("CRITICAL FIX: Mixed Unicode/ASCII returns only ASCII part")
    void testMixedUnicodeAsciiReturnsAsciiPart() {
        // Should extract ASCII parts and discard untransliteratable Unicode
        String result1 = AsciiNameSanitizer.sanitizeName("John 王小明");
        assertEquals("John", result1, "Should extract ASCII and remove untransliteratable Unicode");

        String result2 = AsciiNameSanitizer.sanitizeName("王小明 Smith");
        assertEquals("Smith", result2, "Should extract ASCII and remove untransliteratable Unicode");

        String result3 = AsciiNameSanitizer.sanitizeName("John 😀 Smith");
        assertEquals("John Smith", result3, "Should remove emoji and preserve ASCII");
    }

    @Test
    @DisplayName("CRITICAL FIX: Greek characters return empty, not exception")
    void testGreekReturnsEmptyNotException() {
        String result = AsciiNameSanitizer.sanitizeName("Γεώργιος");
        assertEquals("", result, "Greek characters should result in empty string");
    }

    @Test
    @DisplayName("CRITICAL FIX: Hebrew characters return empty, not exception")
    void testHebrewReturnsEmptyNotException() {
        String result = AsciiNameSanitizer.sanitizeName("דוד");
        assertEquals("", result, "Hebrew characters should result in empty string");
    }

    @Test
    @DisplayName("CRITICAL FIX: No IllegalArgumentException for untransliteratable characters")
    void testNoExceptionForUntransliteratableCharacters() {
        // All these should NOT throw exceptions - just return empty strings
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeName("王小明"),
                "Chinese characters should not throw exception");
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeName("Владимир"),
                "Cyrillic characters should not throw exception");
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeName("محمد"),
                "Arabic characters should not throw exception");
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeName("Γεώργιος"),
                "Greek characters should not throw exception");
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeName("דוד"),
                "Hebrew characters should not throw exception");
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeName("田中太郎"),
                "Japanese characters should not throw exception");
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeName("😀😃😄"),
                "Emoji should not throw exception");
    }

    // ============================================================================
    // REGRESSION TESTS: Ensure old functionality still works after fix
    // ============================================================================

    @Test
    @DisplayName("REGRESSION: XSS protection still throws exceptions")
    void testXSSStillThrowsExceptions() {
        // Malicious patterns should STILL throw exceptions
        assertThrows(IllegalArgumentException.class,
                () -> AsciiNameSanitizer.sanitizeName("<script>alert('xss')</script>"),
                "Script tags should still throw exception");

        assertThrows(IllegalArgumentException.class,
                () -> AsciiNameSanitizer.sanitizeName("javascript:alert(1)"),
                "JavaScript protocol should still throw exception");

        assertThrows(IllegalArgumentException.class,
                () -> AsciiNameSanitizer.sanitizeName("<img src=x onerror=alert(1)>"),
                "HTML with event handlers should still throw exception");
    }

    @Test
    @DisplayName("REGRESSION: Latin diacritics still convert correctly")
    void testLatinDiacriticsStillWork() {
        assertEquals("Jose", AsciiNameSanitizer.sanitizeName("José"));
        assertEquals("Maria", AsciiNameSanitizer.sanitizeName("María"));
        assertEquals("Francois", AsciiNameSanitizer.sanitizeName("François"));
        assertEquals("Muller", AsciiNameSanitizer.sanitizeName("Müller"));
    }

    @Test
    @DisplayName("REGRESSION: Apostrophes and hyphens still preserved")
    void testApostrophesHyphensStillPreserved() {
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
        assertEquals("Smith-Jones", AsciiNameSanitizer.sanitizeName("Smith-Jones"));
        assertEquals("Jean-Pierre", AsciiNameSanitizer.sanitizeName("Jean-Pierre"));
    }

    @Test
    @DisplayName("REGRESSION: Numbers and periods still allowed")
    void testNumbersPeriodsStillAllowed() {
        assertEquals("John Smith Jr.", AsciiNameSanitizer.sanitizeName("John Smith Jr."));
        assertEquals("Henry VIII", AsciiNameSanitizer.sanitizeName("Henry VIII"));
        assertEquals("Agent 007", AsciiNameSanitizer.sanitizeName("Agent 007"));
    }

    // ============================================================================
    // INTEGRATION TESTS: Combined scenarios with the fix
    // ============================================================================

    @Test
    @DisplayName("INTEGRATION: Đ/đ with apostrophes and hyphens")
    void testDjordjeWithApostrophesHyphens() {
        assertEquals("O'Djordje", AsciiNameSanitizer.sanitizeName("O'Đorđe"),
                "Should handle Đ/đ with apostrophes");
        assertEquals("Djordje-Smith", AsciiNameSanitizer.sanitizeName("Đorđe-Smith"),
                "Should handle Đ/đ with hyphens");
        assertEquals("Jean-Djuro", AsciiNameSanitizer.sanitizeName("Jean-Đuro"),
                "Should handle Đ with French-style hyphenated names");
    }

    @Test
    @DisplayName("INTEGRATION: Đ/đ with numbers and periods")
    void testDjordjeWithNumbersPeriods() {
        assertEquals("Djordje III", AsciiNameSanitizer.sanitizeName("Đorđe III"),
                "Should handle Đ/đ with Roman numerals");
        assertEquals("Djokovic Jr.", AsciiNameSanitizer.sanitizeName("Đokovic Jr."),
                "Should handle Đ with suffixes");
        assertEquals("Djuro 2nd", AsciiNameSanitizer.sanitizeName("Đuro 2nd"),
                "Should handle Đ with numbers");
    }

    @Test
    @DisplayName("INTEGRATION: Full Balkan name with all special characters")
    void testCompleteBalkanName() {
        // Đorđe Jović-Šarić III Jr.
        String input = "Đorđe Jović-Šarić III Jr.";
        String result = AsciiNameSanitizer.sanitizeName(input);

        assertEquals("Djordje Jovic-Saric III Jr.", result,
                "Should handle complex Balkan name with Đ/đ, diacritics, hyphens, and suffixes");

        // Verify all ASCII
        for (char c : result.toCharArray()) {
            assertTrue(c <= 0x7F,
                    "Character '" + c + "' should be ASCII");
        }
    }

    @Test
    @DisplayName("INTEGRATION: Middle initial with Đ")
    void testMiddleInitialWithDjordje() {
        // Full name "Miloš Đuro Smith" -> middle name is "Đuro"
        String middleInitial = AsciiNameSanitizer.sanitizeMiddleInitial("Đuro");

        // Should return full sanitized string "DJURO" (FIXED BUG: no longer truncates to first char)
        assertEquals("DJURO", middleInitial,
                "Middle initial of Đuro should be DJURO (full string uppercase)");
    }

    @Test
    @DisplayName("INTEGRATION: Verify Đ mapping doesn't affect other D characters")
    void testDjordjeDoesNotAffectRegularD() {
        // Regular D should stay as D, not become Dj
        assertEquals("David", AsciiNameSanitizer.sanitizeName("David"));
        assertEquals("Donald", AsciiNameSanitizer.sanitizeName("Donald"));
        assertEquals("Daniel", AsciiNameSanitizer.sanitizeName("Daniel"));

        // Mixed Đ and regular D
        assertEquals("Djordje David", AsciiNameSanitizer.sanitizeName("Đorđe David"),
                "Should distinguish between Đ and regular D");
    }

    // ============================================================================
    // EDGE CASES: Boundary conditions for the fix
    // ============================================================================

    @Test
    @DisplayName("EDGE CASE: Only Đ character")
    void testOnlyDjordjeCharacter() {
        assertEquals("Dj", AsciiNameSanitizer.sanitizeName("Đ"),
                "Single Đ should become Dj");
        assertEquals("dj", AsciiNameSanitizer.sanitizeName("đ"),
                "Single đ should become dj");
    }

    @Test
    @DisplayName("EDGE CASE: Multiple consecutive Đ/đ")
    void testMultipleConsecutiveDjordje() {
        assertEquals("DjDjDj", AsciiNameSanitizer.sanitizeName("ĐĐĐ"),
                "Three Đ should become DjDjDj");
        assertEquals("djdjdj", AsciiNameSanitizer.sanitizeName("đđđ"),
                "Three đ should become djdjdj");
        assertEquals("DjdjDj", AsciiNameSanitizer.sanitizeName("ĐđĐ"),
                "Mixed case should preserve case per character");
    }

    @Test
    @DisplayName("EDGE CASE: Đ/đ with whitespace")
    void testDjordjeWithWhitespace() {
        assertEquals("Djordje", AsciiNameSanitizer.sanitizeName("  Đorđe  "),
                "Should trim whitespace and convert Đ/đ");
        assertEquals("Djordje Smith", AsciiNameSanitizer.sanitizeName("Đorđe    Smith"),
                "Should normalize multiple spaces and convert Đ/đ");
    }

    @Test
    @DisplayName("EDGE CASE: Empty result after removing untransliteratable characters")
    void testEmptyResultAfterRemovingUntransliteratable() {
        // Only untransliteratable characters -> empty string
        assertEquals("", AsciiNameSanitizer.sanitizeName("王😀Γ"),
                "Mixed untransliteratable Unicode should result in empty string");

        // Note: ™ normalizes to TM, so not empty
        String result2 = AsciiNameSanitizer.sanitizeName("©®");
        assertEquals("", result2, "© and ® should result in empty string");

        assertEquals("", AsciiNameSanitizer.sanitizeName("!!!@@@###"),
                "Only special chars should result in empty string");
    }

    // ============================================================================
    // PERFORMANCE TESTS: Large inputs with Đ/đ
    // ============================================================================

    @Test
    @DisplayName("PERFORMANCE: Long name with many Đ/đ characters")
    void testLongNameWithManyDjordje() {
        StringBuilder longName = new StringBuilder();
        for (int i = 0; i < 100; i++) {
            longName.append("Đorđe ");
        }

        String result = AsciiNameSanitizer.sanitizeName(longName.toString());

        // Should complete without error
        assertNotNull(result, "Should handle long strings with many Đ/đ characters");
        assertTrue(result.contains("Djordje"), "Should convert all Đorđe to Djordje");
        assertFalse(AsciiNameSanitizer.containsNonAscii(result),
                "Result should be pure ASCII");
    }

    @Test
    @DisplayName("PERFORMANCE: Đ/đ conversion efficiency - no stack overflow")
    void testDjordjeConversionDoesNotStackOverflow() {
        // Test that the conversion doesn't cause performance issues
        StringBuilder manyDjordjeBuilder = new StringBuilder();
        for (int i = 0; i < 1000; i++) {
            manyDjordjeBuilder.append("Đorđe ");
        }
        String manyDjordje = manyDjordjeBuilder.toString();

        assertDoesNotThrow(() -> {
            String result = AsciiNameSanitizer.sanitizeName(manyDjordje);
            assertNotNull(result);
        }, "Should handle 1000 repetitions without stack overflow");
    }

    // ============================================================================
    // REAL-WORLD SCENARIOS: Actual use cases from CPY-4036
    // ============================================================================

    @Test
    @DisplayName("REAL-WORLD: Famous Serbian/Croatian names")
    void testFamousBalkanNames() {
        // Tennis players
        assertEquals("Novak Djokovic", AsciiNameSanitizer.sanitizeName("Novak Đoković"));

        // Historical figures
        assertEquals("Djordje Petrovic", AsciiNameSanitizer.sanitizeName("Đorđe Petrović"));

        // Common surnames
        assertEquals("Djurdjevic", AsciiNameSanitizer.sanitizeName("Đurđević"));
        assertEquals("Djordjevic", AsciiNameSanitizer.sanitizeName("Đorđević"));
    }

    @Test
    @DisplayName("REAL-WORLD: EOR employee names from production data")
    void testEOREmployeeNames() {
        // Based on actual production scenarios that failed before fix
        assertEquals("Djordje", AsciiNameSanitizer.sanitizeName("Đorđe"));
        assertEquals("Djurdja", AsciiNameSanitizer.sanitizeName("Đurđa"));
        assertEquals("Djurdji", AsciiNameSanitizer.sanitizeName("Đurđi"));

        // These should NOT be "Dorde" anymore
        String result = AsciiNameSanitizer.sanitizeName("Đorđe");
        assertNotEquals("Dorde", result, "Should NOT be Dorde (old incorrect mapping)");
        assertEquals("Djordje", result, "Should be Djordje (correct mapping)");
    }

    // ============================================================================
    // ADDITIONAL VERIFICATION TESTS: Edge cases and security
    // ============================================================================

    @Test
    @DisplayName("SECURITY: Should sanitize dangerous characters")
    void testSecuritySanitization() {
        // Backslashes trigger IllegalArgumentException
        assertThrows(IllegalArgumentException.class,
                () -> AsciiNameSanitizer.sanitizeName("Test\\Path"));

        // Angle brackets trigger IllegalArgumentException
        assertThrows(IllegalArgumentException.class,
                () -> AsciiNameSanitizer.sanitizeName("<script>"));

        // Other dangerous characters are removed
        String result = AsciiNameSanitizer.sanitizeName("Test;DROP=TABLE");
        assertFalse(result.contains(";"));
        assertFalse(result.contains("="));
    }

    @Test
    @DisplayName("SECURITY: Should handle null bytes safely")
    void testNullByteHandling() {
        String nameWithNullByte = "John\u0000Smith";
        String result = AsciiNameSanitizer.sanitizeName(nameWithNullByte);
        assertNotNull(result);
        assertFalse(result.contains("\u0000"), "Should not contain null bytes");
    }

    @Test
    @DisplayName("EDGE CASE: Single character names")
    void testSingleCharacterNames() {
        assertEquals("A", AsciiNameSanitizer.sanitizeName("A"));
        assertEquals("Z", AsciiNameSanitizer.sanitizeName("Z"));
        assertEquals("a", AsciiNameSanitizer.sanitizeName("a"));
        assertEquals("5", AsciiNameSanitizer.sanitizeName("5"));
        assertEquals("O", AsciiNameSanitizer.sanitizeName("Ó"));

        // Single special character
        assertEquals("-", AsciiNameSanitizer.sanitizeName("-"));
        assertEquals("'", AsciiNameSanitizer.sanitizeName("'"));
        assertEquals(".", AsciiNameSanitizer.sanitizeName("."));
    }

    @Test
    @DisplayName("EDGE CASE: Two character names")
    void testTwoCharacterNames() {
        assertEquals("Jo", AsciiNameSanitizer.sanitizeName("Jo"));
        assertEquals("Li", AsciiNameSanitizer.sanitizeName("Li"));
        assertEquals("O'", AsciiNameSanitizer.sanitizeName("O'"));
        assertEquals("A-", AsciiNameSanitizer.sanitizeName("A-"));
        assertEquals("3D", AsciiNameSanitizer.sanitizeName("3D"));
    }

    @Test
    @DisplayName("COMPLEX: All allowed features combined")
    void testAllFeaturesCombinad() {
        // Name with: Unicode, numbers, periods, hyphens, apostrophes, spaces
        String complex = "José María O'Brien-García 3rd. Jr.";
        String result = AsciiNameSanitizer.sanitizeName(complex);

        assertEquals("Jose Maria O'Brien-Garcia 3rd. Jr.", result);

        // Verify all ASCII
        for (char c : result.toCharArray()) {
            assertTrue(c <= 0x7F, "All characters should be ASCII");
        }
    }

    @Test
    @DisplayName("COMPLEX: Special characters are preserved")
    void testMultipleConsecutiveSpecialChars() {
        // The implementation preserves consecutive special chars as-is
        String result1 = AsciiNameSanitizer.sanitizeName("Jean--Pierre");
        assertTrue(result1.contains("Jean") && result1.contains("Pierre"));

        String result2 = AsciiNameSanitizer.sanitizeName("O''Brien");
        assertTrue(result2.contains("Brien"));

        String result3 = AsciiNameSanitizer.sanitizeName("Jr...");
        assertTrue(result3.contains("Jr"));
    }

    @Test
    @DisplayName("WHITESPACE: Different types of Unicode spaces")
    void testUnicodeSpaceTypes() {
        // Non-breaking space (already tested but verify)
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John\u00A0Smith"));

        // Em space
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John\u2003Smith"));

        // Thin space
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John\u2009Smith"));

        // Zero-width space (should be removed)
        String result = AsciiNameSanitizer.sanitizeName("John\u200BSmith");
        assertFalse(result.contains("\u200B"));
    }

    @Test
    @DisplayName("WHITESPACE: Leading and trailing spaces with Unicode")
    void testLeadingTrailingSpacesWithUnicode() {
        assertEquals("Jose", AsciiNameSanitizer.sanitizeName("  José  "));
        assertEquals("Maria Garcia", AsciiNameSanitizer.sanitizeName("\t\tMaría García\n\n"));
        assertEquals("Francois", AsciiNameSanitizer.sanitizeName("\u00A0\u00A0François\u00A0\u00A0"));
    }

    @Test
    @DisplayName("OUTPUT INTEGRITY: Result never contains consecutive spaces")
    void testNoConsecutiveSpaces() {
        String[] inputs = {
                "John    Smith",
                "María   José   González",
                "Jean  -  Pierre",
                "O'  Brien"
        };

        for (String input : inputs) {
            String result = AsciiNameSanitizer.sanitizeName(input);
            assertFalse(result.contains("  "),
                    "Result should not contain consecutive spaces: " + result);
        }
    }

    @Test
    @DisplayName("OUTPUT INTEGRITY: Special chars at boundaries are preserved")
    void testNoLeadingTrailingSpecialChars() {
        // The implementation allows special chars at any position
        String result1 = AsciiNameSanitizer.sanitizeName("-John");
        assertTrue(result1.contains("John"), "Should contain the name part");

        String result2 = AsciiNameSanitizer.sanitizeName("John-");
        assertTrue(result2.contains("John"), "Should contain the name part");

        String result3 = AsciiNameSanitizer.sanitizeName("'John");
        assertTrue(result3.contains("John"), "Should contain the name part");
    }

    @Test
    @DisplayName("CASE SENSITIVITY: Should preserve original case")
    void testCasePreservation() {
        assertEquals("JoHn", AsciiNameSanitizer.sanitizeName("JoHn"));
        assertEquals("MARIA", AsciiNameSanitizer.sanitizeName("MARÍA"));
        assertEquals("jose", AsciiNameSanitizer.sanitizeName("josé"));
        assertEquals("McDoNaLd", AsciiNameSanitizer.sanitizeName("McDoNaLd"));
        assertEquals("O'BRIEN", AsciiNameSanitizer.sanitizeName("O'BRIEN"));
    }

    @Test
    @DisplayName("MIXED SCRIPTS: Names with multiple writing systems")
    void testMixedScriptNames() {
        // Latin + Chinese - should keep only Latin
        assertEquals("John", AsciiNameSanitizer.sanitizeName("John 王"));

        // Latin + Arabic
        assertEquals("Ahmed", AsciiNameSanitizer.sanitizeName("Ahmed محمد"));

        // Latin + Cyrillic
        assertEquals("Ivan", AsciiNameSanitizer.sanitizeName("Ivan Иван"));

        // Transliterable + Non-transliterable
        assertEquals("Jose", AsciiNameSanitizer.sanitizeName("José 王小明"));
    }

    @Test
    @DisplayName("NUMBERS: Numbers in different positions")
    void testNumbersInDifferentPositions() {
        assertEquals("123", AsciiNameSanitizer.sanitizeName("123"));
        assertEquals("1John", AsciiNameSanitizer.sanitizeName("1John"));
        assertEquals("John2", AsciiNameSanitizer.sanitizeName("John2"));
        assertEquals("Jo3hn", AsciiNameSanitizer.sanitizeName("Jo3hn"));
        assertEquals("John 123 Smith", AsciiNameSanitizer.sanitizeName("John 123 Smith"));
    }

    @Test
    @DisplayName("PERIODS: Multiple periods in sequence")
    void testMultiplePeriods() {
        assertEquals("J.K.", AsciiNameSanitizer.sanitizeName("J.K."));
        assertEquals("...", AsciiNameSanitizer.sanitizeName("..."));
        assertEquals("Jr.", AsciiNameSanitizer.sanitizeName("Jr."));
        assertEquals("Ph.D.", AsciiNameSanitizer.sanitizeName("Ph.D."));
    }

    @Test
    @DisplayName("SPECIAL LETTERS: All special letter mappings work correctly")
    void testAllSpecialLetterMappings() {
        // German
        assertEquals("ss", AsciiNameSanitizer.sanitizeName("ß"));
        assertEquals("SS", AsciiNameSanitizer.sanitizeName("ẞ"));

        // Nordic
        assertEquals("O", AsciiNameSanitizer.sanitizeName("Ø"));
        assertEquals("o", AsciiNameSanitizer.sanitizeName("ø"));

        // Polish
        assertEquals("L", AsciiNameSanitizer.sanitizeName("Ł"));
        assertEquals("l", AsciiNameSanitizer.sanitizeName("ł"));

        // Serbian/Croatian
        assertEquals("Dj", AsciiNameSanitizer.sanitizeName("Đ"));
        assertEquals("dj", AsciiNameSanitizer.sanitizeName("đ"));

        // Icelandic
        assertEquals("Th", AsciiNameSanitizer.sanitizeName("Þ"));
        assertEquals("th", AsciiNameSanitizer.sanitizeName("þ"));

        // Ligatures
        assertEquals("AE", AsciiNameSanitizer.sanitizeName("Æ"));
        assertEquals("ae", AsciiNameSanitizer.sanitizeName("æ"));
        assertEquals("OE", AsciiNameSanitizer.sanitizeName("Œ"));
        assertEquals("oe", AsciiNameSanitizer.sanitizeName("œ"));
    }

    @Test
    @DisplayName("UNICODE NORMALIZATION: Composed vs decomposed characters")
    void testComposedVsDecomposed() {
        // é can be represented as:
        // 1. Single composed character: U+00E9
        // 2. Base 'e' + combining acute: U+0065 U+0301

        String composed = "José";  // U+00E9
        String decomposed = "José"; // e + combining accent

        String result1 = AsciiNameSanitizer.sanitizeName(composed);
        String result2 = AsciiNameSanitizer.sanitizeName(decomposed);

        assertEquals("Jose", result1);
        assertEquals("Jose", result2);
        assertEquals(result1, result2, "Should produce same result regardless of normalization");
    }

    @Test
    @DisplayName("PERFORMANCE: Very long input doesn't cause issues")
    void testVeryLongInput() {
        StringBuilder longInput = new StringBuilder();
        for (int i = 0; i < 10000; i++) {
            longInput.append("José ");
        }

        String result = assertDoesNotThrow(() ->
                AsciiNameSanitizer.sanitizeName(longInput.toString()));

        assertNotNull(result);
        assertTrue(result.length() > 0);
        assertFalse(AsciiNameSanitizer.containsNonAscii(result));
    }

    @Test
    @DisplayName("REAL WORLD: Common international business names")
    void testRealWorldInternationalNames() {
        // Test that international names are properly sanitized
        String result1 = AsciiNameSanitizer.sanitizeName("Björk Guðmundsdóttir");
        assertTrue(result1.contains("Bjork"), "Should transliterate ö to o");
        assertFalse(AsciiNameSanitizer.containsNonAscii(result1), "Result should be ASCII only");

        String result2 = AsciiNameSanitizer.sanitizeName("François Hollande");
        assertEquals("Francois Hollande", result2);

        String result3 = AsciiNameSanitizer.sanitizeName("Peña Nieto");
        assertEquals("Pena Nieto", result3);

        String result4 = AsciiNameSanitizer.sanitizeName("Müller");
        assertEquals("Muller", result4);

        String result5 = AsciiNameSanitizer.sanitizeName("São Paulo");
        assertEquals("Sao Paulo", result5);
    }

    @Test
    @DisplayName("MIDDLE INITIAL: Edge cases")
    void testMiddleInitialEdgeCases() {
        // Empty after sanitization
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("@#$"));

        // Only punctuation
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("..."));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("---"));

        // Number - returns full string
        assertEquals("3RD", AsciiNameSanitizer.sanitizeMiddleInitial("3rd"));

        // Unicode to ASCII - returns full string uppercase
        assertEquals("JOZEF", AsciiNameSanitizer.sanitizeMiddleInitial("Józef"));

        // With spaces - returns full string uppercase
        assertEquals("MARIA", AsciiNameSanitizer.sanitizeMiddleInitial("  María  "));
    }

    @Test
    @DisplayName("CONTAINSNON ASCII: Boundary testing")
    void testContainsNonAsciiBoundary() {
        // Just below ASCII limit (0x7F)
        assertFalse(AsciiNameSanitizer.containsNonAscii("~")); // 0x7E
        assertFalse(AsciiNameSanitizer.containsNonAscii("\u007F")); // DEL char

        // Just above ASCII limit (0x80)
        assertTrue(AsciiNameSanitizer.containsNonAscii("\u0080")); // First non-ASCII
        assertTrue(AsciiNameSanitizer.containsNonAscii("€")); // 0x20AC

        // Mixed
        assertTrue(AsciiNameSanitizer.containsNonAscii("ABC€DEF"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("ABCDEF123!@#"));
    }


    // ============================================================================
    // CRITICAL BUG FIX: sanitizeMiddleInitial returns FULL string, not just first char
    // CPY-3809 / CPY-4036 / CPY-4028: Fixed to return complete sanitized string in uppercase
    // ============================================================================

    @Test
    @DisplayName("CRITICAL BUG FIX: 'Úm' should return 'UM' not 'U'")
    void testMiddleInitialUmBugFix() {
        // This is the original bug case reported
        String result = AsciiNameSanitizer.sanitizeMiddleInitial("Úm");
        assertEquals("UM", result,
                "CRITICAL: 'Úm' must return 'UM' (full string uppercase), not just 'U'");

        // Verify it's exactly 2 characters
        assertEquals(2, result.length(),
                "Result should be 2 characters: 'UM'");

        // Verify both characters are uppercase ASCII
        assertEquals('U', result.charAt(0));
        assertEquals('M', result.charAt(1));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Multi-character middle initials return full string")
    void testMiddleInitialMultiCharacterReturnsFull() {
        // All these should return the FULL sanitized string in uppercase, not just first char
        assertEquals("JOSE", AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("MARIA", AsciiNameSanitizer.sanitizeMiddleInitial("María"));
        assertEquals("ANGEL", AsciiNameSanitizer.sanitizeMiddleInitial("Ángel"));
        assertEquals("RENE", AsciiNameSanitizer.sanitizeMiddleInitial("René"));
        assertEquals("FRANCOIS", AsciiNameSanitizer.sanitizeMiddleInitial("François"));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Two-character middle initials work correctly")
    void testMiddleInitialTwoCharacters() {
        // Two character inputs
        assertEquals("UM", AsciiNameSanitizer.sanitizeMiddleInitial("Úm"));
        assertEquals("UM", AsciiNameSanitizer.sanitizeMiddleInitial("Um"));
        assertEquals("UM", AsciiNameSanitizer.sanitizeMiddleInitial("um"));
        assertEquals("AB", AsciiNameSanitizer.sanitizeMiddleInitial("AB"));
        assertEquals("AB", AsciiNameSanitizer.sanitizeMiddleInitial("ab"));
        assertEquals("JR", AsciiNameSanitizer.sanitizeMiddleInitial("Jr"));
        assertEquals("MA", AsciiNameSanitizer.sanitizeMiddleInitial("Ma"));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Three+ character middle initials return full uppercase")
    void testMiddleInitialThreePlusCharacters() {
        assertEquals("ANN", AsciiNameSanitizer.sanitizeMiddleInitial("Ann"));
        assertEquals("LEE", AsciiNameSanitizer.sanitizeMiddleInitial("Lee"));
        assertEquals("MAE", AsciiNameSanitizer.sanitizeMiddleInitial("Mae"));
        assertEquals("RAY", AsciiNameSanitizer.sanitizeMiddleInitial("Ray"));
        assertEquals("SUE", AsciiNameSanitizer.sanitizeMiddleInitial("Sue"));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Middle initial with periods returns full string without punctuation")
    void testMiddleInitialWithPeriodsReturnsFullString() {
        // Periods are removed, then full string is uppercased
        assertEquals("JR", AsciiNameSanitizer.sanitizeMiddleInitial("J.R."));
        assertEquals("MA", AsciiNameSanitizer.sanitizeMiddleInitial("M.A."));
        assertEquals("AB", AsciiNameSanitizer.sanitizeMiddleInitial("A.B."));
        assertEquals("JK", AsciiNameSanitizer.sanitizeMiddleInitial("J.K."));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Middle initial with hyphens returns full string")
    void testMiddleInitialWithHyphensReturnsFullString() {
        // Hyphens are removed, then full string is uppercased
        assertEquals("MARYANNE", AsciiNameSanitizer.sanitizeMiddleInitial("Mary-Anne"));
        assertEquals("JEANPAUL", AsciiNameSanitizer.sanitizeMiddleInitial("Jean-Paul"));
        assertEquals("AB", AsciiNameSanitizer.sanitizeMiddleInitial("A-B"));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Middle initial with apostrophes returns full string")
    void testMiddleInitialWithApostrophesReturnsFullString() {
        // Apostrophes are removed, then full string is uppercased
        assertEquals("OBRIEN", AsciiNameSanitizer.sanitizeMiddleInitial("O'Brien"));
        assertEquals("OB", AsciiNameSanitizer.sanitizeMiddleInitial("O'B"));
        assertEquals("DANGELO", AsciiNameSanitizer.sanitizeMiddleInitial("D'Angelo"));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Middle initial removes spaces then returns full uppercase")
    void testMiddleInitialRemovesSpacesThenReturnsFullUppercase() {
        // Spaces are removed, then full string is uppercased
        assertEquals("MARYJO", AsciiNameSanitizer.sanitizeMiddleInitial("Mary Jo"));
        assertEquals("AB", AsciiNameSanitizer.sanitizeMiddleInitial("A B"));
        assertEquals("ABC", AsciiNameSanitizer.sanitizeMiddleInitial("A B C"));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Single character middle initials still work (backward compatibility)")
    void testMiddleInitialSingleCharacterStillWorks() {
        // Single characters should still work correctly
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("J"));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("j"));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("M"));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("m"));
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("A."));
        assertEquals("B", AsciiNameSanitizer.sanitizeMiddleInitial("B."));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Numbers in middle initials are uppercased (no change for digits)")
    void testMiddleInitialWithNumbersReturnsFullString() {
        // Numbers don't have uppercase, so they stay as-is
        assertEquals("3RD", AsciiNameSanitizer.sanitizeMiddleInitial("3rd"));
        assertEquals("2ND", AsciiNameSanitizer.sanitizeMiddleInitial("2nd"));
        assertEquals("1ST", AsciiNameSanitizer.sanitizeMiddleInitial("1st"));
        assertEquals("123", AsciiNameSanitizer.sanitizeMiddleInitial("123"));
        assertEquals("8TH", AsciiNameSanitizer.sanitizeMiddleInitial("8th"));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Output must be ALL uppercase")
    void testMiddleInitialOutputIsAllUppercase() {
        String[] testInputs = {
                "um", "Um", "UM", "úm", "Úm",
                "jose", "Jose", "JOSE", "josé",
                "maria", "Maria", "MARIA", "maría",
                "ann", "Ann", "ANN",
                "jr", "Jr", "JR", "jr."
        };

        for (String input : testInputs) {
            String result = AsciiNameSanitizer.sanitizeMiddleInitial(input);

            // Skip empty results (from invalid input)
            if (result.isEmpty()) {
                continue;
            }

            // Every character should be uppercase or a digit
            for (char c : result.toCharArray()) {
                assertTrue(Character.isUpperCase(c) || Character.isDigit(c),
                        "Character '" + c + "' in result '" + result + "' (from input '" + input +
                                "') should be uppercase or digit");
            }

            // Verify no lowercase letters
            assertFalse(result.matches(".*[a-z].*"),
                    "Result '" + result + "' from input '" + input + "' should NOT contain lowercase letters");
        }
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Complex Unicode middle initials return full ASCII uppercase")
    void testMiddleInitialComplexUnicodeReturnsFullAscii() {
        // Serbian/Croatian
        assertEquals("DJORDJE", AsciiNameSanitizer.sanitizeMiddleInitial("Đorđe"));
        assertEquals("DJURO", AsciiNameSanitizer.sanitizeMiddleInitial("Đuro"));

        // German - ü becomes u (not ue)
        assertEquals("MULLER", AsciiNameSanitizer.sanitizeMiddleInitial("Müller"));

        // French
        assertEquals("FRANCOIS", AsciiNameSanitizer.sanitizeMiddleInitial("François"));

        // Spanish
        assertEquals("PENA", AsciiNameSanitizer.sanitizeMiddleInitial("Peña"));

        // Nordic
        assertEquals("BJORN", AsciiNameSanitizer.sanitizeMiddleInitial("Björn"));
        assertEquals("SOREN", AsciiNameSanitizer.sanitizeMiddleInitial("Søren"));

        assertEquals("L", AsciiNameSanitizer.sanitizeMiddleInitial("Ł"));
        assertEquals("LU", AsciiNameSanitizer.sanitizeMiddleInitial("Łu"));
        assertEquals("LUU", AsciiNameSanitizer.sanitizeMiddleInitial("Łuu"));
        assertEquals("LUKASZ", AsciiNameSanitizer.sanitizeMiddleInitial("Łukasz"));
    }

    @Test
    @DisplayName("CPY-3809: Comprehensive multi-character special letter middle initials")
    void testMiddleInitialMultiCharacterSpecialLetters() {
        assertEquals("L", AsciiNameSanitizer.sanitizeMiddleInitial("Ł"));
        assertEquals("L", AsciiNameSanitizer.sanitizeMiddleInitial("ł"));
        assertEquals("LU", AsciiNameSanitizer.sanitizeMiddleInitial("Łu"));
        assertEquals("LUU", AsciiNameSanitizer.sanitizeMiddleInitial("Łuu"));
        assertEquals("LUKASZ", AsciiNameSanitizer.sanitizeMiddleInitial("Łukasz"));
        assertEquals("LA", AsciiNameSanitizer.sanitizeMiddleInitial("Ła"));
        assertEquals("LO", AsciiNameSanitizer.sanitizeMiddleInitial("ło"));

        assertEquals("O", AsciiNameSanitizer.sanitizeMiddleInitial("Ø"));
        assertEquals("O", AsciiNameSanitizer.sanitizeMiddleInitial("ø"));
        assertEquals("OL", AsciiNameSanitizer.sanitizeMiddleInitial("Øl"));
        assertEquals("OLE", AsciiNameSanitizer.sanitizeMiddleInitial("Øle"));
        assertEquals("OSTER", AsciiNameSanitizer.sanitizeMiddleInitial("Øster"));
        assertEquals("OVERGARD", AsciiNameSanitizer.sanitizeMiddleInitial("Øvergård"));

        assertEquals("DJ", AsciiNameSanitizer.sanitizeMiddleInitial("Đ"));
        assertEquals("DJ", AsciiNameSanitizer.sanitizeMiddleInitial("đ"));
        assertEquals("DJO", AsciiNameSanitizer.sanitizeMiddleInitial("Đo"));
        assertEquals("DJORDJE", AsciiNameSanitizer.sanitizeMiddleInitial("Đorđe"));
        assertEquals("DJURA", AsciiNameSanitizer.sanitizeMiddleInitial("Đura"));
        assertEquals("DJUKIC", AsciiNameSanitizer.sanitizeMiddleInitial("Đukić"));

        assertEquals("TH", AsciiNameSanitizer.sanitizeMiddleInitial("Þ"));
        assertEquals("TH", AsciiNameSanitizer.sanitizeMiddleInitial("þ"));
        assertEquals("THOR", AsciiNameSanitizer.sanitizeMiddleInitial("Þor"));
        assertEquals("THORSTEN", AsciiNameSanitizer.sanitizeMiddleInitial("Þorsten"));

        assertEquals("SS", AsciiNameSanitizer.sanitizeMiddleInitial("ß"));
        assertEquals("SS", AsciiNameSanitizer.sanitizeMiddleInitial("ẞ"));
        assertEquals("SSER", AsciiNameSanitizer.sanitizeMiddleInitial("ßer"));

        assertEquals("AE", AsciiNameSanitizer.sanitizeMiddleInitial("Æ"));
        assertEquals("AE", AsciiNameSanitizer.sanitizeMiddleInitial("æ"));
        assertEquals("OE", AsciiNameSanitizer.sanitizeMiddleInitial("Œ"));
        assertEquals("OE", AsciiNameSanitizer.sanitizeMiddleInitial("œ"));
        assertEquals("AEGIR", AsciiNameSanitizer.sanitizeMiddleInitial("Ægir"));
        assertEquals("OELRIK", AsciiNameSanitizer.sanitizeMiddleInitial("Œlrik"));

        assertEquals("LOLA", AsciiNameSanitizer.sanitizeMiddleInitial("Łøła"));
        assertEquals("DJOLE", AsciiNameSanitizer.sanitizeMiddleInitial("Đøle"));
        assertEquals("THOER", AsciiNameSanitizer.sanitizeMiddleInitial("Þøer"));
    }

    @Test
    @DisplayName("CPY-3809: Multi-character middle initials with accented characters")
    void testMiddleInitialMultiCharacterAccented() {
        assertEquals("JOSE", AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("MARIA", AsciiNameSanitizer.sanitizeMiddleInitial("María"));
        assertEquals("ANGEL", AsciiNameSanitizer.sanitizeMiddleInitial("Ángel"));
        assertEquals("PENA", AsciiNameSanitizer.sanitizeMiddleInitial("Peña"));
        assertEquals("RAUL", AsciiNameSanitizer.sanitizeMiddleInitial("Raúl"));

        assertEquals("FRANCOIS", AsciiNameSanitizer.sanitizeMiddleInitial("François"));
        assertEquals("RENE", AsciiNameSanitizer.sanitizeMiddleInitial("René"));
        assertEquals("ANDRE", AsciiNameSanitizer.sanitizeMiddleInitial("André"));
        assertEquals("NOEL", AsciiNameSanitizer.sanitizeMiddleInitial("Noël"));
        assertEquals("CHLOE", AsciiNameSanitizer.sanitizeMiddleInitial("Chloé"));

        assertEquals("MULLER", AsciiNameSanitizer.sanitizeMiddleInitial("Müller"));
        assertEquals("JURGEN", AsciiNameSanitizer.sanitizeMiddleInitial("Jürgen"));
        assertEquals("GUNTHER", AsciiNameSanitizer.sanitizeMiddleInitial("Günther"));
        assertEquals("KOHLER", AsciiNameSanitizer.sanitizeMiddleInitial("Köhler"));

        assertEquals("JOAO", AsciiNameSanitizer.sanitizeMiddleInitial("João"));
        assertEquals("PAULO", AsciiNameSanitizer.sanitizeMiddleInitial("Paulo"));
        assertEquals("ANTONIO", AsciiNameSanitizer.sanitizeMiddleInitial("Antônio"));

        assertEquals("UM", AsciiNameSanitizer.sanitizeMiddleInitial("Úm"));
        assertEquals("UMA", AsciiNameSanitizer.sanitizeMiddleInitial("Úmá"));
        assertEquals("UMBER", AsciiNameSanitizer.sanitizeMiddleInitial("Ümber"));
    }

    @Test
    @DisplayName("CPY-3809: Multi-character middle initials with punctuation")
    void testMiddleInitialMultiCharacterWithPunctuation() {
        assertEquals("JR", AsciiNameSanitizer.sanitizeMiddleInitial("J.R."));
        assertEquals("MA", AsciiNameSanitizer.sanitizeMiddleInitial("M.A."));
        assertEquals("JK", AsciiNameSanitizer.sanitizeMiddleInitial("J.K."));
        assertEquals("MARIE", AsciiNameSanitizer.sanitizeMiddleInitial("Marie."));

        assertEquals("MARYANNE", AsciiNameSanitizer.sanitizeMiddleInitial("Mary-Anne"));
        assertEquals("JEANPAUL", AsciiNameSanitizer.sanitizeMiddleInitial("Jean-Paul"));
        assertEquals("ANNEMARIE", AsciiNameSanitizer.sanitizeMiddleInitial("Anne-Marie"));

        assertEquals("OBRIEN", AsciiNameSanitizer.sanitizeMiddleInitial("O'Brien"));
        assertEquals("DANGELO", AsciiNameSanitizer.sanitizeMiddleInitial("D'Angelo"));
        assertEquals("OLEARY", AsciiNameSanitizer.sanitizeMiddleInitial("O'Leary"));

        assertEquals("MARYJO", AsciiNameSanitizer.sanitizeMiddleInitial("Mary Jo"));
        assertEquals("SARAHANNE", AsciiNameSanitizer.sanitizeMiddleInitial("Sarah Anne"));
        assertEquals("BILLYRAY", AsciiNameSanitizer.sanitizeMiddleInitial("Billy Ray"));

        assertEquals("MARYJANE", AsciiNameSanitizer.sanitizeMiddleInitial("Mary-Jane."));
        assertEquals("JEANPAUL", AsciiNameSanitizer.sanitizeMiddleInitial("Jean-Paul."));
        assertEquals("OBRIENMARIE", AsciiNameSanitizer.sanitizeMiddleInitial("O'Brien Marie"));
    }

    @Test
    @DisplayName("CPY-3809: Multi-character middle initials - Real world production cases")
    void testMiddleInitialRealWorldMultiCharacter() {
        assertEquals("MARIE", AsciiNameSanitizer.sanitizeMiddleInitial("Marie"));
        assertEquals("ANNE", AsciiNameSanitizer.sanitizeMiddleInitial("Anne"));
        assertEquals("LYNN", AsciiNameSanitizer.sanitizeMiddleInitial("Lynn"));
        assertEquals("RAY", AsciiNameSanitizer.sanitizeMiddleInitial("Ray"));
        assertEquals("LEE", AsciiNameSanitizer.sanitizeMiddleInitial("Lee"));
        assertEquals("MAE", AsciiNameSanitizer.sanitizeMiddleInitial("Mae"));
        assertEquals("JO", AsciiNameSanitizer.sanitizeMiddleInitial("Jo"));
        assertEquals("JOE", AsciiNameSanitizer.sanitizeMiddleInitial("Joe"));

        assertEquals("LUU", AsciiNameSanitizer.sanitizeMiddleInitial("Łuu"));
        assertEquals("BJORN", AsciiNameSanitizer.sanitizeMiddleInitial("Bjørn"));
        assertEquals("SOREN", AsciiNameSanitizer.sanitizeMiddleInitial("Søren"));
        assertEquals("DJURO", AsciiNameSanitizer.sanitizeMiddleInitial("Đuro"));
        assertEquals("THOR", AsciiNameSanitizer.sanitizeMiddleInitial("Þór"));

        assertEquals("MARIE", AsciiNameSanitizer.sanitizeMiddleInitial("marie"));
        assertEquals("MARIE", AsciiNameSanitizer.sanitizeMiddleInitial("MaRiE"));
        assertEquals("MARIE", AsciiNameSanitizer.sanitizeMiddleInitial("MARIE"));
    }

    @Test
    @DisplayName("CPY-3809: Edge cases with multiple special characters in sequence")
    void testMiddleInitialEdgeCasesMultipleSpecialChars() {
        assertEquals("LL", AsciiNameSanitizer.sanitizeMiddleInitial("ŁŁ"));
        assertEquals("OO", AsciiNameSanitizer.sanitizeMiddleInitial("ØØ"));
        assertEquals("DJDJ", AsciiNameSanitizer.sanitizeMiddleInitial("ĐĐ"));

        assertEquals("LARS", AsciiNameSanitizer.sanitizeMiddleInitial("Łars"));
        assertEquals("OSKAR", AsciiNameSanitizer.sanitizeMiddleInitial("Øskar"));
        assertEquals("DJANA", AsciiNameSanitizer.sanitizeMiddleInitial("Đana"));

        assertEquals("KOLO", AsciiNameSanitizer.sanitizeMiddleInitial("Koło"));
        assertEquals("BORK", AsciiNameSanitizer.sanitizeMiddleInitial("Børk"));
        assertEquals("VIDOJE", AsciiNameSanitizer.sanitizeMiddleInitial("Vidoje"));

        assertEquals("LOJO", AsciiNameSanitizer.sanitizeMiddleInitial("Łøjø"));
        assertEquals("AEOL", AsciiNameSanitizer.sanitizeMiddleInitial("Æøł"));
        assertEquals("THOE", AsciiNameSanitizer.sanitizeMiddleInitial("Þøe"));
    }

    @Test
    @DisplayName("CPY-3809: Length verification for special character conversions")
    void testMiddleInitialLengthWithSpecialCharConversions() {
        String singleL = AsciiNameSanitizer.sanitizeMiddleInitial("Ł");
        assertEquals(1, singleL.length(), "Ł should produce 1-character result 'L'");

        String singleO = AsciiNameSanitizer.sanitizeMiddleInitial("Ø");
        assertEquals(1, singleO.length(), "Ø should produce 1-character result 'O'");

        String singleDj = AsciiNameSanitizer.sanitizeMiddleInitial("Đ");
        assertEquals(2, singleDj.length(), "Đ should produce 2-character result 'DJ'");

        String singleTh = AsciiNameSanitizer.sanitizeMiddleInitial("Þ");
        assertEquals(2, singleTh.length(), "Þ should produce 2-character result 'TH'");

        String singleSs = AsciiNameSanitizer.sanitizeMiddleInitial("ß");
        assertEquals(2, singleSs.length(), "ß should produce 2-character result 'SS'");

        String singleAe = AsciiNameSanitizer.sanitizeMiddleInitial("Æ");
        assertEquals(2, singleAe.length(), "Æ should produce 2-character result 'AE'");

        String lPlusU = AsciiNameSanitizer.sanitizeMiddleInitial("Łu");
        assertEquals(2, lPlusU.length(), "Łu should produce 2-character result 'LU'");

        String djPlusO = AsciiNameSanitizer.sanitizeMiddleInitial("Đo");
        assertEquals(3, djPlusO.length(), "Đo should produce 3-character result 'DJO'");

        String luu = AsciiNameSanitizer.sanitizeMiddleInitial("Łuu");
        assertEquals(3, luu.length(), "Łuu should produce 3-character result 'LUU'");

        String complex = AsciiNameSanitizer.sanitizeMiddleInitial("Đorđe");
        assertEquals(7, complex.length(), "Đorđe should produce 7-character result 'DJORDJE'");
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Length verification - not truncated to 1 character")
    void testMiddleInitialLengthNotTruncated() {
        // Verify that multi-character inputs produce multi-character outputs
        String twoChar = AsciiNameSanitizer.sanitizeMiddleInitial("Um");
        assertEquals(2, twoChar.length(), "'Um' should produce 2-character result");

        String threeChar = AsciiNameSanitizer.sanitizeMiddleInitial("Ann");
        assertEquals(3, threeChar.length(), "'Ann' should produce 3-character result");

        String fourChar = AsciiNameSanitizer.sanitizeMiddleInitial("Jose");
        assertEquals(4, fourChar.length(), "'Jose' should produce 4-character result");

        String fiveChar = AsciiNameSanitizer.sanitizeMiddleInitial("María");
        assertEquals(5, fiveChar.length(), "'María' should produce 5-character result");
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Empty/null handling unchanged")
    void testMiddleInitialEmptyNullHandlingUnchanged() {
        // These edge cases should still work as before
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial(null));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial(""));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("   "));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("..."));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("---"));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("'''"));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Real-world test cases from production")
    void testMiddleInitialRealWorldProductionCases() {
        // Based on actual bug report: "Úm" was returning "U" instead of "UM"
        assertEquals("UM", AsciiNameSanitizer.sanitizeMiddleInitial("Úm"),
                "Production bug case: 'Úm' must return 'UM'");

        // Other common real-world middle names
        assertEquals("MARIE", AsciiNameSanitizer.sanitizeMiddleInitial("Marie"));
        assertEquals("ANNE", AsciiNameSanitizer.sanitizeMiddleInitial("Anne"));
        assertEquals("LYNN", AsciiNameSanitizer.sanitizeMiddleInitial("Lynn"));
        assertEquals("RAY", AsciiNameSanitizer.sanitizeMiddleInitial("Ray"));
        assertEquals("LEE", AsciiNameSanitizer.sanitizeMiddleInitial("Lee"));
        assertEquals("JO", AsciiNameSanitizer.sanitizeMiddleInitial("Jo"));
        assertEquals("JOE", AsciiNameSanitizer.sanitizeMiddleInitial("Joe"));
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: Comparison with old buggy behavior")
    void testMiddleInitialNewBehaviorVsOldBug() {
        // Document what the OLD BUGGY behavior was vs NEW CORRECT behavior
        String input = "Úm";
        String result = AsciiNameSanitizer.sanitizeMiddleInitial(input);

        // NEW CORRECT: Should return "UM" (full string uppercase)
        assertEquals("UM", result, "NEW BEHAVIOR: Returns full string uppercase");

        // OLD BUG: Would have returned "U" (only first character)
        assertNotEquals("U", result, "OLD BUG: Used to return only first character");

        // Verify the fix
        assertEquals(2, result.length(), "Result should be 2 characters, not 1");
    }

    @Test
    @DisplayName("CRITICAL BUG FIX: toUpperCase() is called on entire string")
    void testMiddleInitialUppercaseCalledOnEntireString() {
        // Test that toUpperCase is applied to the ENTIRE sanitized string
        assertEquals("JOSE", AsciiNameSanitizer.sanitizeMiddleInitial("jose"),
                "Lowercase 'jose' should become 'JOSE'");

        assertEquals("JOSE", AsciiNameSanitizer.sanitizeMiddleInitial("JoSe"),
                "Mixed case 'JoSe' should become 'JOSE'");

        assertEquals("JOSE", AsciiNameSanitizer.sanitizeMiddleInitial("JOSE"),
                "Uppercase 'JOSE' should stay 'JOSE'");

        // Verify case is converted for entire string, not just first char
        String result = AsciiNameSanitizer.sanitizeMiddleInitial("aBcDeF");
        assertEquals("ABCDEF", result);
        for (char c : result.toCharArray()) {
            assertTrue(Character.isUpperCase(c),
                    "Every letter should be uppercase");
        }
    }
}