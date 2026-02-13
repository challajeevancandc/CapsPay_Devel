package com.capspay.controller;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;

@ExtendWith(MockitoExtension.class)
class ErrorHandlingControllerTest {

    @InjectMocks
    private ErrorHandlingController controller;

    @Test
    void escapeHtmlSuccess() {
        String input = "<script>alert('XSS')</script>";
        String result = controller.escapeHtml(input);

        assertNotNull(result);
        assertFalse(result.contains("<script>"));
    }

    @Test
    void escapeHtmlWithNull() {
        String result = controller.escapeHtml(null);
        assertNull(result);
    }

    @Test
    void unescapeHtmlSuccess() {
        String input = "&lt;div&gt;Test&lt;/div&gt;";
        String result = controller.unescapeHtml(input);

        assertNotNull(result);
        assertTrue(result.contains("<div>"));
    }

    @Test
    void unescapeHtmlWithNull() {
        String result = controller.unescapeHtml(null);
        assertNull(result);
    }

    @Test
    void escapeHtmlWithSpecialCharacters() {
        String input = "Test & < > \" '";
        String result = controller.escapeHtml(input);

        assertNotNull(result);
        assertFalse(result.contains("&"));
        assertFalse(result.contains("<"));
        assertFalse(result.contains(">"));
    }

    @Test
    void escapeHtmlWithEmptyString() {
        String input = "";
        String result = controller.escapeHtml(input);

        assertNotNull(result);
        assertEquals("", result);
    }

    @Test
    void unescapeHtmlWithEmptyString() {
        String input = "";
        String result = controller.unescapeHtml(input);

        assertNotNull(result);
        assertEquals("", result);
    }

    @Test
    void escapeHtmlMultipleTimes() {
        String input = "<script>alert('XSS')</script>";
        String result1 = controller.escapeHtml(input);
        String result2 = controller.escapeHtml(result1);

        assertNotNull(result1);
        assertNotNull(result2);
    }
}

