package com.capspay.controller.projects;

import com.capspay.dto.projects.ProjectContractDto;
import com.capspay.service.projects.ProjectContractService;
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
class ProjectContractControllerTest {

    @Mock
    private ProjectContractService projectContractService;

    @InjectMocks
    private ProjectContractController controller;

    @BeforeEach
    void setUp() {
        controller = new ProjectContractController();
        controller.setProjectContractService(projectContractService);
    }

    @Test
    void getProjectContractListSuccess() throws Exception {
        List<ProjectContractDto> mockList = createMockProjectContractList();
        when(projectContractService.getProjectContractList(anyInt()))
                .thenReturn(mockList);

        List<ProjectContractDto> result = controller.getProjectContractList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(projectContractService, times(1)).getProjectContractList(1);
    }

    @Test
    void getProjectContractListWithZeroProjectId() throws Exception {
        List<ProjectContractDto> mockList = Collections.emptyList();
        when(projectContractService.getProjectContractList(eq(0)))
                .thenReturn(mockList);

        List<ProjectContractDto> result = controller.getProjectContractList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectContractListWithNegativeProjectId() throws Exception {
        List<ProjectContractDto> mockList = createMockProjectContractList();
        when(projectContractService.getProjectContractList(eq(-1)))
                .thenReturn(mockList);

        List<ProjectContractDto> result = controller.getProjectContractList(-1);

        assertNotNull(result);
        verify(projectContractService).getProjectContractList(-1);
    }

    @Test
    void getProjectContractListReturnsEmpty() throws Exception {
        when(projectContractService.getProjectContractList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectContractDto> result = controller.getProjectContractList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectContractListThrowsException() throws Exception {
        when(projectContractService.getProjectContractList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getProjectContractList(1));
    }

    @Test
    void saveOrUpdateProjectContractSuccess() throws Exception {
        ProjectContractDto inputDto = createMockProjectContractDto();
        ProjectContractDto savedDto = createMockProjectContractDto();
        savedDto.setProjectContractId(1);

        when(projectContractService.saveOrUpdateProjectContract(any(ProjectContractDto.class)))
                .thenReturn(savedDto);

        ProjectContractDto result = controller.saveOrUpdateProjectContract(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getProjectContractId());
        verify(projectContractService, times(1)).saveOrUpdateProjectContract(any(ProjectContractDto.class));
    }

    @Test
    void saveOrUpdateProjectContractWithNewRecord() throws Exception {
        ProjectContractDto inputDto = createMockProjectContractDto();
        inputDto.setProjectContractId(null);

        when(projectContractService.saveOrUpdateProjectContract(any(ProjectContractDto.class)))
                .thenReturn(inputDto);

        ProjectContractDto result = controller.saveOrUpdateProjectContract(inputDto);

        assertNotNull(result);
        verify(projectContractService).saveOrUpdateProjectContract(any(ProjectContractDto.class));
    }

    @Test
    void saveOrUpdateProjectContractWithExistingRecord() throws Exception {
        ProjectContractDto inputDto = createMockProjectContractDto();
        inputDto.setProjectContractId(100);

        when(projectContractService.saveOrUpdateProjectContract(any(ProjectContractDto.class)))
                .thenReturn(inputDto);

        ProjectContractDto result = controller.saveOrUpdateProjectContract(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getProjectContractId());
    }

    @Test
    void saveOrUpdateProjectContractThrowsException() throws Exception {
        ProjectContractDto inputDto = createMockProjectContractDto();
        when(projectContractService.saveOrUpdateProjectContract(any(ProjectContractDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateProjectContract(inputDto));
    }

    @Test
    void saveOrUpdateProjectContractWithNullValues() throws Exception {
        ProjectContractDto inputDto = new ProjectContractDto();
        when(projectContractService.saveOrUpdateProjectContract(any(ProjectContractDto.class)))
                .thenReturn(inputDto);

        ProjectContractDto result = controller.saveOrUpdateProjectContract(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateProjectContractVerifyEncoding() throws Exception {
        ProjectContractDto inputDto = createMockProjectContractDto();
        when(projectContractService.saveOrUpdateProjectContract(any(ProjectContractDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateProjectContract(inputDto);

        verify(projectContractService).saveOrUpdateProjectContract(any(ProjectContractDto.class));
    }

    @Test
    void getProjectContractListMultipleCalls() throws Exception {
        List<ProjectContractDto> mockList = createMockProjectContractList();
        when(projectContractService.getProjectContractList(anyInt()))
                .thenReturn(mockList);

        controller.getProjectContractList(1);
        controller.getProjectContractList(2);
        controller.getProjectContractList(3);

        verify(projectContractService, times(3)).getProjectContractList(anyInt());
    }

    @Test
    void getProjectContractListWithLargeProjectId() throws Exception {
        List<ProjectContractDto> mockList = createMockProjectContractList();
        when(projectContractService.getProjectContractList(eq(Integer.MAX_VALUE)))
                .thenReturn(mockList);

        List<ProjectContractDto> result = controller.getProjectContractList(Integer.MAX_VALUE);

        assertNotNull(result);
        verify(projectContractService).getProjectContractList(Integer.MAX_VALUE);
    }

    @Test
    void saveOrUpdateProjectContractBulkOperations() throws Exception {
        ProjectContractDto inputDto1 = createMockProjectContractDto();
        ProjectContractDto inputDto2 = createMockProjectContractDto();
        ProjectContractDto inputDto3 = createMockProjectContractDto();

        when(projectContractService.saveOrUpdateProjectContract(any(ProjectContractDto.class)))
                .thenReturn(inputDto1, inputDto2, inputDto3);

        controller.saveOrUpdateProjectContract(inputDto1);
        controller.saveOrUpdateProjectContract(inputDto2);
        controller.saveOrUpdateProjectContract(inputDto3);

        verify(projectContractService, times(3)).saveOrUpdateProjectContract(any(ProjectContractDto.class));
    }

    @Test
    void setProjectContractServiceTest() {
        ProjectContractService newService = mock(ProjectContractService.class);
        controller.setProjectContractService(newService);
        assertDoesNotThrow(() -> controller.setProjectContractService(newService));
    }

    @Test
    void getProjectContractListWithLargeResultSet() throws Exception {
        List<ProjectContractDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            ProjectContractDto dto = new ProjectContractDto();
            dto.setProjectContractId(i);
            largeList.add(dto);
        }
        when(projectContractService.getProjectContractList(anyInt()))
                .thenReturn(largeList);

        List<ProjectContractDto> result = controller.getProjectContractList(1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateProjectContractServiceReturnsNull() throws Exception {
        ProjectContractDto inputDto = createMockProjectContractDto();
        when(projectContractService.saveOrUpdateProjectContract(any(ProjectContractDto.class)))
                .thenReturn(null);

        ProjectContractDto result = controller.saveOrUpdateProjectContract(inputDto);

        assertNull(result);
    }

    @Test
    void getProjectContractListServiceReturnsNull() throws Exception {
        when(projectContractService.getProjectContractList(anyInt()))
                .thenReturn(null);

        List<ProjectContractDto> result = controller.getProjectContractList(1);

        assertNull(result);
    }

    private List<ProjectContractDto> createMockProjectContractList() {
        List<ProjectContractDto> list = new ArrayList<>();
        list.add(createMockProjectContractDto());

        ProjectContractDto dto2 = createMockProjectContractDto();
        dto2.setProjectContractId(2);
        list.add(dto2);

        return list;
    }

    private ProjectContractDto createMockProjectContractDto() {
        ProjectContractDto dto = new ProjectContractDto();
        dto.setProjectContractId(1);
        dto.setProjectId(100);
        dto.setContractId(50);
        return dto;
    }
}

