package com.capspay.controller.batch;

import com.capspay.dto.batch.BatchOtherPayCostCodeDto;
import com.capspay.service.batch.BatchOtherPayCostCodeService;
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
class BatchOtherPayCostCodeControllerTest {

    @Mock
    private BatchOtherPayCostCodeService batchOtherPayCostCodeService;

    @InjectMocks
    private BatchOtherPayCostCodeController controller;

    @BeforeEach
    void setUp() {
    }

    // ==================== getBatchOtherPayCostCodeList Tests ====================

    @Test
    void getBatchOtherPayCostCodeListSuccess() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = createMockBatchOtherPayCostCodeList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), anyInt()))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(1L, 100);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(batchOtherPayCostCodeService, times(1)).getBatchOtherPayCostCodeList(1L, 100);
    }

    @Test
    void getBatchOtherPayCostCodeListWithZeroBatchId() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = Collections.emptyList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(eq(0L), anyInt()))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(0L, 100);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchOtherPayCostCodeListWithZeroContractId() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = createMockBatchOtherPayCostCodeList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), eq(0)))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(1L, 0);

        assertNotNull(result);
    }

    @Test
    void getBatchOtherPayCostCodeListEmptyResult() throws Exception {
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(1L, 100);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchOtherPayCostCodeListNullResult() throws Exception {
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), anyInt()))
                .thenReturn(null);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(1L, 100);

        assertNull(result);
    }

    @Test
    void getBatchOtherPayCostCodeListThrowsException() throws Exception {
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchOtherPayCostCodeList(1L, 100));
    }

    @Test
    void getBatchOtherPayCostCodeListWithLargeBatchId() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = createMockBatchOtherPayCostCodeList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(eq(999999999L), anyInt()))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(999999999L, 100);

        assertNotNull(result);
    }

    @Test
    void getBatchOtherPayCostCodeListWithNegativeBatchId() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = Collections.emptyList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(eq(-1L), anyInt()))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(-1L, 100);

        assertNotNull(result);
    }

    @Test
    void getBatchOtherPayCostCodeListVerifyServiceCall() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = createMockBatchOtherPayCostCodeList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), anyInt()))
                .thenReturn(mockList);

        controller.getBatchOtherPayCostCodeList(123L, 456);

        verify(batchOtherPayCostCodeService).getBatchOtherPayCostCodeList(123L, 456);
    }

    @Test
    void getBatchOtherPayCostCodeListWithMultipleResults() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            BatchOtherPayCostCodeDto dto = createMockBatchOtherPayCostCodeDto();
            dto.setBatchOtherPayCostCodeId(i);
            mockList.add(dto);
        }
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), anyInt()))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(1L, 100);

        assertNotNull(result);
        assertEquals(10, result.size());
    }

    // ==================== saveOrUpdateBatchOtherPayCostCode Tests ====================

    @Test
    void saveOrUpdateBatchOtherPayCostCodeSuccess() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        savedDto.setBatchOtherPayCostCodeId(1);

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getBatchOtherPayCostCodeId());
        verify(batchOtherPayCostCodeService, times(1)).saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithNewRecord() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setBatchOtherPayCostCodeId(null);

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
        verify(batchOtherPayCostCodeService).saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithExistingRecord() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setBatchOtherPayCostCodeId(100);

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchOtherPayCostCodeId());
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeThrowsException() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchOtherPayCostCode(inputDto));
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithNullValues() throws Exception {
        BatchOtherPayCostCodeDto inputDto = new BatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithZeroAmount() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setOtherPayDefinitionId(0);

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
        assertEquals(0, result.getOtherPayDefinitionId());
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeVerifyEncoding() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        verify(batchOtherPayCostCodeService).saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class));
    }

    // ==================== Setter Tests ====================

    @Test
    void setBatchOtherPayCostCodeServiceTest() {
        BatchOtherPayCostCodeService newService = mock(BatchOtherPayCostCodeService.class);
        controller.setBatchOtherPayCostCodeService(newService);
        assertDoesNotThrow(() -> controller.setBatchOtherPayCostCodeService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getBatchOtherPayCostCodeListWithNullParameters() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = createMockBatchOtherPayCostCodeList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(isNull(), isNull()))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(null, null);

        assertNotNull(result);
    }

    @Test
    void getBatchOtherPayCostCodeListWithLargeDataset() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = new ArrayList<>();
        for (int i = 0; i < 3000; i++) {
            BatchOtherPayCostCodeDto dto = createMockBatchOtherPayCostCodeDto();
            dto.setBatchOtherPayCostCodeId(i);
            mockList.add(dto);
        }
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), anyInt()))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(1L, 100);

        assertNotNull(result);
        assertEquals(3000, result.size());
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithNegativeAmount() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setContractId(-200);

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
        assertEquals(-200, result.getContractId());
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithNullAmount() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setContractId(null);

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
        assertNull(result.getContractId());
    }

    @Test
    void getBatchOtherPayCostCodeListMultipleCalls() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = createMockBatchOtherPayCostCodeList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(eq(1L), eq(100)))
                .thenReturn(mockList);

        controller.getBatchOtherPayCostCodeList(1L, 100);
        controller.getBatchOtherPayCostCodeList(1L, 100);
        controller.getBatchOtherPayCostCodeList(1L, 100);

        verify(batchOtherPayCostCodeService, times(3)).getBatchOtherPayCostCodeList(1L, 100);
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithVeryLargeAmount() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setOtherPayDefinitionId(888888888);

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(inputDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
        assertEquals(888888888, result.getOtherPayDefinitionId());
    }

    @Test
    void getBatchOtherPayCostCodeListWithDifferentContracts() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList1 = createMockBatchOtherPayCostCodeList();
        List<BatchOtherPayCostCodeDto> mockList2 = createMockBatchOtherPayCostCodeList();

        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(eq(1L), eq(100)))
                .thenReturn(mockList1);
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(eq(1L), eq(200)))
                .thenReturn(mockList2);

        List<BatchOtherPayCostCodeDto> result1 = controller.getBatchOtherPayCostCodeList(1L, 100);
        List<BatchOtherPayCostCodeDto> result2 = controller.getBatchOtherPayCostCodeList(1L, 200);

        assertNotNull(result1);
        assertNotNull(result2);
        verify(batchOtherPayCostCodeService).getBatchOtherPayCostCodeList(1L, 100);
        verify(batchOtherPayCostCodeService).getBatchOtherPayCostCodeList(1L, 200);
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeSequentialUpdates() throws Exception {
        BatchOtherPayCostCodeDto inputDto1 = createMockBatchOtherPayCostCodeDto();
        BatchOtherPayCostCodeDto inputDto2 = createMockBatchOtherPayCostCodeDto();
        BatchOtherPayCostCodeDto inputDto3 = createMockBatchOtherPayCostCodeDto();

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(inputDto1, inputDto2, inputDto3);

        controller.saveOrUpdateBatchOtherPayCostCode(inputDto1);
        controller.saveOrUpdateBatchOtherPayCostCode(inputDto2);
        controller.saveOrUpdateBatchOtherPayCostCode(inputDto3);

        verify(batchOtherPayCostCodeService, times(3)).saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class));
    }

    @Test
    void getBatchOtherPayCostCodeListWithMaxLongBatchId() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = createMockBatchOtherPayCostCodeList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(eq(Long.MAX_VALUE), anyInt()))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(Long.MAX_VALUE, 100);

        assertNotNull(result);
        verify(batchOtherPayCostCodeService).getBatchOtherPayCostCodeList(Long.MAX_VALUE, 100);
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeServiceThrowsException() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenThrow(new RuntimeException("Constraint violation on other pay cost code"));

        Exception exception = assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchOtherPayCostCode(inputDto));

        assertTrue(exception.getMessage().contains("Constraint"));
    }

    // ==================== Helper Methods ====================

    private List<BatchOtherPayCostCodeDto> createMockBatchOtherPayCostCodeList() {
        List<BatchOtherPayCostCodeDto> list = new ArrayList<>();
        list.add(createMockBatchOtherPayCostCodeDto());

        BatchOtherPayCostCodeDto dto2 = createMockBatchOtherPayCostCodeDto();
        dto2.setBatchOtherPayCostCodeId(2);
        list.add(dto2);

        return list;
    }

    private BatchOtherPayCostCodeDto createMockBatchOtherPayCostCodeDto() {
        BatchOtherPayCostCodeDto dto = new BatchOtherPayCostCodeDto();
        dto.setBatchOtherPayCostCodeId(1);
        dto.setBatchId(100L);
        dto.setContractId(200);
        dto.setOtherPayDefinitionId(250);
        return dto;
    }
}

