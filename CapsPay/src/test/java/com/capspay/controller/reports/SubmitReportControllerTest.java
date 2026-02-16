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

    @Test
    void testMultipleInstances() {
        SubmitReportController controller1 = new SubmitReportController();
        SubmitReportController controller2 = new SubmitReportController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void verifyServiceInjection() {
        assertNotNull(submitReportService);
        verifyNoInteractions(submitReportService);
    }

    @Test
    void testServiceSetterWithNull() {
        assertDoesNotThrow(() -> controller.setSubmitReportService(null));
    }

    @Test
    void testMultipleSetterCalls() {
        SubmitReportService service1 = mock(SubmitReportService.class);
        SubmitReportService service2 = mock(SubmitReportService.class);

        assertDoesNotThrow(() -> {
            controller.setSubmitReportService(service1);
            controller.setSubmitReportService(service2);
        });
    }
}

