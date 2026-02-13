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
}

