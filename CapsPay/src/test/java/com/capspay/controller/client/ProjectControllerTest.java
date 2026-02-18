package com.capspay.controller.client;

import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.utils.ResponseList;
import com.capspay.service.client.ProjectService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.List;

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
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void getProjectListSuccess() throws Exception {
        List<ProjectDto> mockList = new ArrayList<>();
        ProjectDto dto = new ProjectDto();
        dto.setProjectId(1);
        dto.setProjectName("Test Project");
        mockList.add(dto);

        when(projectService.getProjectList(anyInt(), nullable(Integer.class), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<ProjectDto>> result = controller.getProjectList(
                1, null, 0, 1, 0, "projectId", "ASC", "");

        assertNotNull(result);
        assertNotNull(result.getData());
    }

    @Test
    void getRecentProjectHeaderComboListByClientIdSuccess() throws Exception {
        List<ProjectHeaderComboDto> mockList = new ArrayList<>();
        ProjectHeaderComboDto dto = new ProjectHeaderComboDto();
        dto.setProjectId(1);
        dto.setProjectName("Test Project");
        mockList.add(dto);

        when(projectService.getRecentProjectHeaderComboListByClientId(1))
                .thenReturn(mockList);

        List<ProjectHeaderComboDto> result = controller.getRecentProjectHeaderComboListByClientId(1);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getCurrentProjectDetailByProjectIdSuccess() throws Exception {
        List<ProjectHeaderComboDto> mockList = new ArrayList<>();
        ProjectHeaderComboDto dto = new ProjectHeaderComboDto();
        dto.setProjectId(1);
        mockList.add(dto);

        when(projectService.getCurrentProjectDetailByProjectId(1))
                .thenReturn(mockList);

        List<ProjectHeaderComboDto> result = controller.getCurrentProjectDetailByProjectId(1);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void turnOffPmLogOnSuccess() throws Exception {
        when(projectService.turnOffPmLogOn(1)).thenReturn(1);

        Integer result = controller.turnOffPmLogOn(1);

        assertNotNull(result);
        assertEquals(1, result);
    }

    @Test
    void getProjectListThrowsException() throws Exception {
        when(projectService.getProjectList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () -> controller.getProjectList(
                1, null, 0, 1, 0, "projectId", "ASC", ""));
    }

    @Test
    void setProjectServiceTest() {
        ProjectService newService = mock(ProjectService.class);
        assertDoesNotThrow(() -> controller.setProjectService(newService));
    }

    @Test
    void testServiceInjection() {
        assertNotNull(projectService);
        verifyNoInteractions(projectService);
    }

    @Test
    void testMultipleInstances() {
        ProjectController controller1 = new ProjectController();
        ProjectController controller2 = new ProjectController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }


    @Test
    void testControllerHashCode() {
        assertNotEquals(0, controller.hashCode());
    }

    @Test
    void testControllerToString() {
        assertNotNull(controller.toString());
    }
}

