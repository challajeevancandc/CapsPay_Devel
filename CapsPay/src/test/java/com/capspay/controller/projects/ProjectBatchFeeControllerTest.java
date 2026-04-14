package com.capspay.controller.projects;

import com.capspay.dto.projects.ProjectBatchFeeDto;
import com.capspay.service.projects.ProjectBatchFeeService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProjectBatchFeeControllerTest {

    @Mock
    private ProjectBatchFeeService projectBatchFeeService;

    @InjectMocks
    private ProjectBatchFeeController controller;

    @BeforeEach
    void setUp() {
        controller = new ProjectBatchFeeController();
        controller.setProjectBatchFeeService(projectBatchFeeService);
    }

    @Test
    void getProjectBatchFeeListSuccess() throws Exception {
        List<ProjectBatchFeeDto> mockList = createMockProjectBatchFeeList();
        when(projectBatchFeeService.getProjectBatchFeeList(anyInt()))
                .thenReturn(mockList);

        List<ProjectBatchFeeDto> result = controller.getProjectBatchFeeList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(projectBatchFeeService, times(1)).getProjectBatchFeeList(1);
    }

    @Test
    void getProjectBatchFeeListWithZeroProjectId() throws Exception {
        List<ProjectBatchFeeDto> mockList = Collections.emptyList();
        when(projectBatchFeeService.getProjectBatchFeeList(eq(0)))
                .thenReturn(mockList);

        List<ProjectBatchFeeDto> result = controller.getProjectBatchFeeList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectBatchFeeListWithNegativeProjectId() throws Exception {
        List<ProjectBatchFeeDto> mockList = createMockProjectBatchFeeList();
        when(projectBatchFeeService.getProjectBatchFeeList(eq(-1)))
                .thenReturn(mockList);

        List<ProjectBatchFeeDto> result = controller.getProjectBatchFeeList(-1);

        assertNotNull(result);
        verify(projectBatchFeeService).getProjectBatchFeeList(-1);
    }

    @Test
    void getProjectBatchFeeListReturnsEmpty() throws Exception {
        when(projectBatchFeeService.getProjectBatchFeeList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectBatchFeeDto> result = controller.getProjectBatchFeeList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectBatchFeeListThrowsException() throws Exception {
        when(projectBatchFeeService.getProjectBatchFeeList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getProjectBatchFeeList(1));
    }

    @Test
    void saveOrUpdateProjectBatchFeeSuccess() throws Exception {
        ProjectBatchFeeDto inputDto = createMockProjectBatchFeeDto();
        ProjectBatchFeeDto savedDto = createMockProjectBatchFeeDto();
        savedDto.setProjectBatchFeeId(1);

        when(projectBatchFeeService.saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class)))
                .thenReturn(savedDto);

        ProjectBatchFeeDto result = controller.saveOrUpdateProjectBatchFee(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getProjectBatchFeeId());
        verify(projectBatchFeeService, times(1)).saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class));
    }

    @Test
    void saveOrUpdateProjectBatchFeeWithNewRecord() throws Exception {
        ProjectBatchFeeDto inputDto = createMockProjectBatchFeeDto();
        inputDto.setProjectBatchFeeId(null);

        when(projectBatchFeeService.saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class)))
                .thenReturn(inputDto);

        ProjectBatchFeeDto result = controller.saveOrUpdateProjectBatchFee(inputDto);

        assertNotNull(result);
        verify(projectBatchFeeService).saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class));
    }

    @Test
    void saveOrUpdateProjectBatchFeeWithExistingRecord() throws Exception {
        ProjectBatchFeeDto inputDto = createMockProjectBatchFeeDto();
        inputDto.setProjectBatchFeeId(100);

        when(projectBatchFeeService.saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class)))
                .thenReturn(inputDto);

        ProjectBatchFeeDto result = controller.saveOrUpdateProjectBatchFee(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getProjectBatchFeeId());
    }

    @Test
    void saveOrUpdateProjectBatchFeeThrowsException() throws Exception {
        ProjectBatchFeeDto inputDto = createMockProjectBatchFeeDto();
        when(projectBatchFeeService.saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateProjectBatchFee(inputDto));
    }

    @Test
    void saveOrUpdateProjectBatchFeeWithNullValues() throws Exception {
        ProjectBatchFeeDto inputDto = new ProjectBatchFeeDto();
        when(projectBatchFeeService.saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class)))
                .thenReturn(inputDto);

        ProjectBatchFeeDto result = controller.saveOrUpdateProjectBatchFee(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateProjectBatchFeeVerifyEncoding() throws Exception {
        ProjectBatchFeeDto inputDto = createMockProjectBatchFeeDto();
        when(projectBatchFeeService.saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateProjectBatchFee(inputDto);

        verify(projectBatchFeeService).saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class));
    }

    @Test
    void getProjectBatchFeeListMultipleCalls() throws Exception {
        List<ProjectBatchFeeDto> mockList = createMockProjectBatchFeeList();
        when(projectBatchFeeService.getProjectBatchFeeList(anyInt()))
                .thenReturn(mockList);

        controller.getProjectBatchFeeList(1);
        controller.getProjectBatchFeeList(2);
        controller.getProjectBatchFeeList(3);

        verify(projectBatchFeeService, times(3)).getProjectBatchFeeList(anyInt());
    }

    @Test
    void getProjectBatchFeeListWithLargeProjectId() throws Exception {
        List<ProjectBatchFeeDto> mockList = createMockProjectBatchFeeList();
        when(projectBatchFeeService.getProjectBatchFeeList(eq(Integer.MAX_VALUE)))
                .thenReturn(mockList);

        List<ProjectBatchFeeDto> result = controller.getProjectBatchFeeList(Integer.MAX_VALUE);

        assertNotNull(result);
        verify(projectBatchFeeService).getProjectBatchFeeList(Integer.MAX_VALUE);
    }

    @Test
    void saveOrUpdateProjectBatchFeeBulkOperations() throws Exception {
        ProjectBatchFeeDto inputDto1 = createMockProjectBatchFeeDto();
        ProjectBatchFeeDto inputDto2 = createMockProjectBatchFeeDto();
        ProjectBatchFeeDto inputDto3 = createMockProjectBatchFeeDto();

        when(projectBatchFeeService.saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class)))
                .thenReturn(inputDto1, inputDto2, inputDto3);

        controller.saveOrUpdateProjectBatchFee(inputDto1);
        controller.saveOrUpdateProjectBatchFee(inputDto2);
        controller.saveOrUpdateProjectBatchFee(inputDto3);

        verify(projectBatchFeeService, times(3)).saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class));
    }

    @Test
    void setProjectBatchFeeServiceTest() {
        ProjectBatchFeeService newService = mock(ProjectBatchFeeService.class);
        controller.setProjectBatchFeeService(newService);
        assertDoesNotThrow(() -> controller.setProjectBatchFeeService(newService));
    }

    @Test
    void getProjectBatchFeeListWithLargeResultSet() throws Exception {
        List<ProjectBatchFeeDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            ProjectBatchFeeDto dto = new ProjectBatchFeeDto();
            dto.setProjectBatchFeeId(i);
            largeList.add(dto);
        }
        when(projectBatchFeeService.getProjectBatchFeeList(anyInt()))
                .thenReturn(largeList);

        List<ProjectBatchFeeDto> result = controller.getProjectBatchFeeList(1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateProjectBatchFeeServiceReturnsNull() throws Exception {
        ProjectBatchFeeDto inputDto = createMockProjectBatchFeeDto();
        when(projectBatchFeeService.saveOrUpdateProjectBatchFee(any(ProjectBatchFeeDto.class)))
                .thenReturn(null);

        ProjectBatchFeeDto result = controller.saveOrUpdateProjectBatchFee(inputDto);

        assertNull(result);
    }

    private List<ProjectBatchFeeDto> createMockProjectBatchFeeList() {
        List<ProjectBatchFeeDto> list = new ArrayList<>();
        list.add(createMockProjectBatchFeeDto());

        ProjectBatchFeeDto dto2 = createMockProjectBatchFeeDto();
        dto2.setProjectBatchFeeId(2);
        list.add(dto2);

        return list;
    }

    private ProjectBatchFeeDto createMockProjectBatchFeeDto() {
        ProjectBatchFeeDto dto = new ProjectBatchFeeDto();
        dto.setProjectBatchFeeId(1);
        dto.setProjectId(100);
        return dto;
    }
}

