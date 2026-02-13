package com.capspay.controller.projects;

import com.capspay.service.projects.ProjectAccruedService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProjectAccruedControllerTest {

    @Mock
    private ProjectAccruedService projectAccruedService;

    @InjectMocks
    private ProjectAccruedController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setProjectAccruedServiceTest() {
        ProjectAccruedService newService = mock(ProjectAccruedService.class);
        assertDoesNotThrow(() -> controller.setProjectAccruedService(newService));
    }

    @Test
    void testProjectAccruedControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(projectAccruedService);
    }

    @Test
    void testControllerType() {
        assertTrue(controller instanceof ProjectAccruedController);
    }
}

