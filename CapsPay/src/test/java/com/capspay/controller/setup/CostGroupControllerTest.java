package com.capspay.controller.setup;

import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;
import com.capspay.service.setup.CostGroupService;
import com.capspay.utils.ResponseList;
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
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class CostGroupControllerTest {

    @Mock
    private CostGroupService costGroupService;

    @InjectMocks
    private CostGroupController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getCostGroupListSuccess() throws Exception {
        List<CostGroupDto> mockList = createMockCostGroupList();
        when(costGroupService.getCostGroupList(anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(costGroupService.getTotalCostGroup(anyInt(), anyString()))
                .thenReturn(2);

        ResponseList<List<CostGroupDto>> result = controller.getCostGroupList(1, 1, 0, 10, "col", "asc", "filter");

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(2, result.getTotal());
        verify(costGroupService, times(1)).getCostGroupList(anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString());
    }

    @Test
    void getCostGroupListWithNullFilter() throws Exception {
        List<CostGroupDto> mockList = createMockCostGroupList();
        when(costGroupService.getCostGroupList(anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), any()))
                .thenReturn(mockList);
        when(costGroupService.getTotalCostGroup(anyInt(), any()))
                .thenReturn(2);

        ResponseList<List<CostGroupDto>> result = controller.getCostGroupList(1, 1, 0, 10, "col", "asc", null);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void getCostGroupListThrowsException() throws Exception {
        when(costGroupService.getCostGroupList(anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        ResponseList<List<CostGroupDto>> result = controller.getCostGroupList(1, 1, 0, 10, "col", "asc", "filter");

        assertNotNull(result);
        assertFalse(result.getSuccess());
        assertEquals(0, result.getTotal());
    }

    @Test
    void saveOrUpdateCostGroupSuccess() throws Exception {
        CostGroupDto dto = createMockCostGroupDto();
        when(costGroupService.saveOrUpdateCostGroup(any(CostGroupDto.class)))
                .thenReturn(dto);

        CostGroupDto result = controller.saveOrUpdateCostGroup(dto);

        assertNotNull(result);
        verify(costGroupService, times(1)).saveOrUpdateCostGroup(any(CostGroupDto.class));
    }

    @Test
    void saveOrUpdateCostGroupThrowsException() throws Exception {
        CostGroupDto dto = createMockCostGroupDto();
        when(costGroupService.saveOrUpdateCostGroup(any(CostGroupDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateCostGroup(dto));
    }

    @Test
    void getCostGroupComboListSuccess() throws Exception {
        List<CostGroupComboDto> mockList = createMockCostGroupComboList();
        when(costGroupService.getCostGroupComboList(anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<CostGroupComboDto> result = controller.getCostGroupComboList(1, "GROUP1", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(costGroupService, times(1)).getCostGroupComboList(anyInt(), anyString(), anyInt());
    }

    @Test
    void getCostGroupComboListEmptyResult() throws Exception {
        when(costGroupService.getCostGroupComboList(anyInt(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<CostGroupComboDto> result = controller.getCostGroupComboList(1, "GROUP1", 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCostGroupComboListThrowsException() throws Exception {
        when(costGroupService.getCostGroupComboList(anyInt(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getCostGroupComboList(1, "GROUP1", 1));
    }

    @Test
    void getCostGroupListWithDifferentPagination() throws Exception {
        List<CostGroupDto> mockList = createMockCostGroupList();
        when(costGroupService.getCostGroupList(eq(1), eq(2), eq(20), eq(20), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(costGroupService.getTotalCostGroup(eq(1), anyString()))
                .thenReturn(50);

        ResponseList<List<CostGroupDto>> result = controller.getCostGroupList(1, 2, 20, 20, "costGroup", "desc", "");

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(50, result.getTotal());
    }

    @Test
    void getCostGroupListMultipleCalls() throws Exception {
        List<CostGroupDto> mockList = createMockCostGroupList();
        when(costGroupService.getCostGroupList(anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(costGroupService.getTotalCostGroup(anyInt(), anyString()))
                .thenReturn(2);

        controller.getCostGroupList(1, 1, 0, 10, "col", "asc", "filter1");
        controller.getCostGroupList(2, 1, 0, 10, "col", "asc", "filter2");

        verify(costGroupService, times(2)).getCostGroupList(anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString());
        verify(costGroupService, times(2)).getTotalCostGroup(anyInt(), anyString());
    }

    private List<CostGroupDto> createMockCostGroupList() {
        List<CostGroupDto> list = new ArrayList<>();

        CostGroupDto dto1 = new CostGroupDto();
        dto1.setCostGroupId(1);
        list.add(dto1);

        CostGroupDto dto2 = new CostGroupDto();
        dto2.setCostGroupId(2);
        list.add(dto2);

        return list;
    }

    private CostGroupDto createMockCostGroupDto() {
        CostGroupDto dto = new CostGroupDto();
        dto.setCostGroupId(1);
        dto.setEorId(1);
        return dto;
    }

    private List<CostGroupComboDto> createMockCostGroupComboList() {
        List<CostGroupComboDto> list = new ArrayList<>();
        list.add(new CostGroupComboDto());
        list.add(new CostGroupComboDto());
        return list;
    }
}
