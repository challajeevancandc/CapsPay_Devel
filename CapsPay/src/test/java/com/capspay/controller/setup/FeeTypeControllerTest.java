package com.capspay.controller.setup;

import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;
import com.capspay.dto.setup.FeeWorkersCompensationDto;
import com.capspay.service.setup.FeeTypeService;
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
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class FeeTypeControllerTest {

    @Mock
    private FeeTypeService feeTypeService;

    @InjectMocks
    private FeeTypeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getFeeTypeListSuccess() throws Exception {
        List<FeeTypeDto> mockList = createMockFeeTypeList();
        when(feeTypeService.getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(feeTypeService.getTotalFeeType(anyString())).thenReturn(2);

        ResponseList<List<FeeTypeDto>> result = controller.getFeeTypeList(1, 0, 10, "feeType", "ASC", "");

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(2, result.getTotal());
        assertNotNull(result.getData());
        verify(feeTypeService, times(1)).getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString());
        verify(feeTypeService, times(1)).getTotalFeeType(anyString());
    }

    @Test
    void getFeeTypeListEmptyResult() throws Exception {
        when(feeTypeService.getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(Collections.emptyList());
        when(feeTypeService.getTotalFeeType(anyString())).thenReturn(0);

        ResponseList<List<FeeTypeDto>> result = controller.getFeeTypeList(1, 0, 10, "feeType", "ASC", "");

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(0, result.getTotal());
    }

    @Test
    void getFeeTypeListThrowsException() throws Exception {
        when(feeTypeService.getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Database error"));

        ResponseList<List<FeeTypeDto>> result = controller.getFeeTypeList(1, 0, 10, "feeType", "ASC", "");

        assertNotNull(result);
        assertFalse(result.getSuccess());
        assertEquals(0, result.getTotal());
        assertNull(result.getData());
    }

    @Test
    void getFeeTypeListWithNullFilter() throws Exception {
        List<FeeTypeDto> mockList = createMockFeeTypeList();
        when(feeTypeService.getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), isNull()))
                .thenReturn(mockList);
        when(feeTypeService.getTotalFeeType(isNull())).thenReturn(2);

        ResponseList<List<FeeTypeDto>> result = controller.getFeeTypeList(1, 0, 10, "feeType", "ASC", null);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void getFeeTypeListWithFilter() throws Exception {
        List<FeeTypeDto> mockList = createMockFeeTypeList();
        when(feeTypeService.getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(feeTypeService.getTotalFeeType(anyString())).thenReturn(1);

        ResponseList<List<FeeTypeDto>> result = controller.getFeeTypeList(1, 0, 10, "feeType", "ASC", "Health");

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void saveOrUpdateFeeTypeCreateSuccess() throws Exception {
        FeeTypeDto inputDto = createMockFeeTypeDto();
        inputDto.setFeeTypeId(null);

        FeeTypeDto savedDto = createMockFeeTypeDto();
        savedDto.setFeeTypeId(100);

        when(feeTypeService.saveOrUpdateFeeType(any(FeeTypeDto.class))).thenReturn(savedDto);

        FeeTypeDto result = controller.saveOrUpdateFeeType(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getFeeTypeId());
        verify(feeTypeService, times(1)).saveOrUpdateFeeType(any(FeeTypeDto.class));
    }

    @Test
    void saveOrUpdateFeeTypeUpdateSuccess() throws Exception {
        FeeTypeDto inputDto = createMockFeeTypeDto();
        inputDto.setFeeTypeId(100);

        FeeTypeDto savedDto = createMockFeeTypeDto();
        savedDto.setFeeTypeId(100);

        when(feeTypeService.saveOrUpdateFeeType(any(FeeTypeDto.class))).thenReturn(savedDto);

        FeeTypeDto result = controller.saveOrUpdateFeeType(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getFeeTypeId());
    }

    @Test
    void saveOrUpdateFeeTypeThrowsException() throws Exception {
        FeeTypeDto inputDto = createMockFeeTypeDto();
        when(feeTypeService.saveOrUpdateFeeType(any(FeeTypeDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateFeeType(inputDto));
    }

    @Test
    void saveOrUpdateFeeTypeWithNullFeeTypeId() throws Exception {
        FeeTypeDto inputDto = createMockFeeTypeDto();
        inputDto.setFeeTypeId(null);

        FeeTypeDto savedDto = createMockFeeTypeDto();
        when(feeTypeService.saveOrUpdateFeeType(any(FeeTypeDto.class))).thenReturn(savedDto);

        FeeTypeDto result = controller.saveOrUpdateFeeType(inputDto);

        assertNotNull(result);
    }

    @Test
    void getFeeTypeComboListSuccess() throws Exception {
        List<FeeTypeComboDto> mockList = createMockFeeTypeComboList();
        when(feeTypeService.getFeeTypeComboList(anyString(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<FeeTypeComboDto> result = controller.getFeeTypeComboList("Health", 1, 1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(feeTypeService, times(1)).getFeeTypeComboList(anyString(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void getFeeTypeComboListWithNullParameters() throws Exception {
        List<FeeTypeComboDto> mockList = createMockFeeTypeComboList();
        when(feeTypeService.getFeeTypeComboList(isNull(), isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        List<FeeTypeComboDto> result = controller.getFeeTypeComboList(null, null, null, null);

        assertNotNull(result);
    }

    @Test
    void getFeeTypeComboListEmptyResult() throws Exception {
        when(feeTypeService.getFeeTypeComboList(anyString(), anyInt(), anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<FeeTypeComboDto> result = controller.getFeeTypeComboList("Health", 1, 1, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFeeTypeComboListThrowsException() throws Exception {
        when(feeTypeService.getFeeTypeComboList(anyString(), anyInt(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getFeeTypeComboList("Health", 1, 1, 1));
    }

    @Test
    void getFeeWcCompListSuccess() throws Exception {
        List<FeeWorkersCompensationDto> mockList = createMockFeeWcCompList();
        when(feeTypeService.getFeeWcCompList(anyInt())).thenReturn(mockList);

        List<FeeWorkersCompensationDto> result = controller.getFeeWcCompList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(feeTypeService, times(1)).getFeeWcCompList(anyInt());
    }

    @Test
    void getFeeWcCompListEmptyResult() throws Exception {
        when(feeTypeService.getFeeWcCompList(anyInt())).thenReturn(Collections.emptyList());

        List<FeeWorkersCompensationDto> result = controller.getFeeWcCompList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFeeWcCompListWithNullFeeTypeId() throws Exception {
        List<FeeWorkersCompensationDto> mockList = createMockFeeWcCompList();
        when(feeTypeService.getFeeWcCompList(isNull())).thenReturn(mockList);

        List<FeeWorkersCompensationDto> result = controller.getFeeWcCompList(null);

        assertNotNull(result);
    }

    @Test
    void getFeeWcCompListThrowsException() throws Exception {
        when(feeTypeService.getFeeWcCompList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getFeeWcCompList(1));
    }

    @Test
    void setFeeTypeServiceWorks() {
        FeeTypeService newService = mock(FeeTypeService.class);
        controller.setFeeTypeService(newService);
        assertNotNull(controller);
    }

    @Test
    void getFeeTypeListWithDescendingSort() throws Exception {
        List<FeeTypeDto> mockList = createMockFeeTypeList();
        when(feeTypeService.getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), eq("DESC"), anyString()))
                .thenReturn(mockList);
        when(feeTypeService.getTotalFeeType(anyString())).thenReturn(2);

        ResponseList<List<FeeTypeDto>> result = controller.getFeeTypeList(1, 0, 10, "feeType", "DESC", "");

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void getFeeTypeListWithDifferentPageSize() throws Exception {
        List<FeeTypeDto> mockList = createMockFeeTypeList();
        when(feeTypeService.getFeeTypeList(anyInt(), anyInt(), eq(25), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(feeTypeService.getTotalFeeType(anyString())).thenReturn(2);

        ResponseList<List<FeeTypeDto>> result = controller.getFeeTypeList(1, 0, 25, "feeType", "ASC", "");

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void saveOrUpdateFeeTypeVerifyServiceCall() throws Exception {
        FeeTypeDto inputDto = createMockFeeTypeDto();
        FeeTypeDto savedDto = createMockFeeTypeDto();
        when(feeTypeService.saveOrUpdateFeeType(any(FeeTypeDto.class))).thenReturn(savedDto);

        controller.saveOrUpdateFeeType(inputDto);

        verify(feeTypeService).saveOrUpdateFeeType(any(FeeTypeDto.class));
    }

    @Test
    void getFeeTypeComboListWithAllFlagsZero() throws Exception {
        List<FeeTypeComboDto> mockList = createMockFeeTypeComboList();
        when(feeTypeService.getFeeTypeComboList(anyString(), eq(0), eq(0), eq(0)))
                .thenReturn(mockList);

        List<FeeTypeComboDto> result = controller.getFeeTypeComboList("Health", 0, 0, 0);

        assertNotNull(result);
    }

    @Test
    void getFeeTypeComboListWithSpecialCharacters() throws Exception {
        List<FeeTypeComboDto> mockList = createMockFeeTypeComboList();
        when(feeTypeService.getFeeTypeComboList(anyString(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<FeeTypeComboDto> result = controller.getFeeTypeComboList("<script>alert('test')</script>", 1, 1, 1);

        assertNotNull(result);
    }

    @Test
    void getFeeWcCompListWithZeroFeeTypeId() throws Exception {
        List<FeeWorkersCompensationDto> mockList = createMockFeeWcCompList();
        when(feeTypeService.getFeeWcCompList(eq(0))).thenReturn(mockList);

        List<FeeWorkersCompensationDto> result = controller.getFeeWcCompList(0);

        assertNotNull(result);
    }

    @Test
    void getFeeTypeListMultipleCalls() throws Exception {
        List<FeeTypeDto> mockList = createMockFeeTypeList();
        when(feeTypeService.getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(feeTypeService.getTotalFeeType(anyString())).thenReturn(2);

        controller.getFeeTypeList(1, 0, 10, "feeType", "ASC", "");
        controller.getFeeTypeList(1, 0, 10, "feeType", "ASC", "");

        verify(feeTypeService, times(2)).getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString());
    }

    @Test
    void getFeeTypeListWithLargeDataSet() throws Exception {
        List<FeeTypeDto> mockList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            FeeTypeDto dto = createMockFeeTypeDto();
            dto.setFeeTypeId(i);
            mockList.add(dto);
        }
        when(feeTypeService.getFeeTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(feeTypeService.getTotalFeeType(anyString())).thenReturn(100);

        ResponseList<List<FeeTypeDto>> result = controller.getFeeTypeList(1, 0, 100, "feeType", "ASC", "");

        assertNotNull(result);
        assertEquals(100, result.getTotal());
    }

    private List<FeeTypeDto> createMockFeeTypeList() {
        List<FeeTypeDto> list = new ArrayList<>();

        FeeTypeDto dto1 = createMockFeeTypeDto();
        dto1.setFeeTypeId(1);

        FeeTypeDto dto2 = createMockFeeTypeDto();
        dto2.setFeeTypeId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private FeeTypeDto createMockFeeTypeDto() {
        FeeTypeDto dto = new FeeTypeDto();
        dto.setFeeTypeId(1);
        dto.setFeeType("Health Insurance");
        return dto;
    }

    private List<FeeTypeComboDto> createMockFeeTypeComboList() {
        List<FeeTypeComboDto> list = new ArrayList<>();

        FeeTypeComboDto dto1 = new FeeTypeComboDto();
        dto1.setFeeTypeId(1);
        dto1.setFeeType("Health Insurance");

        FeeTypeComboDto dto2 = new FeeTypeComboDto();
        dto2.setFeeTypeId(2);
        dto2.setFeeType("Dental Insurance");

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private List<FeeWorkersCompensationDto> createMockFeeWcCompList() {
        List<FeeWorkersCompensationDto> list = new ArrayList<>();

        FeeWorkersCompensationDto dto1 = new FeeWorkersCompensationDto();
        dto1.setFeeWorkersCompensationId(1);

        FeeWorkersCompensationDto dto2 = new FeeWorkersCompensationDto();
        dto2.setFeeWorkersCompensationId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }
}

