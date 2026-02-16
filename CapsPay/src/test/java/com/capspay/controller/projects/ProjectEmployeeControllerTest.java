package com.capspay.controller.projects;

import com.capspay.utils.ResponseList;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.service.projects.ProjectEmployeeService;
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


    @Test
    void testMultipleControllerInstances() {
        ProjectEmployeeController controller1 = new ProjectEmployeeController();
        ProjectEmployeeController controller2 = new ProjectEmployeeController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void verifyServiceInjection() {
        assertNotNull(projectEmployeeService);
        verifyNoInteractions(projectEmployeeService);
    }

    @Test
    void testServiceSetterWithNull() {
        assertDoesNotThrow(() -> controller.setProjectEmployeeService(null));
    }

    @Test
    void testMultipleSetterCalls() {
        ProjectEmployeeService service1 = mock(ProjectEmployeeService.class);
        ProjectEmployeeService service2 = mock(ProjectEmployeeService.class);

        assertDoesNotThrow(() -> {
            controller.setProjectEmployeeService(service1);
            controller.setProjectEmployeeService(service2);
        });
    }

    @Test
    void getProjectEmployeeListSuccess() throws Exception {
        List<ProjectEmployeeDto> mockList = new ArrayList<>();
        ProjectEmployeeDto dto = new ProjectEmployeeDto();
        dto.setProjectEmployeeId(1);
        mockList.add(dto);

        when(projectEmployeeService.getProjectEmployeeList(anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        ResponseList<List<ProjectEmployeeDto>> result = controller.getProjectEmployeeList(
                100, 1, 0, 10, "projectEmployeeId", "asc", "", 0);

        assertNotNull(result);
        assertNotNull(result.getData());
    }

    @Test
    void getProjectEmployeeSearchByLookUpSuccess() throws Exception {
        List<ProjectEmployeeDto> mockList = new ArrayList<>();
        ProjectEmployeeDto dto = new ProjectEmployeeDto();
        dto.setProjectEmployeeId(1);
        mockList.add(dto);

        when(projectEmployeeService.getProjectEmployeeSearchByLookUp(100, 500))
                .thenReturn(mockList);

        List<ProjectEmployeeDto> result = controller.getProjectEmployeeSearchByLookUp(100, 500);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getProjectEmployeeExpenseListSuccess() throws Exception {
        List<ProjectEmployeeExpenseDto> mockList = new ArrayList<>();
        ProjectEmployeeExpenseDto dto = new ProjectEmployeeExpenseDto();
        dto.setProjectEmployeeExpenseId(1);
        mockList.add(dto);

        when(projectEmployeeService.getProjectEmployeeExpenseList(1, 10))
                .thenReturn(mockList);

        List<ProjectEmployeeExpenseDto> result = controller.getProjectEmployeeExpenseList(1, 10);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getProjectEmployeeOccupationListSuccess() throws Exception {
        List<ProjectEmployeeOccupationDto> mockList = new ArrayList<>();
        ProjectEmployeeOccupationDto dto = new ProjectEmployeeOccupationDto();
        dto.setProjectEmployeeId(1);
        mockList.add(dto);

        when(projectEmployeeService.getProjectEmployeeOccupationList(1))
                .thenReturn(mockList);

        List<ProjectEmployeeOccupationDto> result = controller.getProjectEmployeeOccupationList(1);

        assertNotNull(result);
        assertEquals(1, result.size());
    }
}
