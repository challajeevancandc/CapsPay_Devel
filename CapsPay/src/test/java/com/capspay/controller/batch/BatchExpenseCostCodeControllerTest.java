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
    void getBatchExpenseCostCodeListWithNegativeBatchId() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = Collections.emptyList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(eq(-1L), anyInt()))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(-1L, 100);

        assertNotNull(result);
    }

    @Test
    void getBatchExpenseCostCodeListWithZeroContractId() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = Collections.emptyList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), eq(0)))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(1L, 0);

        assertNotNull(result);
    }

    @Test
    void getBatchExpenseCostCodeListWithNegativeContractId() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = Collections.emptyList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), eq(-1)))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(1L, -1);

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
    void getBatchExpenseCostCodeListWithLargeContractId() throws Exception {
        List<BatchExpenseCostCodeDto> mockList = createMockBatchExpenseCostCodeList();
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), eq(999999)))
                .thenReturn(mockList);

        List<BatchExpenseCostCodeDto> result = controller.getBatchExpenseCostCodeList(1L, 999999);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeCreateSuccess() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setBatchExpenseCostCodeId(null);

        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        savedDto.setBatchExpenseCostCodeId(100);

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchExpenseCostCodeId());
        verify(batchExpenseCostCodeService, times(1)).saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeUpdateSuccess() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setBatchExpenseCostCodeId(100);

        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        savedDto.setBatchExpenseCostCodeId(100);

        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchExpenseCostCodeId());
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeNullResult() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(null);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNull(result);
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
    void saveOrUpdateBatchExpenseCostCodeWithNullBatchId() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setBatchId(null);

        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithNullContractId() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setContractId(null);

        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithNullExpenseDefinitionId() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setExpenseDefinitionId(null);

        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithSpecialCharacters() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setTk1Value("<script>alert('test')</script>");

        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithEffectiveDate() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setEffectiveDate("2024-12-31");

        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void setBatchExpenseCostCodeServiceWorks() {
        BatchExpenseCostCodeService newService = mock(BatchExpenseCostCodeService.class);
        controller.setBatchExpenseCostCodeService(newService);
        assertNotNull(controller);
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

    @Test
    void saveOrUpdateBatchExpenseCostCodeConcurrencyException() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenThrow(new RuntimeException("Concurrency error"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchExpenseCostCode(inputDto));
    }

    @Test
    void getBatchExpenseCostCodeListDatabaseException() throws Exception {
        when(batchExpenseCostCodeService.getBatchExpenseCostCodeList(anyLong(), anyInt()))
                .thenThrow(new RuntimeException("Connection timeout"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchExpenseCostCodeList(1L, 100));
    }

    @Test
    void saveOrUpdateBatchExpenseCostCodeWithAllFieldsSet() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        inputDto.setBatchExpenseCostCodeId(1);
        inputDto.setBatchId(100L);
        inputDto.setContractId(50);
        inputDto.setExpenseDefinitionId(25);
        inputDto.setEffectiveDate("2024-01-01");
        inputDto.setTk1Value("Test");

        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchExpenseCostCodeDto result = controller.saveOrUpdateBatchExpenseCostCode(inputDto);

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
    void saveOrUpdateBatchExpenseCostCodeVerifyServiceCall() throws Exception {
        BatchExpenseCostCodeDto inputDto = createMockBatchExpenseCostCodeDto();
        BatchExpenseCostCodeDto savedDto = createMockBatchExpenseCostCodeDto();
        when(batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class)))
                .thenReturn(savedDto);

        controller.saveOrUpdateBatchExpenseCostCode(inputDto);

        verify(batchExpenseCostCodeService).saveOrUpdateBatchExpenseCostCode(any(BatchExpenseCostCodeDto.class));
    }

    private List<BatchExpenseCostCodeDto> createMockBatchExpenseCostCodeList() {
        List<BatchExpenseCostCodeDto> list = new ArrayList<>();

        BatchExpenseCostCodeDto dto1 = createMockBatchExpenseCostCodeDto();
        dto1.setBatchExpenseCostCodeId(1);

        BatchExpenseCostCodeDto dto2 = createMockBatchExpenseCostCodeDto();
        dto2.setBatchExpenseCostCodeId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private BatchExpenseCostCodeDto createMockBatchExpenseCostCodeDto() {
        BatchExpenseCostCodeDto dto = new BatchExpenseCostCodeDto();
        dto.setBatchExpenseCostCodeId(1);
        dto.setBatchId(100L);
        dto.setContractId(50);
        dto.setExpenseDefinitionId(25);
        dto.setEffectiveDate("2024-01-01");
        return dto;
    }
}

