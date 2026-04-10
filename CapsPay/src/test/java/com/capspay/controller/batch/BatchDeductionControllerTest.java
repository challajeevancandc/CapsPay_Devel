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

    // ==================== getDeductionTypeComboList Tests ====================

    @Test
    void getDeductionTypeComboListSuccess() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("test", 1, 1, 1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(batchDeductionService, times(1)).getDeductionTypeComboList("test", 1, 1, 1, 1);
    }

    @Test
    void getDeductionTypeComboListWithNullLookup() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(isNull(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList(null, 1, 1, 1, 1);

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
    void getDeductionTypeComboListWithSpecialCharacters() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("<script>alert('xss')</script>", 1, 1, 1, 1);

        assertNotNull(result);
    }

    @Test
    void getDeductionTypeComboListWithDifferentFlags() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(anyString(), eq(0), eq(0), eq(0), eq(0)))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList("test", 0, 0, 0, 0);

        assertNotNull(result);
        verify(batchDeductionService).getDeductionTypeComboList("test", 0, 0, 0, 0);
    }

    // ==================== getBatchDeductionList Tests ====================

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
    void getBatchDeductionListEmptyResult() throws Exception {
        when(batchDeductionService.getBatchDeductionList(anyLong()))
                .thenReturn(Collections.emptyList());

        List<BatchDeductionDto> result = controller.getBatchDeductionList(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchDeductionListThrowsException() throws Exception {
        when(batchDeductionService.getBatchDeductionList(anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchDeductionList(1L));
    }

    @Test
    void getBatchDeductionListWithLargeBatchId() throws Exception {
        List<BatchDeductionDto> mockList = createMockBatchDeductionList();
        when(batchDeductionService.getBatchDeductionList(eq(999999999L)))
                .thenReturn(mockList);

        List<BatchDeductionDto> result = controller.getBatchDeductionList(999999999L);

        assertNotNull(result);
    }

    // ==================== saveOrUpdateBatchDeduction Tests ====================

    @Test
    void saveOrUpdateBatchDeductionSuccess() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        BatchDeductionDto savedDto = createMockBatchDeductionDto();
        savedDto.setBatchDeductionId(1);

        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(savedDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getBatchDeductionId());
        verify(batchDeductionService, times(1)).saveOrUpdateBatchDeduction(any(BatchDeductionDto.class));
    }

    @Test
    void saveOrUpdateBatchDeductionWithNewRecord() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        inputDto.setBatchDeductionId(null);

        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(inputDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
        verify(batchDeductionService).saveOrUpdateBatchDeduction(any(BatchDeductionDto.class));
    }

    @Test
    void saveOrUpdateBatchDeductionWithExistingRecord() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        // DTO expects Integer, not Long
        inputDto.setBatchDeductionId(100);

        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(inputDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchDeductionId());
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
    void saveOrUpdateBatchDeductionWithNullValues() throws Exception {
        BatchDeductionDto inputDto = new BatchDeductionDto();
        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(inputDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
    }

    // ==================== getBatchStatusById Tests ====================

    @Test
    void getBatchStatusByIdSuccess() throws Exception {
        when(batchDeductionService.getBatchStatusById(anyLong()))
                .thenReturn("ACTIVE");

        String result = controller.getBatchStatusById(1L);

        assertNotNull(result);
        assertEquals("ACTIVE", result);
        verify(batchDeductionService, times(1)).getBatchStatusById(1L);
    }

    @Test
    void getBatchStatusByIdReturnsInactive() throws Exception {
        when(batchDeductionService.getBatchStatusById(anyLong()))
                .thenReturn("INACTIVE");

        String result = controller.getBatchStatusById(1L);

        assertEquals("INACTIVE", result);
    }

    @Test
    void getBatchStatusByIdReturnsNull() throws Exception {
        when(batchDeductionService.getBatchStatusById(anyLong()))
                .thenReturn(null);

        String result = controller.getBatchStatusById(1L);

        assertNull(result);
    }

    @Test
    void getBatchStatusByIdWithZeroId() throws Exception {
        when(batchDeductionService.getBatchStatusById(eq(0L)))
                .thenReturn(null);

        String result = controller.getBatchStatusById(0L);

        assertNull(result);
    }

    @Test
    void getBatchStatusByIdThrowsException() throws Exception {
        when(batchDeductionService.getBatchStatusById(anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchStatusById(1L));
    }

    @Test
    void getBatchStatusByIdWithLargeId() throws Exception {
        when(batchDeductionService.getBatchStatusById(eq(999999999L)))
                .thenReturn("ACTIVE");

        String result = controller.getBatchStatusById(999999999L);

        assertNotNull(result);
    }

    // ==================== Setter Tests ====================

    @Test
    void setBatchDeductionServiceTest() {
        BatchDeductionService newService = mock(BatchDeductionService.class);
        controller.setBatchDeductionService(newService);
        // Verify setter works without exception
        assertDoesNotThrow(() -> controller.setBatchDeductionService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getDeductionTypeComboListWithAllNullParameters() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(isNull(), isNull(), isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList(null, null, null, null, null);

        assertNotNull(result);
    }

    @Test
    void getDeductionTypeComboListWithVeryLongLookupString() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        String longLookup = repeatString("A", 1000);
        when(batchDeductionService.getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeComboList(longLookup, 1, 1, 1, 1);

        assertNotNull(result);
    }

    @Test
    void getBatchDeductionListWithNullBatchId() throws Exception {
        List<BatchDeductionDto> mockList = createMockBatchDeductionList();
        when(batchDeductionService.getBatchDeductionList(isNull()))
                .thenReturn(mockList);

        List<BatchDeductionDto> result = controller.getBatchDeductionList(null);

        assertNotNull(result);
    }

    @Test
    void getBatchDeductionListWithVeryLargeDataset() throws Exception {
        List<BatchDeductionDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10000; i++) {
            BatchDeductionDto dto = createMockBatchDeductionDto();
            dto.setBatchDeductionId(i);
            mockList.add(dto);
        }
        when(batchDeductionService.getBatchDeductionList(anyLong()))
                .thenReturn(mockList);

        List<BatchDeductionDto> result = controller.getBatchDeductionList(1L);

        assertNotNull(result);
        assertEquals(10000, result.size());
    }

    @Test
    void saveOrUpdateBatchDeductionWithNegativeAmount() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        // use calculateRate to simulate numeric field
        inputDto.setCalculateRate(new BigDecimal("-500.00"));

        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(inputDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
        assertEquals(new BigDecimal("-500.00"), result.getCalculateRate());
    }

    @Test
    void saveOrUpdateBatchDeductionWithNullAmount() throws Exception {
        BatchDeductionDto inputDto = createMockBatchDeductionDto();
        inputDto.setCalculateRate(null);

        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenReturn(inputDto);

        BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(inputDto);

        assertNotNull(result);
        assertNull(result.getCalculateRate());
    }

    @Test
    void getBatchStatusByIdWithMultipleStatuses() throws Exception {
        when(batchDeductionService.getBatchStatusById(eq(1L)))
                .thenReturn("ACTIVE");
        when(batchDeductionService.getBatchStatusById(eq(2L)))
                .thenReturn("INACTIVE");
        when(batchDeductionService.getBatchStatusById(eq(3L)))
                .thenReturn("PENDING");

        String result1 = controller.getBatchStatusById(1L);
        String result2 = controller.getBatchStatusById(2L);
        String result3 = controller.getBatchStatusById(3L);

        assertEquals("ACTIVE", result1);
        assertEquals("INACTIVE", result2);
        assertEquals("PENDING", result3);
    }

    @Test
    void getDeductionTypeComboListMultipleCallsDifferentParams() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(batchDeductionService.getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        controller.getDeductionTypeComboList("test1", 1, 0, 1, 0);
        controller.getDeductionTypeComboList("test2", 0, 1, 0, 1);
        controller.getDeductionTypeComboList("test3", 1, 1, 1, 1);

        verify(batchDeductionService, times(3)).getDeductionTypeComboList(anyString(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void saveOrUpdateBatchDeductionSequentialBulkInserts() throws Exception {
        List<BatchDeductionDto> dtoList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            BatchDeductionDto dto = createMockBatchDeductionDto();
            dto.setBatchDeductionId(i);
            dtoList.add(dto);
        }

        when(batchDeductionService.saveOrUpdateBatchDeduction(any(BatchDeductionDto.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        for (BatchDeductionDto dto : dtoList) {
            BatchDeductionDto result = controller.saveOrUpdateBatchDeduction(dto);
            assertNotNull(result);
        }

        verify(batchDeductionService, times(100)).saveOrUpdateBatchDeduction(any(BatchDeductionDto.class));
    }

    @Test
    void getBatchStatusByIdWithNullBatchId() throws Exception {
        when(batchDeductionService.getBatchStatusById(isNull()))
                .thenReturn(null);

        String result = controller.getBatchStatusById(null);

        assertNull(result);
    }

    // ==================== Helper Methods ====================

    private List<DeductionTypeDto> createMockDeductionTypeList() {
        List<DeductionTypeDto> list = new ArrayList<>();
        DeductionTypeDto dto1 = new DeductionTypeDto();
        dto1.setDeductionTypeId(1);
        dto1.setDeductionType("Tax Deduction");
        list.add(dto1);

        DeductionTypeDto dto2 = new DeductionTypeDto();
        dto2.setDeductionTypeId(2);
        dto2.setDeductionType("Insurance Deduction");
        list.add(dto2);

        return list;
    }

    private List<BatchDeductionDto> createMockBatchDeductionList() {
        List<BatchDeductionDto> list = new ArrayList<>();
        list.add(createMockBatchDeductionDto());
        list.add(createMockBatchDeductionDto());
        return list;
    }

    private BatchDeductionDto createMockBatchDeductionDto() {
        BatchDeductionDto dto = new BatchDeductionDto();
        dto.setBatchDeductionId(1);
        dto.setBatchId(100L);
        dto.setDeductionTypeId(1);
        dto.setCalculateRate(new BigDecimal("100.00"));
        return dto;
    }

    // Add at top of class a small helper for repeating strings
    private String repeatString(String s, int times) {
        StringBuilder sb = new StringBuilder(s.length() * Math.max(times, 0));
        for (int i = 0; i < times; i++) sb.append(s);
        return sb.toString();
    }
}

