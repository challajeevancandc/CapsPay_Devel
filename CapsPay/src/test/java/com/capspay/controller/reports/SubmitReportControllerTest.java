package com.capspay.controller.reports;

import com.capspay.service.reports.SubmitReportService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class SubmitReportControllerTest {

    @Mock
    private SubmitReportService submitReportService;

    @InjectMocks
    private SubmitReportController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setSubmitReportServiceTest() {
        SubmitReportService newService = mock(SubmitReportService.class);
        assertDoesNotThrow(() -> controller.setSubmitReportService(newService));
    }

    @Test
    void testSubmitReportControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(submitReportService);
    }

    @Test
    void testControllerType() {
        assertTrue(controller instanceof SubmitReportController);
    }
}

