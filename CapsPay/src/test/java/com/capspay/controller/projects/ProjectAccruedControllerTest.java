package com.capspay.controller.projects;

import com.capspay.dto.projects.ProjectAccruedDto;
import com.capspay.service.projects.ProjectAccruedService;
import com.capspay.utils.ResponseList;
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

    @Test
    void getProjectProjectAccruedListSuccess() throws Exception {
        List<ProjectAccruedDto> mockList = new ArrayList<>();
        ProjectAccruedDto dto = new ProjectAccruedDto();
        dto.setProjectId("100");
        dto.setTotal(1);
        mockList.add(dto);

        ProjectAccruedDto totalDto = new ProjectAccruedDto();
        totalDto.setTotal(1);
        mockList.add(totalDto);

        when(projectAccruedService.getProjectProjectAccruedList(anyInt(), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<ProjectAccruedDto> result = controller.getProjectProjectAccruedList(
                100, "2024-01-01", "2024-12-31", 1, "false", "", "projectId", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void payOutBatchSuccess() throws Exception {
        when(projectAccruedService.payOutBatch(anyInt(), anyInt(), anyInt(),
                anyString(), anyString(), anyInt())).thenReturn(1);

        Integer result = controller.payOutBatch(1, 100, 200, "2024-01-01", "2024-12-31", 1);

        assertNotNull(result);
        assertEquals(1, result);
    }
}
