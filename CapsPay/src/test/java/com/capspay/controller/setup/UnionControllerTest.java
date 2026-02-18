package com.capspay.controller.setup;

import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.service.setup.UnionService;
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
class UnionControllerTest {

    @Mock
    private UnionService unionService;

    @InjectMocks
    private UnionController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getUnionListSuccess() throws Exception {
        List<UnionDto> mockList = createMockUnionList();
        when(unionService.getUnionList()).thenReturn(mockList);

        List<UnionDto> result = controller.getUnionList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(unionService, times(1)).getUnionList();
    }

    @Test
    void getUnionListEmptyResult() throws Exception {
        when(unionService.getUnionList()).thenReturn(Collections.emptyList());

        List<UnionDto> result = controller.getUnionList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUnionListThrowsException() throws Exception {
        when(unionService.getUnionList()).thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getUnionList());
    }

    @Test
    void saveOrUpdateUnionCreateSuccess() throws Exception {
        UnionDto inputDto = createMockUnionDto();
        inputDto.setUnionLocalId(null);

        UnionDto savedDto = createMockUnionDto();
        savedDto.setUnionLocalId(100);
        savedDto.setUpdateCount(1);

        when(unionService.saveOrUpdateUnion(any(UnionDto.class))).thenReturn(savedDto);

        UnionDto result = controller.saveOrUpdateUnion(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getUnionLocalId());
        assertEquals("", result.getMessage());
        verify(unionService, times(1)).saveOrUpdateUnion(any(UnionDto.class));
    }

    @Test
    void saveOrUpdateUnionUpdateSuccess() throws Exception {
        UnionDto inputDto = createMockUnionDto();
        inputDto.setUnionLocalId(100);

        UnionDto savedDto = createMockUnionDto();
        savedDto.setUnionLocalId(100);
        savedDto.setUpdateCount(2);

        when(unionService.saveOrUpdateUnion(any(UnionDto.class))).thenReturn(savedDto);

        UnionDto result = controller.saveOrUpdateUnion(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getUnionLocalId());
        assertEquals("", result.getMessage());
    }

    @Test
    void saveOrUpdateUnionDuplicateError() throws Exception {
        UnionDto inputDto = createMockUnionDto();
        UnionDto savedDto = createMockUnionDto();
        savedDto.setUpdateCount(-1);

        when(unionService.saveOrUpdateUnion(any(UnionDto.class))).thenReturn(savedDto);

        UnionDto result = controller.saveOrUpdateUnion(inputDto);

        assertNotNull(result);
        assertEquals("The union already exists in the union list - can not add.", result.getMessage());
    }

    @Test
    void saveOrUpdateUnionDeleteWithAssignmentError() throws Exception {
        UnionDto inputDto = createMockUnionDto();
        UnionDto savedDto = createMockUnionDto();
        savedDto.setUpdateCount(-2);

        when(unionService.saveOrUpdateUnion(any(UnionDto.class))).thenReturn(savedDto);

        UnionDto result = controller.saveOrUpdateUnion(inputDto);

        assertNotNull(result);
        assertEquals("Can not delete Union- it is assigned to some employee", result.getMessage());
    }

    @Test
    void saveOrUpdateUnionConcurrencyError() throws Exception {
        UnionDto inputDto = createMockUnionDto();
        UnionDto savedDto = createMockUnionDto();
        savedDto.setUpdateCount(-3);

        when(unionService.saveOrUpdateUnion(any(UnionDto.class))).thenReturn(savedDto);

        UnionDto result = controller.saveOrUpdateUnion(inputDto);

        assertNotNull(result);
        assertEquals("Someone updated the record, Please refresh before doing anything.", result.getMessage());
    }

    @Test
    void saveOrUpdateUnionThrowsException() throws Exception {
        UnionDto inputDto = createMockUnionDto();
        when(unionService.saveOrUpdateUnion(any(UnionDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateUnion(inputDto));
    }

    @Test
    void getUnionComboListSuccess() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(unionService.getUnionComboList(anyString())).thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionComboList("test");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(unionService, times(1)).getUnionComboList(anyString());
    }

    @Test
    void getUnionComboListWithNullFilter() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(unionService.getUnionComboList(isNull())).thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionComboList(null);

        assertNotNull(result);
    }

    @Test
    void getUnionComboListEmptyResult() throws Exception {
        when(unionService.getUnionComboList(anyString())).thenReturn(Collections.emptyList());

        List<UnionComboDto> result = controller.getUnionComboList("test");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUnionComboListThrowsException() throws Exception {
        when(unionService.getUnionComboList(anyString()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getUnionComboList("test"));
    }

    @Test
    void getUnionComboListByContractTypeSuccess() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(unionService.getUnionComboListByContractType(anyString())).thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionComboListByContractType("UNION");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(unionService, times(1)).getUnionComboListByContractType(anyString());
    }

    @Test
    void getUnionComboListByContractTypeEmptyResult() throws Exception {
        when(unionService.getUnionComboListByContractType(anyString()))
                .thenReturn(Collections.emptyList());

        List<UnionComboDto> result = controller.getUnionComboListByContractType("UNION");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUnionComboListByContractTypeThrowsException() throws Exception {
        when(unionService.getUnionComboListByContractType(anyString()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getUnionComboListByContractType("UNION"));
    }

    @Test
    void getUnionComboListForDeductionsSuccess() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(unionService.getUnionComboListForDeductions(anyString())).thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionComboListForDeductions("1");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(unionService, times(1)).getUnionComboListForDeductions(anyString());
    }

    @Test
    void getUnionComboListForDeductionsEmptyResult() throws Exception {
        when(unionService.getUnionComboListForDeductions(anyString()))
                .thenReturn(Collections.emptyList());

        List<UnionComboDto> result = controller.getUnionComboListForDeductions("1");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUnionLocalComboListForTimecardSuccess() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(unionService.getUnionLocalComboListForTimecard(anyInt(), anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionLocalComboListForTimecard(1, 2, 3, "UNION", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(unionService, times(1))
                .getUnionLocalComboListForTimecard(anyInt(), anyInt(), anyInt(), anyString(), anyInt());
    }

    @Test
    void getUnionLocalComboListForTimecardWithNullParams() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(unionService.getUnionLocalComboListForTimecard(isNull(), isNull(), isNull(), anyString(), isNull()))
                .thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionLocalComboListForTimecard(null, null, null, "UNION", null);

        assertNotNull(result);
    }

    @Test
    void getUnionLocalComboListForTimecardThrowsException() throws Exception {
        when(unionService.getUnionLocalComboListForTimecard(anyInt(), anyInt(), anyInt(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getUnionLocalComboListForTimecard(1, 2, 3, "UNION", 1));
    }

    @Test
    void setUnionServiceWorks() {
        UnionService newService = mock(UnionService.class);
        controller.setUnionService(newService);
        assertNotNull(controller);
    }

    @Test
    void saveOrUpdateUnionWithSpecialCharacters() throws Exception {
        UnionDto inputDto = createMockUnionDto();
        inputDto.setUnionLocalId(1);
        inputDto.setUpdateCount(1);

        when(unionService.saveOrUpdateUnion(any(UnionDto.class))).thenReturn(inputDto);

        UnionDto result = controller.saveOrUpdateUnion(inputDto);

        assertNotNull(result);
        verify(unionService).saveOrUpdateUnion(any(UnionDto.class));
    }

    @Test
    void getUnionComboListWithEmptyFilter() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(unionService.getUnionComboList(eq(""))).thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionComboList("");

        assertNotNull(result);
    }

    @Test
    void getUnionComboListByContractTypeWithNullType() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(unionService.getUnionComboListByContractType(isNull())).thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionComboListByContractType(null);

        assertNotNull(result);
    }

    @Test
    void getUnionLocalComboListForTimecardEmptyResult() throws Exception {
        when(unionService.getUnionLocalComboListForTimecard(anyInt(), anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<UnionComboDto> result = controller.getUnionLocalComboListForTimecard(1, 2, 3, "UNION", 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateUnionNullResult() throws Exception {
        UnionDto inputDto = createMockUnionDto();
        when(unionService.saveOrUpdateUnion(any(UnionDto.class))).thenReturn(null);

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateUnion(inputDto));
    }

    @Test
    void getUnionListMultipleCalls() throws Exception {
        List<UnionDto> mockList = createMockUnionList();
        when(unionService.getUnionList()).thenReturn(mockList);

        controller.getUnionList();
        controller.getUnionList();

        verify(unionService, times(2)).getUnionList();
    }

    @Test
    void getUnionComboListForDeductionsWithSpecialCharacters() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(unionService.getUnionComboListForDeductions(anyString())).thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionComboListForDeductions("<script>alert('test')</script>");

        assertNotNull(result);
    }

    private List<UnionDto> createMockUnionList() {
        List<UnionDto> list = new ArrayList<>();

        UnionDto dto1 = createMockUnionDto();
        dto1.setUnionLocalId(1);

        UnionDto dto2 = createMockUnionDto();
        dto2.setUnionLocalId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private UnionDto createMockUnionDto() {
        UnionDto dto = new UnionDto();
        dto.setUnionLocalId(1);
        dto.setUnionId("001");
        dto.setDescription("Test Union");
        dto.setUpdateCount(0);
        return dto;
    }

    private List<UnionComboDto> createMockUnionComboList() {
        List<UnionComboDto> list = new ArrayList<>();

        UnionComboDto dto1 = new UnionComboDto();
        dto1.setUnionLocalId(1);
        dto1.setUnionId("001");

        UnionComboDto dto2 = new UnionComboDto();
        dto2.setUnionLocalId(2);
        dto2.setUnionId("002");

        list.add(dto1);
        list.add(dto2);

        return list;
    }
}

