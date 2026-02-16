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


    @Test
    void testMultipleControllerInstances() {
        ProjectAccruedController controller1 = new ProjectAccruedController();
        ProjectAccruedController controller2 = new ProjectAccruedController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void verifyServiceInjection() {
        assertNotNull(projectAccruedService);
        verifyNoInteractions(projectAccruedService);
    }

    @Test
    void testServiceSetterWithNull() {
        assertDoesNotThrow(() -> controller.setProjectAccruedService(null));
    }

    @Test
    void testMultipleSetterCalls() {
        ProjectAccruedService service1 = mock(ProjectAccruedService.class);
        ProjectAccruedService service2 = mock(ProjectAccruedService.class);

        assertDoesNotThrow(() -> {
            controller.setProjectAccruedService(service1);
            controller.setProjectAccruedService(service2);
        });
    }
}

