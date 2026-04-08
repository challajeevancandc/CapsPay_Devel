package com.capspay.controller.aws;

import com.capspay.service.common.MessageQueueService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class MessageQueueControllerTest {

    @Mock
    private MessageQueueService messageQueueService;

    @InjectMocks
    private MessageQueueController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void purgeAllSuccess() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenReturn(true);

        boolean result = controller.purgeAll("ACTIVE");

        assertTrue(result);
        verify(messageQueueService, times(1)).purgeAll("ACTIVE");
    }

    @Test
    void purgeAllReturnsFalse() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenReturn(false);

        boolean result = controller.purgeAll("INACTIVE");

        assertFalse(result);
        verify(messageQueueService, times(1)).purgeAll("INACTIVE");
    }

    @Test
    void purgeAllWithNullStatus() throws Exception {
        when(messageQueueService.purgeAll(isNull()))
                .thenReturn(true);

        boolean result = controller.purgeAll(null);

        assertTrue(result);
        verify(messageQueueService, times(1)).purgeAll(null);
    }

    @Test
    void purgeAllThrowsException() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.purgeAll("ACTIVE"));
    }

    @Test
    void purgeAllWithEmptyString() throws Exception {
        when(messageQueueService.purgeAll(eq("")))
                .thenReturn(false);

        boolean result = controller.purgeAll("");

        assertFalse(result);
    }

    @Test
    void purgeAllWithSpecialCharacters() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenReturn(true);

        boolean result = controller.purgeAll("<script>alert('xss')</script>");

        assertTrue(result);
    }

    @Test
    void purgeAllThrowsNullPointerException() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.purgeAll("ACTIVE"));
    }

    @Test
    void purgeAllThrowsIllegalArgumentException() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new IllegalArgumentException("Invalid status"));

        assertThrows(IllegalArgumentException.class, () -> controller.purgeAll("INVALID"));
    }

    @Test
    void purgeAllThrowsGenericException() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new RuntimeException("Generic error"));

        assertThrows(RuntimeException.class, () -> controller.purgeAll("ACTIVE"));
    }

    @Test
    void purgeAllThrowsAWSException() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new RuntimeException("AWS Service Exception"));

        assertThrows(RuntimeException.class, () -> controller.purgeAll("ACTIVE"));
    }

    @Test
    void purgeAllWithTimeout() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new RuntimeException("Request timeout"));

        assertThrows(RuntimeException.class, () -> controller.purgeAll("ACTIVE"));
    }

    @Test
    void purgeAllWithConnectionError() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new RuntimeException("Connection refused"));

        assertThrows(RuntimeException.class, () -> controller.purgeAll("ACTIVE"));
    }

    @Test
    void purgeAllWithPermissionDenied() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new RuntimeException("Access denied"));

        assertThrows(RuntimeException.class, () -> controller.purgeAll("ACTIVE"));
    }

    @Test
    void purgeAllWithQueueNotFound() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new RuntimeException("Queue not found"));

        assertThrows(RuntimeException.class, () -> controller.purgeAll("NONEXISTENT"));
    }

    @Test
    void purgeAllMultipleCalls() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenReturn(true);

        controller.purgeAll("ACTIVE");
        controller.purgeAll("ACTIVE");
        controller.purgeAll("ACTIVE");

        verify(messageQueueService, times(3)).purgeAll("ACTIVE");
    }

    @Test
    void purgeAllWithDifferentStatuses() throws Exception {
        when(messageQueueService.purgeAll(eq("PENDING")))
                .thenReturn(true);
        when(messageQueueService.purgeAll(eq("PROCESSING")))
                .thenReturn(false);

        boolean result1 = controller.purgeAll("PENDING");
        boolean result2 = controller.purgeAll("PROCESSING");

        assertTrue(result1);
        assertFalse(result2);
    }

    @Test
    void purgeAllVerifyServiceCalled() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenReturn(true);

        controller.purgeAll("ACTIVE");

        verify(messageQueueService, atLeastOnce()).purgeAll("ACTIVE");
    }

    @Test
    void purgeAllWithVeryLongStatus() throws Exception {
        String longStatus = repeatString("A", 1000);
        when(messageQueueService.purgeAll(eq(longStatus)))
                .thenReturn(true);

        boolean result = controller.purgeAll(longStatus);

        assertTrue(result);
    }

    @Test
    void purgeAllSuccessOnRetry() throws Exception {
        when(messageQueueService.purgeAll(anyString()))
                .thenThrow(new RuntimeException("First attempt failed"))
                .thenReturn(true);

        assertThrows(RuntimeException.class, () -> controller.purgeAll("ACTIVE"));

        boolean result = controller.purgeAll("ACTIVE");
        assertTrue(result);
    }

    @Test
    void purgeAllNeverCalledBefore() throws Exception {
        verifyNoInteractions(messageQueueService);
    }

    private String repeatString(String s, int times) {
        StringBuilder sb = new StringBuilder(s.length() * Math.max(times, 0));
        for (int i = 0; i < times; i++) sb.append(s);
        return sb.toString();
    }
}
