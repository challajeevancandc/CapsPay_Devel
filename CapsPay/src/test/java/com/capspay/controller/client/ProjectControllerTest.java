package com.capspay.controller.client;

import com.capspay.dto.client.ProjectDto;
import com.capspay.service.client.ProjectService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProjectControllerTest {

    @Mock
    private ProjectService projectService;

    @InjectMocks
    private ProjectController controller;

    @Test
    void saveOrUpdateProjectSuccess() throws Exception {
        ProjectDto mockDto = new ProjectDto();
        mockDto.setProjectId(1);
        mockDto.setProjectName("Test Project");
        mockDto.setDeleted(0);
        mockDto.setPayPeriodStartDate("2024-01-01");
        mockDto.setOriginalSetupDate("2024-01-01");

        when(projectService.saveOrUpdateProject(any(ProjectDto.class)))
                .thenReturn(mockDto);

        ProjectDto result = controller.saveOrUpdateProject(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getProjectId());
        verify(projectService, times(1)).saveOrUpdateProject(any(ProjectDto.class));
    }

    @Test
    void saveOrUpdateProjectThrowsException() throws Exception {
        ProjectDto mockDto = new ProjectDto();
        mockDto.setProjectId(1);
        mockDto.setDeleted(0);

        doThrow(new RuntimeException("Database error"))
                .when(projectService).saveOrUpdateProject(any(ProjectDto.class));

        assertThrows(Exception.class, () -> controller.saveOrUpdateProject(mockDto));
    }

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setProjectServiceTest() {
        ProjectService newService = mock(ProjectService.class);
        assertDoesNotThrow(() -> controller.setProjectService(newService));
    }
}

