package com.capspay.controller.projects;

import com.capspay.dto.combo.XMLContractTypeComboDto;
import com.capspay.dto.projects.ProjectBenefitGroupDto;
import com.capspay.service.projects.ProjectBenefitGroupService;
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
class ProjectBenefitGroupControllerTest {

    @Mock
    private ProjectBenefitGroupService projectBenefitGroupService;

    @InjectMocks
    private ProjectBenefitGroupController controller;


    @Test
    void getProjectBenefitGroupListSuccess() throws Exception {
        List<ProjectBenefitGroupDto> mockList = createMockProjectBenefitGroupList();
        when(projectBenefitGroupService.getProjectBenefitGroupList(anyInt()))
                .thenReturn(mockList);

        List<ProjectBenefitGroupDto> result = controller.getProjectBenefitGroupList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(projectBenefitGroupService, times(1)).getProjectBenefitGroupList(1);
    }

    @Test
    void getProjectBenefitGroupListReturnsEmpty() throws Exception {
        when(projectBenefitGroupService.getProjectBenefitGroupList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectBenefitGroupDto> result = controller.getProjectBenefitGroupList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectBenefitGroupListThrowsException() throws Exception {
        when(projectBenefitGroupService.getProjectBenefitGroupList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getProjectBenefitGroupList(1));
    }

    @Test
    void saveOrUpdateProjectBenefitGroupSuccess() throws Exception {
        ProjectBenefitGroupDto inputDto = createMockProjectBenefitGroupDto();
        ProjectBenefitGroupDto savedDto = createMockProjectBenefitGroupDto();
        savedDto.setProjectBenefitGroupId(1);

        when(projectBenefitGroupService.saveOrUpdateProjectBenefitGroup(any(ProjectBenefitGroupDto.class)))
                .thenReturn(savedDto);

        ProjectBenefitGroupDto result = controller.saveOrUpdateProjectBenefitGroup(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getProjectBenefitGroupId());
        verify(projectBenefitGroupService, times(1)).saveOrUpdateProjectBenefitGroup(any(ProjectBenefitGroupDto.class));
    }

    @Test
    void saveOrUpdateProjectBenefitGroupThrowsException() throws Exception {
        ProjectBenefitGroupDto inputDto = createMockProjectBenefitGroupDto();
        when(projectBenefitGroupService.saveOrUpdateProjectBenefitGroup(any(ProjectBenefitGroupDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateProjectBenefitGroup(inputDto));
    }

    @Test
    void getXMLContractTypeListSuccess() throws Exception {
        List<XMLContractTypeComboDto> mockList = createMockXMLContractTypeList();
        when(projectBenefitGroupService.getXMLContractTypeList(anyInt()))
                .thenReturn(mockList);

        List<XMLContractTypeComboDto> result = controller.getXMLContractTypeList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(projectBenefitGroupService, times(1)).getXMLContractTypeList(1);
    }

    @Test
    void getXMLContractTypeListWithNullProjectId() throws Exception {
        List<XMLContractTypeComboDto> mockList = createMockXMLContractTypeList();
        when(projectBenefitGroupService.getXMLContractTypeList(isNull()))
                .thenReturn(mockList);

        List<XMLContractTypeComboDto> result = controller.getXMLContractTypeList(null);

        assertNotNull(result);
        verify(projectBenefitGroupService).getXMLContractTypeList(isNull());
    }

    @Test
    void getXMLContractTypeListThrowsException() throws Exception {
        when(projectBenefitGroupService.getXMLContractTypeList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getXMLContractTypeList(1));
    }

    @Test
    void getXMLContractTypeSAGANDAFTRAListSuccess() throws Exception {
        List<XMLContractTypeComboDto> mockList = createMockXMLContractTypeList();
        when(projectBenefitGroupService.getXMLContractTypeListFORSAGAFTRA(anyInt()))
                .thenReturn(mockList);

        List<XMLContractTypeComboDto> result = controller.getXMLContractTypeSAGANDAFTRAList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(projectBenefitGroupService, times(1)).getXMLContractTypeListFORSAGAFTRA(1);
    }

    @Test
    void getXMLContractTypeSAGANDAFTRAListWithNullProjectId() throws Exception {
        List<XMLContractTypeComboDto> mockList = createMockXMLContractTypeList();
        when(projectBenefitGroupService.getXMLContractTypeListFORSAGAFTRA(isNull()))
                .thenReturn(mockList);

        List<XMLContractTypeComboDto> result = controller.getXMLContractTypeSAGANDAFTRAList(null);

        assertNotNull(result);
        verify(projectBenefitGroupService).getXMLContractTypeListFORSAGAFTRA(isNull());
    }

    @Test
    void getXMLContractTypeSAGANDAFTRAListThrowsException() throws Exception {
        when(projectBenefitGroupService.getXMLContractTypeListFORSAGAFTRA(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getXMLContractTypeSAGANDAFTRAList(1));
    }

    @Test
    void getProjectBenefitGroupListWithZeroProjectId() throws Exception {
        List<ProjectBenefitGroupDto> mockList = Collections.emptyList();
        when(projectBenefitGroupService.getProjectBenefitGroupList(eq(0)))
                .thenReturn(mockList);

        List<ProjectBenefitGroupDto> result = controller.getProjectBenefitGroupList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateProjectBenefitGroupWithNullValues() throws Exception {
        ProjectBenefitGroupDto inputDto = new ProjectBenefitGroupDto();
        when(projectBenefitGroupService.saveOrUpdateProjectBenefitGroup(any(ProjectBenefitGroupDto.class)))
                .thenReturn(inputDto);

        ProjectBenefitGroupDto result = controller.saveOrUpdateProjectBenefitGroup(inputDto);

        assertNotNull(result);
    }

    @Test
    void getXMLContractTypeListReturnsEmpty() throws Exception {
        when(projectBenefitGroupService.getXMLContractTypeList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<XMLContractTypeComboDto> result = controller.getXMLContractTypeList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getXMLContractTypeSAGANDAFTRAListReturnsEmpty() throws Exception {
        when(projectBenefitGroupService.getXMLContractTypeListFORSAGAFTRA(anyInt()))
                .thenReturn(Collections.emptyList());

        List<XMLContractTypeComboDto> result = controller.getXMLContractTypeSAGANDAFTRAList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectBenefitGroupListMultipleCalls() throws Exception {
        List<ProjectBenefitGroupDto> mockList = createMockProjectBenefitGroupList();
        when(projectBenefitGroupService.getProjectBenefitGroupList(anyInt()))
                .thenReturn(mockList);

        controller.getProjectBenefitGroupList(1);
        controller.getProjectBenefitGroupList(2);
        controller.getProjectBenefitGroupList(3);

        verify(projectBenefitGroupService, times(3)).getProjectBenefitGroupList(anyInt());
    }

    @Test
    void saveOrUpdateProjectBenefitGroupServiceReturnsNull() throws Exception {
        ProjectBenefitGroupDto inputDto = createMockProjectBenefitGroupDto();
        when(projectBenefitGroupService.saveOrUpdateProjectBenefitGroup(any(ProjectBenefitGroupDto.class)))
                .thenReturn(null);

        ProjectBenefitGroupDto result = controller.saveOrUpdateProjectBenefitGroup(inputDto);

        assertNull(result);
    }

    @Test
    void getProjectBenefitGroupListWithNegativeProjectId() throws Exception {
        List<ProjectBenefitGroupDto> mockList = createMockProjectBenefitGroupList();
        when(projectBenefitGroupService.getProjectBenefitGroupList(eq(-1)))
                .thenReturn(mockList);

        List<ProjectBenefitGroupDto> result = controller.getProjectBenefitGroupList(-1);

        assertNotNull(result);
        verify(projectBenefitGroupService).getProjectBenefitGroupList(-1);
    }

    @Test
    void getXMLContractTypeListMultipleCalls() throws Exception {
        List<XMLContractTypeComboDto> mockList = createMockXMLContractTypeList();
        when(projectBenefitGroupService.getXMLContractTypeList(anyInt()))
                .thenReturn(mockList);

        for (int i = 0; i < 5; i++) {
            List<XMLContractTypeComboDto> result = controller.getXMLContractTypeList(i);
            assertNotNull(result);
        }

        verify(projectBenefitGroupService, times(5)).getXMLContractTypeList(anyInt());
    }

    @Test
    void getXMLContractTypeSAGANDAFTRAListMultipleCalls() throws Exception {
        List<XMLContractTypeComboDto> mockList = createMockXMLContractTypeList();
        when(projectBenefitGroupService.getXMLContractTypeListFORSAGAFTRA(anyInt()))
                .thenReturn(mockList);

        for (int i = 0; i < 5; i++) {
            List<XMLContractTypeComboDto> result = controller.getXMLContractTypeSAGANDAFTRAList(i);
            assertNotNull(result);
        }

        verify(projectBenefitGroupService, times(5)).getXMLContractTypeListFORSAGAFTRA(anyInt());
    }

    @Test
    void saveOrUpdateProjectBenefitGroupMultipleUpdates() throws Exception {
        for (int i = 1; i <= 5; i++) {
            ProjectBenefitGroupDto inputDto = createMockProjectBenefitGroupDto();
            inputDto.setProjectBenefitGroupId(i);
            when(projectBenefitGroupService.saveOrUpdateProjectBenefitGroup(any(ProjectBenefitGroupDto.class)))
                    .thenReturn(inputDto);

            ProjectBenefitGroupDto result = controller.saveOrUpdateProjectBenefitGroup(inputDto);
            assertEquals(Integer.valueOf(i), result.getProjectBenefitGroupId());
        }

        verify(projectBenefitGroupService, times(5)).saveOrUpdateProjectBenefitGroup(any(ProjectBenefitGroupDto.class));
    }

    @Test
    void getXMLContractTypeListAndSAGAFTRAListComparison() throws Exception {
        List<XMLContractTypeComboDto> mockList1 = createMockXMLContractTypeList();
        List<XMLContractTypeComboDto> mockList2 = createMockXMLContractTypeList();

        when(projectBenefitGroupService.getXMLContractTypeList(anyInt()))
                .thenReturn(mockList1);
        when(projectBenefitGroupService.getXMLContractTypeListFORSAGAFTRA(anyInt()))
                .thenReturn(mockList2);

        List<XMLContractTypeComboDto> result1 = controller.getXMLContractTypeList(1);
        List<XMLContractTypeComboDto> result2 = controller.getXMLContractTypeSAGANDAFTRAList(1);

        assertNotNull(result1);
        assertNotNull(result2);
        assertEquals(result1.size(), result2.size());
        verify(projectBenefitGroupService).getXMLContractTypeList(1);
        verify(projectBenefitGroupService).getXMLContractTypeListFORSAGAFTRA(1);
    }

    private List<ProjectBenefitGroupDto> createMockProjectBenefitGroupList() {
        List<ProjectBenefitGroupDto> list = new ArrayList<>();
        list.add(createMockProjectBenefitGroupDto());

        ProjectBenefitGroupDto dto2 = createMockProjectBenefitGroupDto();
        dto2.setProjectBenefitGroupId(2);
        list.add(dto2);

        return list;
    }

    private ProjectBenefitGroupDto createMockProjectBenefitGroupDto() {
        ProjectBenefitGroupDto dto = new ProjectBenefitGroupDto();
        dto.setProjectBenefitGroupId(1);
        dto.setProjectId(100);
        return dto;
    }

    private List<XMLContractTypeComboDto> createMockXMLContractTypeList() {
        List<XMLContractTypeComboDto> list = new ArrayList<>();

        XMLContractTypeComboDto dto1 = new XMLContractTypeComboDto();
        dto1.setXmlContractTypeId(1);
        list.add(dto1);

        XMLContractTypeComboDto dto2 = new XMLContractTypeComboDto();
        dto2.setXmlContractTypeId(2);
        list.add(dto2);

        return list;
    }
}

