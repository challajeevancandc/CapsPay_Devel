package com.capspay.controller.projects;

import com.capspay.service.projects.ProjectEmployeeService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProjectEmployeeControllerTest {

    @Mock
    private ProjectEmployeeService projectEmployeeService;

    @InjectMocks
    private ProjectEmployeeController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setProjectEmployeeServiceTest() {
        ProjectEmployeeService newService = mock(ProjectEmployeeService.class);
        assertDoesNotThrow(() -> controller.setProjectEmployeeService(newService));
    }

    @Test
    void testProjectEmployeeControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(projectEmployeeService);
    }

    @Test
    void testControllerType() {
        assertTrue(controller instanceof ProjectEmployeeController);
    }
}

