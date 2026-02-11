package com.capspay.controller.batch;

import com.capspay.dto.batch.BatchGrossCostCodeDto;
import com.capspay.service.batch.BatchGrossCostCodeService;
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
class BatchGrossCostCodeControllerTest {

    @Mock
    private BatchGrossCostCodeService batchGrossCostCodeService;

    @InjectMocks
    private BatchGrossCostCodeController controller;

    @BeforeEach
    void setUp() {
    }

    // ==================== getBatchGrossCostCodeList Tests ====================

    @Test
    void getBatchGrossCostCodeListSuccess() throws Exception {
        List<BatchGrossCostCodeDto> mockList = createMockBatchGrossCostCodeList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(batchGrossCostCodeService, times(1)).getBatchGrossCostCodeList(1L);
    }

    @Test
    void getBatchGrossCostCodeListWithZeroBatchId() throws Exception {
        List<BatchGrossCostCodeDto> mockList = Collections.emptyList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(eq(0L)))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(0L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchGrossCostCodeListEmptyResult() throws Exception {
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenReturn(Collections.emptyList());

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchGrossCostCodeListNullResult() throws Exception {
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenReturn(null);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(1L);

        assertNull(result);
    }

    @Test
    void getBatchGrossCostCodeListThrowsException() throws Exception {
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchGrossCostCodeList(1L));
    }

    @Test
    void getBatchGrossCostCodeListWithLargeBatchId() throws Exception {
        List<BatchGrossCostCodeDto> mockList = createMockBatchGrossCostCodeList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(eq(999999999L)))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(999999999L);

        assertNotNull(result);
    }

    @Test
    void getBatchGrossCostCodeListWithNegativeBatchId() throws Exception {
        List<BatchGrossCostCodeDto> mockList = Collections.emptyList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(eq(-1L)))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(-1L);

        assertNotNull(result);
    }

    @Test
    void getBatchGrossCostCodeListVerifyServiceCall() throws Exception {
        List<BatchGrossCostCodeDto> mockList = createMockBatchGrossCostCodeList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenReturn(mockList);

        controller.getBatchGrossCostCodeList(123L);

        verify(batchGrossCostCodeService).getBatchGrossCostCodeList(123L);
    }

    @Test
    void getBatchGrossCostCodeListWithMultipleResults() throws Exception {
        List<BatchGrossCostCodeDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            BatchGrossCostCodeDto dto = createMockBatchGrossCostCodeDto();
            dto.setBatchGrossCostCodeId(i);
            mockList.add(dto);
        }
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(1L);

        assertNotNull(result);
        assertEquals(10, result.size());
    }

    @Test
    void getBatchGrossCostCodeListWithSingleResult() throws Exception {
        List<BatchGrossCostCodeDto> mockList = new ArrayList<>();
        mockList.add(createMockBatchGrossCostCodeDto());
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(1L);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    // ==================== saveOrUpdateBatchGrossCostCode Tests ====================

    @Test
    void saveOrUpdateBatchGrossCostCodeSuccess() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        savedDto.setBatchGrossCostCodeId(1);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getBatchGrossCostCodeId());
        verify(batchGrossCostCodeService, times(1)).saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithNewRecord() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setBatchGrossCostCodeId(null);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        verify(batchGrossCostCodeService).saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithExistingRecord() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setBatchGrossCostCodeId(100);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchGrossCostCodeId());
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeThrowsException() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchGrossCostCode(inputDto));
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithNullValues() throws Exception {
        BatchGrossCostCodeDto inputDto = new BatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithZeroMultiplier() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setMultiplier(0);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        assertEquals(0, result.getMultiplier());
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithLargeMultiplier() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setMultiplier(999999);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        assertEquals(999999, result.getMultiplier());
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeVerifyEncoding() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateBatchGrossCostCode(inputDto);

        verify(batchGrossCostCodeService).saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class));
    }

    // ==================== Setter Tests ====================

    @Test
    void setBatchGrossCostCodeServiceTest() {
        BatchGrossCostCodeService newService = mock(BatchGrossCostCodeService.class);
        controller.setBatchGrossCostCodeService(newService);
        assertDoesNotThrow(() -> controller.setBatchGrossCostCodeService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getBatchGrossCostCodeListWithNullBatchId() throws Exception {
        List<BatchGrossCostCodeDto> mockList = createMockBatchGrossCostCodeList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(isNull()))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(null);

        assertNotNull(result);
    }

    @Test
    void getBatchGrossCostCodeListWithVeryLargeDataset() throws Exception {
        List<BatchGrossCostCodeDto> mockList = new ArrayList<>();
        for (int i = 0; i < 5000; i++) {
            BatchGrossCostCodeDto dto = createMockBatchGrossCostCodeDto();
            dto.setBatchGrossCostCodeId(i);
            mockList.add(dto);
        }
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(1L);

        assertNotNull(result);
        assertEquals(5000, result.size());
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithNegativeMultiplier() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setMultiplier(-1);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        assertEquals(-1, result.getMultiplier());
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithNullContractId() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setContractId(null);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        assertNull(result.getContractId());
    }

    @Test
    void getBatchGrossCostCodeListMultipleSequentialCalls() throws Exception {
        List<BatchGrossCostCodeDto> mockList = createMockBatchGrossCostCodeList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(eq(1L)))
                .thenReturn(mockList);

        controller.getBatchGrossCostCodeList(1L);
        controller.getBatchGrossCostCodeList(1L);
        controller.getBatchGrossCostCodeList(1L);
        controller.getBatchGrossCostCodeList(1L);
        controller.getBatchGrossCostCodeList(1L);

        verify(batchGrossCostCodeService, times(5)).getBatchGrossCostCodeList(1L);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithVeryLargeMultiplier() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setMultiplier(Integer.MAX_VALUE);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        assertEquals(Integer.MAX_VALUE, result.getMultiplier());
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeMultipleRecords() throws Exception {
        BatchGrossCostCodeDto inputDto1 = createMockBatchGrossCostCodeDto();
        inputDto1.setBatchGrossCostCodeId(1);
        BatchGrossCostCodeDto inputDto2 = createMockBatchGrossCostCodeDto();
        inputDto2.setBatchGrossCostCodeId(2);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(inputDto1, inputDto2);

        controller.saveOrUpdateBatchGrossCostCode(inputDto1);
        controller.saveOrUpdateBatchGrossCostCode(inputDto2);

        verify(batchGrossCostCodeService, times(2)).saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class));
    }

    @Test
    void getBatchGrossCostCodeListWithLongMaxValue() throws Exception {
        List<BatchGrossCostCodeDto> mockList = createMockBatchGrossCostCodeList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(eq(Long.MAX_VALUE)))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(Long.MAX_VALUE);

        assertNotNull(result);
        verify(batchGrossCostCodeService).getBatchGrossCostCodeList(Long.MAX_VALUE);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeServiceThrowsDataIntegrityException() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenThrow(new RuntimeException("Data integrity violation"));

        Exception exception = assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchGrossCostCode(inputDto));

        assertTrue(exception.getMessage().contains("integrity"));
    }

    @Test
    void getBatchGrossCostCodeListVerifyServiceNotCalledTwice() throws Exception {
        List<BatchGrossCostCodeDto> mockList = createMockBatchGrossCostCodeList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenReturn(mockList);

        controller.getBatchGrossCostCodeList(1L);

        verify(batchGrossCostCodeService, times(1)).getBatchGrossCostCodeList(anyLong());
        verifyNoMoreInteractions(batchGrossCostCodeService);
    }

    // ==================== Helper Methods ====================

    private List<BatchGrossCostCodeDto> createMockBatchGrossCostCodeList() {
        List<BatchGrossCostCodeDto> list = new ArrayList<>();
        list.add(createMockBatchGrossCostCodeDto());

        BatchGrossCostCodeDto dto2 = createMockBatchGrossCostCodeDto();
        dto2.setBatchGrossCostCodeId(2);
        list.add(dto2);

        return list;
    }

    private BatchGrossCostCodeDto createMockBatchGrossCostCodeDto() {
        BatchGrossCostCodeDto dto = new BatchGrossCostCodeDto();
        dto.setBatchGrossCostCodeId(1);
        dto.setBatchId(100L);
        dto.setContractId(500);
        return dto;
    }
}

