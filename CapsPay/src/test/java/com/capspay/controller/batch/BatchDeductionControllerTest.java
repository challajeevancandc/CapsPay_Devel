package com.capspay.controller.batch;

import com.capspay.dto.batch.BatchDeductionDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.service.batch.BatchDeductionService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class BatchDeductionControllerTest {

    @Mock
    private BatchDeductionService batchDeductionService;

    @InjectMocks
    private BatchDeductionController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getDeductionTypeComboListSuccess() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("test", 1, 1, 1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(batchDeductionService, times(1)).getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void getDeductionTypeComboListWithNullLookup() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(isNull(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList(null, 1, 1, 1, 1);

        assertNotNull(result);
        verify(batchDeductionService, times(1)).getDeductionTypeComboList(isNull(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void getDeductionTypeComboListWithEmptyLookup() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(eq(""), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("", 1, 1, 1, 1);

        assertNotNull(result);
    }

    @Test
    void getDeductionTypeComboListWithNullParameters() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(anyString(), isNull(), isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("test", null, null, null, null);

        assertNotNull(result);
    }

    @Test
    void getDeductionTypeComboListEmptyResult() throws Exception {
        when(batchDeductionService.getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("test", 1, 1, 1, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getDeductionTypeComboListNullResult() throws Exception {
        when(batchDeductionService.getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(null);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("test", 1, 1, 1, 1);

        assertNull(result);
    }

    @Test
    void getDeductionTypeComboListThrowsException() throws Exception {
        when(batchDeductionService.getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getDeductionTypeComboList("test", 1, 1, 1, 1));
    }

    @Test
    void getDeductionTypeComboListWithSpecialCharacters() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("<script>alert('test')</script>", 1, 1, 1, 1);

        assertNotNull(result);
    }

    @Test
    void getBatchDeductionListSuccess() throws Exception {
        List<BatchDeductionDto> mockList = createMockBatchDeductionList();
        when(batchDeductionService.getBatchDeductionList(anyLong()))
                .thenReturn(mockList);

        List<BatchDeductionDto> result = controller.getBatchDeductionList(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(batchDeductionService, times(1)).getBatchDeductionList(1L);
    }

    @Test
    void getBatchDeductionListWithZeroBatchId() throws Exception {
        List<BatchDeductionDto> mockList = Collections.emptyList();
        when(batchDeductionService.getBatchDeductionList(eq(0L)))
                .thenReturn(mockList);

        List<BatchDeductionDto> result = controller.getBatchDeductionList(0L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchDeductionListWithNegativeBatchId() throws Exception {
        List<BatchDeductionDto> mockList = Collections.emptyList();
        when(batchDeductionService.getBatchDeductionList(eq(-1L)))
                .thenReturn(mockList);

        List<BatchDeductionDto> result = controller.getBatchDeductionList(-1L);

        assertNotNull(result);
    }

    @Test
    void getBatchDeductionListEmptyResult() throws Exception {
        when(batchDeductionService.getBatchDeductionList(anyLong()))
                .thenReturn(Collections.emptyList());

        List<BatchDeductionDto> result = controller.getBatchDeductionList(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchDeductionListNullResult() throws Exception {
        when(batchDeductionService.getBatchDeductionList(anyLong()))
                .thenReturn(null);

        List<BatchDeductionDto> result = controller.getBatchDeductionList(1L);

        assertNull(result);
    }

    @Test
    void getBatchDeductionListThrowsException() throws Exception {
        when(batchDeductionService.getBatchDeductionList(anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchDeductionList(1L));
    }

    @Test
    void saveOrUpdateBatchDeductionCreateSuccess() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        inputDto.setBatchDeductionId(null);

        BatchDeductionDto savedDto = createMockBatchDeductionDto();
        savedDto.setBatchDeductionId(100);

        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(savedDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchDeductionId());
        verify(batchDeductionService, times(1)).saveOrUpdateBatchDeduction(any(BatchDeductionDto.class));
    }

    @Test
    void saveOrUpdateBatchDeductionUpdateSuccess() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        inputDto.setBatchDeductionId(100);

        BatchDeductionDto savedDto = createMockBatchDeductionDto();
        savedDto.setBatchDeductionId(100);

        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(savedDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchDeductionId());
    }

    @Test
    void saveOrUpdateBatchDeductionNullResult() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(null);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNull(result);
    }

    @Test
    void saveOrUpdateBatchDeductionThrowsException() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchDeduction(inputDto));
    }

    @Test
    void saveOrUpdateBatchDeductionWithNullBatchId() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        inputDto.setBatchId(null);

        BatchDeductionDto savedDto = createMockBatchDeductionDto();
        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(savedDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchDeductionWithZeroCalculateRate() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        inputDto.setCalculateRate(BigDecimal.ZERO);

        BatchDeductionDto savedDto = createMockBatchDeductionDto();
        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(savedDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchDeductionWithNegativeCalculateRate() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        inputDto.setCalculateRate(new BigDecimal("-100.00"));

        BatchDeductionDto savedDto = createMockBatchDeductionDto();
        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(savedDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
    }

    @Test
    void getBatchStatusByIdSuccess() throws Exception {
        when(batchDeductionService.getBatchStatusById(anyLong()))
                .thenReturn("ACTIVE");

        String result = controller.getBatchStatusById(1L);

        assertEquals("ACTIVE", result);
        verify(batchDeductionService, times(1)).getBatchStatusById(1L);
    }

    @Test
    void getBatchStatusByIdNullResult() throws Exception {
        when(batchDeductionService.getBatchStatusById(anyLong()))
                .thenReturn(null);

        String result = controller.getBatchStatusById(1L);

        assertNull(result);
    }

    @Test
    void getBatchStatusByIdEmptyResult() throws Exception {
        when(batchDeductionService.getBatchStatusById(anyLong()))
                .thenReturn("");

        String result = controller.getBatchStatusById(1L);

        assertEquals("", result);
    }

    @Test
    void getBatchStatusByIdThrowsException() throws Exception {
        when(batchDeductionService.getBatchStatusById(anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchStatusById(1L));
    }

    @Test
    void getBatchStatusByIdWithZeroBatchId() throws Exception {
        when(batchDeductionService.getBatchStatusById(eq(0L)))
                .thenReturn(null);

        String result = controller.getBatchStatusById(0L);

        assertNull(result);
    }

    @Test
    void setBatchDeductionServiceWorks() {
        BatchDeductionService newService = mock(BatchDeductionService.class);
        controller.setBatchDeductionService(newService);
        assertNotNull(controller);
    }

    @Test
    void getDeductionTypeComboListWithAllFlagsZero() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(anyString(), eq(0), eq(0), eq(0), eq(0)))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("test", 0, 0, 0, 0);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchDeductionWithSpecialCharacters() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        inputDto.setDeductionDate("<script>alert('test')</script>");

        BatchDeductionDto savedDto = createMockBatchDeductionDto();
        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(savedDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
    }

    private List<DeductionTypeDto> createMockDeductionTypeList() {
        List<DeductionTypeDto> list = new ArrayList<>();

        DeductionTypeDto dto1 = new DeductionTypeDto();
        dto1.setDeductionTypeId(1);
        dto1.setDeductionType("Federal Tax");

        DeductionTypeDto dto2 = new DeductionTypeDto();
        dto2.setDeductionTypeId(2);
        dto2.setDeductionType("State Tax");

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private List<BatchDeductionDto> createMockBatchDeductionList() {
        List<BatchDeductionDto> list = new ArrayList<>();

        BatchDeductionDto dto1 = createMockBatchDeductionDto();
        dto1.setBatchDeductionId(1);

        BatchDeductionDto dto2 = createMockBatchDeductionDto();
        dto2.setBatchDeductionId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private BatchDeductionDto createMockBatchDeductionDto() {
        BatchDeductionDto dto = new BatchDeductionDto();
        dto.setBatchDeductionId(1);
        dto.setBatchId(100L);
        dto.setDeductionTypeId(1);
        dto.setCalculateRate(new BigDecimal("50.00"));
        dto.setDeductionDate("2024-01-01");
        return dto;
    }
}

