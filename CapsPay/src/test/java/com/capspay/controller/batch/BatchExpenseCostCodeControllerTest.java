package com.capspay.controller.batch;

import com.capspay.dto.batch.BatchExpenseCostCodeDto;
import com.capspay.service.batch.BatchExpenseCostCodeService;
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
class BatchExpenseCostCodeControllerTest {

    @Mock
    private BatchExpenseCostCodeService batchExpenseCostCodeService;

    @InjectMocks
    private BatchExpenseCostCodeController controller;

    @BeforeEach
    void setUp() {
    }

    // ==================== getBatchExpenseCostCodeList Tests ====================

    @Test
    void getBatchExpenseCostCodeListSuccess() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = createMockBatchExpenseCostCodeList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), anyInt()))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(1L, 100);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(batchExpenseCostCodeService, times(1)).getBatchExpenseCostCodeList(1L, 100);
    }

    @Test
    void getBatchExpenseCostCodeListWithZeroBatchId() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = Collections.emptyList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(eq(0L), anyInt()))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(0L, 100);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchExpenseCostCodeListWithZeroContractId() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = createMockBatchExpenseCostCodeList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), eq(0)))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(1L, 0);

        assertNotNull(result);
    }

    @Test
    void getBatchExpenseCostCodeListEmptyResult() throws Exception {
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(1L, 100);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchExpenseCostCodeListNullResult() throws Exception {
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), anyInt()))
                .thenReturn(null);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(1L, 100);

        assertNull(result);
    }

    @Test
    void getBatchExpenseCostCodeListThrowsException() throws Exception {
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchExpenseCostCodeList(1L, 100));
    }

    @Test
    void getBatchExpenseCostCodeListWithLargeBatchId() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = createMockBatchExpenseCostCodeList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(eq(999999999L), anyInt()))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(999999999L, 100);

        assertNotNull(result);
    }

    @Test
    void getBatchExpenseCostCodeListWithNegativeBatchId() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = Collections.emptyList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(eq(-1L), anyInt()))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(-1L, 100);

        assertNotNull(result);
    }

    @Test
    void getBatchExpenseCostCodeListVerifyServiceCall() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = createMockBatchExpenseCostCodeList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), anyInt()))
                .thenReturn(mockList);

        controller.getBatchExpenseCostCodeList(123L, 456);

        verify(batchExpenseCostCodeService).getBatchExpenseCostCodeList(123L, 456);
    }

    @Test
    void getBatchExpenseCostCodeListWithMultipleResults() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            BatchExpenseCostCodeDto dto = createMockBatchExpenseCostCodeDto();
            dto.setBatchExpenseCostCodeId(i);
            mockList.add(dto);
        }
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), anyInt()))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(1L, 100);

        assertNotNull(result);
        assertEquals(10, result.size());
    }

    // ==================== saveOrUpdateBatchExpenseCostCode Tests ====================

    @Test
    void saveOrUpdateBatchExpenseCostCodeSuccess() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        savedDto.setBatchExpenseCostCodeId(1);

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getBatchExpenseCostCodeId());
        verify(batchExpenseCostCodeService, times(1)).saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithNewRecord() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setBatchExpenseCostCodeId(null);

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
        verify(batchExpenseCostCodeService).saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithExistingRecord() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setBatchExpenseCostCodeId(100);

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchExpenseCostCodeId());
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeThrowsException() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchExpenseCostCode(inputDto));
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithNullValues() throws Exception {
        BatchExpenseCostCodeDto inputDto = new BatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithZeroAmount() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setExpenseDefinitionId(0);

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
        assertEquals(0, result.getExpenseDefinitionId());
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeVerifyEncoding() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        verify(batchExpenseCostCodeService).saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class));
    }

    // ==================== Setter Tests ====================

    @Test
    void setBatchExpenseCostCodeServiceTest() {
        BatchExpenseCostCodeService newService = mock(BatchExpenseCostCodeService.class);
        controller.setBatchExpenseCostCodeService(newService);
        assertDoesNotThrow(() -> controller.setBatchExpenseCostCodeService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getBatchExpenseCostCodeListWithNullParameters() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = createMockBatchExpenseCostCodeList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(isNull(), isNull()))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(null, null);

        assertNotNull(result);
    }

    @Test
    void getBatchExpenseCostCodeListWithVeryLargeDataset() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = new ArrayList<>();
        for (int i = 0; i < 2500; i++) {
            BatchExpenseCostCodeDto dto = createMockBatchExpenseCostCodeDto();
            dto.setBatchExpenseCostCodeId(i);
            mockList.add(dto);
        }
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), anyInt()))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(1L, 100);

        assertNotNull(result);
        assertEquals(2500, result.size());
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithNegativeAmount() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setContractId(-75);

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
        assertEquals(-75, result.getContractId());
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithNullAmount() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setContractId(null);

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
        assertNull(result.getContractId());
    }

    @Test
    void getBatchExpenseCostCodeListMultipleCallsSameParams() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = createMockBatchExpenseCostCodeList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(eq(1L), eq(100)))
                .thenReturn(mockList);

        controller.getBatchExpenseCostCodeList(1L, 100);
        controller.getBatchExpenseCostCodeList(1L, 100);
        controller.getBatchExpenseCostCodeList(1L, 100);
        controller.getBatchExpenseCostCodeList(1L, 100);

        verify(batchExpenseCostCodeService, times(4)).getBatchExpenseCostCodeList(1L, 100);
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithExtremelyLargeAmount() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setExpenseDefinitionId(777777777);

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
        assertEquals(777777777, result.getExpenseDefinitionId());
    }

    @Test
    void getBatchExpenseCostCodeListWithDifferentContractIds() throws Exception {
        List<BatchExpenseCostCodeDto> mockList1 = createMockBatchExpenseCostCodeList();
        List<BatchExpenseCostCodeDto> mockList2 = createMockBatchExpenseCostCodeList();

        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(eq(1L), eq(100)))
                .thenReturn(mockList1);
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(eq(1L), eq(200)))
                .thenReturn(mockList2);

        List<BatchExpenseCostCodeDto> result1 = controller.getBatchExpenseCostCodeList(1L, 100);
        List<BatchExpenseCostCodeDto> result2 = controller.getBatchExpenseCostCodeList(1L, 200);

        assertNotNull(result1);
        assertNotNull(result2);
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeBulkOperations() throws Exception {
        BatchExpenseCostCodeDto inputDto1 = createMockBatchExpenseCostCodeDto();
        BatchExpenseCostCodeDto inputDto2 = createMockBatchExpenseCostCodeDto();
        BatchExpenseCostCodeDto inputDto3 = createMockBatchExpenseCostCodeDto();
        BatchExpenseCostCodeDto inputDto4 = createMockBatchExpenseCostCodeDto();

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(inputDto1, inputDto2, inputDto3, inputDto4);

        controller.saveOrUpdateBatchExpenseCostCode(inputDto1);
        controller.saveOrUpdateBatchExpenseCostCode(inputDto2);
        controller.saveOrUpdateBatchExpenseCostCode(inputDto3);
        controller.saveOrUpdateBatchExpenseCostCode(inputDto4);

        verify(batchExpenseCostCodeService, times(4)).saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class));
    }

    @Test
    void getBatchExpenseCostCodeListWithMaxLongBatchId() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = createMockBatchExpenseCostCodeList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(eq(Long.MAX_VALUE), anyInt()))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(Long.MAX_VALUE, 100);

        assertNotNull(result);
        verify(batchExpenseCostCodeService).getBatchExpenseCostCodeList(Long.MAX_VALUE, 100);
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeServiceThrowsDataException() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenThrow(new RuntimeException("Foreign key constraint failed"));

        Exception exception = assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchExpenseCostCode(inputDto));

        assertTrue(exception.getMessage().contains("Foreign key"));
    }

    // ==================== Helper Methods ====================

    private List<BatchExpenseCostCodeDto> createMockBatchExpenseCostCodeList() {
        List<BatchExpenseCostCodeDto> list = new ArrayList<>();
        list.add(createMockBatchExpenseCostCodeDto());

        BatchExpenseCostCodeDto dto2 = createMockBatchExpenseCostCodeDto();
        dto2.setBatchExpenseCostCodeId(2);
        list.add(dto2);

        return list;
    }

    private BatchExpenseCostCodeDto createMockBatchExpenseCostCodeDto() {
        BatchExpenseCostCodeDto dto = new BatchExpenseCostCodeDto();
        dto.setBatchExpenseCostCodeId(1);
        dto.setBatchId(100L);
        dto.setContractId(200);
        dto.setExpenseDefinitionId(150);
        return dto;
    }
}

