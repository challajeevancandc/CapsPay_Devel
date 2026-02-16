package com.capspay.controller.projects;

import com.capspay.service.projects.BatchService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class BatchControllerTest {

    @Mock
    private BatchService batchService;

    @InjectMocks
    private BatchController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setBatchServiceTest() {
        BatchService newService = mock(BatchService.class);
        assertDoesNotThrow(() -> controller.setBatchService(newService));
    }

    @Test
    void testBatchControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(batchService);
    }

    @Test
    void testControllerType() {
        assertTrue(controller instanceof BatchController);
    }


    @Test
    void testMultipleControllerInstances() {
        BatchController controller1 = new BatchController();
        BatchController controller2 = new BatchController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void verifyServiceInjection() {
        assertNotNull(batchService);
        verifyNoInteractions(batchService);
    }

    @Test
    void testServiceSetterWithNull() {
        assertDoesNotThrow(() -> controller.setBatchService(null));
    }

    @Test
    void testMultipleSetterCalls() {
        BatchService service1 = mock(BatchService.class);
        BatchService service2 = mock(BatchService.class);

        assertDoesNotThrow(() -> {
            controller.setBatchService(service1);
            controller.setBatchService(service2);
        });
    }
}

