package com.capspay.controller.batch;

import com.capspay.dto.batch.BatchFeeDto;
import com.capspay.service.batch.BatchFeeService;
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
class BatchFeeControllerTest {

    @Mock
    private BatchFeeService batchFeeService;

    @InjectMocks
    private BatchFeeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getBatchFeeListSuccess() throws Exception {
        List<BatchFeeDto> mockList = createMockBatchFeeList();
        when(batchFeeService.getBatchFeeList(anyLong()))
                .thenReturn(mockList);

        List<BatchFeeDto> result = controller.getBatchFeeList(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(batchFeeService, times(1)).getBatchFeeList(1L);
    }

    @Test
    void getBatchFeeListWithZeroBatchId() throws Exception {
        List<BatchFeeDto> mockList = Collections.emptyList();
        when(batchFeeService.getBatchFeeList(eq(0L)))
                .thenReturn(mockList);

        List<BatchFeeDto> result = controller.getBatchFeeList(0L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchFeeListWithNegativeBatchId() throws Exception {
        List<BatchFeeDto> mockList = Collections.emptyList();
        when(batchFeeService.getBatchFeeList(eq(-1L)))
                .thenReturn(mockList);

        List<BatchFeeDto> result = controller.getBatchFeeList(-1L);

        assertNotNull(result);
    }

    @Test
    void getBatchFeeListEmptyResult() throws Exception {
        when(batchFeeService.getBatchFeeList(anyLong()))
                .thenReturn(Collections.emptyList());

        List<BatchFeeDto> result = controller.getBatchFeeList(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBatchFeeListNullResult() throws Exception {
        when(batchFeeService.getBatchFeeList(anyLong()))
                .thenReturn(null);

        List<BatchFeeDto> result = controller.getBatchFeeList(1L);

        assertNull(result);
    }

    @Test
    void getBatchFeeListThrowsException() throws Exception {
        when(batchFeeService.getBatchFeeList(anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchFeeList(1L));
    }

    @Test
    void getBatchFeeListWithLargeBatchId() throws Exception {
        List<BatchFeeDto> mockList = createMockBatchFeeList();
        when(batchFeeService.getBatchFeeList(eq(999999999L)))
                .thenReturn(mockList);

        List<BatchFeeDto> result = controller.getBatchFeeList(999999999L);

        assertNotNull(result);
    }

    @Test
    void getBatchFeeListWithMultipleResults() throws Exception {
        List<BatchFeeDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            BatchFeeDto dto = createMockBatchFeeDto();
            dto.setBatchFeeId(i);
            mockList.add(dto);
        }
        when(batchFeeService.getBatchFeeList(anyLong()))
                .thenReturn(mockList);

        List<BatchFeeDto> result = controller.getBatchFeeList(1L);

        assertNotNull(result);
        assertEquals(10, result.size());
    }

    @Test
    void getBatchFeeListVerifyServiceCall() throws Exception {
        List<BatchFeeDto> mockList = createMockBatchFeeList();
        when(batchFeeService.getBatchFeeList(anyLong()))
                .thenReturn(mockList);

        controller.getBatchFeeList(123L);

        verify(batchFeeService).getBatchFeeList(123L);
    }

    @Test
    void getBatchFeeListWithSingleResult() throws Exception {
        List<BatchFeeDto> mockList = new ArrayList<>();
        mockList.add(createMockBatchFeeDto());
        when(batchFeeService.getBatchFeeList(anyLong()))
                .thenReturn(mockList);

        List<BatchFeeDto> result = controller.getBatchFeeList(1L);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateBatchFeeCreateSuccess() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        inputDto.setBatchFeeId(null);

        BatchFeeDto savedDto = createMockBatchFeeDto();
        savedDto.setBatchFeeId(100);

        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchFeeId());
        verify(batchFeeService, times(1)).saveOrUpdateBatchFee(any(BatchFeeDto.class));
    }

    @Test
    void saveOrUpdateBatchFeeUpdateSuccess() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        inputDto.setBatchFeeId(100);

        BatchFeeDto savedDto = createMockBatchFeeDto();
        savedDto.setBatchFeeId(100);

        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchFeeId());
    }

    @Test
    void saveOrUpdateBatchFeeNullResult() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(null);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNull(result);
    }

    @Test
    void saveOrUpdateBatchFeeThrowsException() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchFee(inputDto));
    }

    @Test
    void saveOrUpdateBatchFeeWithNullBatchId() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        inputDto.setBatchId(null);

        BatchFeeDto savedDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNotNull(result);
    }


    @Test
    void saveOrUpdateBatchFeeWithNullFeeTypeId() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        inputDto.setFeeTypeId(null);

        BatchFeeDto savedDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchFeeWithSpecialCharacters() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        inputDto.setTk1Value("<script>alert('test')</script>");

        BatchFeeDto savedDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchFeeWithLargeAmount() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        inputDto.setAmount(new BigDecimal("999999999.99"));

        BatchFeeDto savedDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNotNull(result);
    }

    @Test
    void setBatchFeeServiceWorks() {
        BatchFeeService newService = mock(BatchFeeService.class);
        controller.setBatchFeeService(newService);
        assertNotNull(controller);
    }

    @Test
    void saveOrUpdateBatchFeeConcurrencyException() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenThrow(new RuntimeException("Concurrency error"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchFee(inputDto));
    }

    @Test
    void getBatchFeeListDatabaseException() throws Exception {
        when(batchFeeService.getBatchFeeList(anyLong()))
                .thenThrow(new RuntimeException("Connection timeout"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchFeeList(1L));
    }

    @Test
    void saveOrUpdateBatchFeeWithAllFieldsSet() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        inputDto.setBatchFeeId(1);
        inputDto.setBatchId(100L);
        inputDto.setFeeTypeId(10);
        inputDto.setAmount(new BigDecimal("150.75"));
        inputDto.setRate(new BigDecimal("2.5"));
        inputDto.setTk1Value("Test");

        BatchFeeDto savedDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchFeeVerifyServiceCall() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        BatchFeeDto savedDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        controller.saveOrUpdateBatchFee(inputDto);

        verify(batchFeeService).saveOrUpdateBatchFee(any(BatchFeeDto.class));
    }

    @Test
    void saveOrUpdateBatchFeeValidationException() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid data"));

        assertThrows(IllegalArgumentException.class, () ->
                controller.saveOrUpdateBatchFee(inputDto));
    }

    @Test
    void saveOrUpdateBatchFeeWithPercentageRate() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        inputDto.setRate(new BigDecimal("5.5"));

        BatchFeeDto savedDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchFeeWithNullContractId() throws Exception {
        BatchFeeDto inputDto = createMockBatchFeeDto();
        inputDto.setContractId(null);

        BatchFeeDto savedDto = createMockBatchFeeDto();
        when(batchFeeService.saveOrUpdateBatchFee(any(BatchFeeDto.class)))
                .thenReturn(savedDto);

        BatchFeeDto result = controller.saveOrUpdateBatchFee(inputDto);

        assertNotNull(result);
    }

    @Test
    void getBatchFeeListMultipleCallsVerification() throws Exception {
        List<BatchFeeDto> mockList = createMockBatchFeeList();
        when(batchFeeService.getBatchFeeList(anyLong()))
                .thenReturn(mockList);

        controller.getBatchFeeList(1L);
        controller.getBatchFeeList(1L);

        verify(batchFeeService, times(2)).getBatchFeeList(1L);
    }

    private List<BatchFeeDto> createMockBatchFeeList() {
        List<BatchFeeDto> list = new ArrayList<>();

        BatchFeeDto dto1 = createMockBatchFeeDto();
        dto1.setBatchFeeId(1);

        BatchFeeDto dto2 = createMockBatchFeeDto();
        dto2.setBatchFeeId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private BatchFeeDto createMockBatchFeeDto() {
        BatchFeeDto dto = new BatchFeeDto();
        dto.setBatchFeeId(1);
        dto.setBatchId(100L);
        dto.setFeeTypeId(10);
        dto.setAmount(new BigDecimal("50.00"));
        dto.setRate(new BigDecimal("2.5"));
        return dto;
    }
}

