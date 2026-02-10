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
    void getBatchOtherPayCostCodeListWithNegativeBatchId() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = Collections.emptyList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(eq(-1L), anyInt()))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(-1L, 100);

        assertNotNull(result);
    }

    @Test
    void getBatchOtherPayCostCodeListWithZeroContractId() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = Collections.emptyList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), eq(0)))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(1L, 0);

        assertNotNull(result);
    }

    @Test
    void getBatchOtherPayCostCodeListWithNegativeContractId() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = Collections.emptyList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), eq(-1)))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(1L, -1);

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
    void getBatchOtherPayCostCodeListWithLargeContractId() throws Exception {
        List<BatchOtherPayCostCodeDto> mockList = createMockBatchOtherPayCostCodeList();
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), eq(999999)))
                .thenReturn(mockList);

        List<BatchOtherPayCostCodeDto> result = controller.getBatchOtherPayCostCodeList(1L, 999999);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeCreateSuccess() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setBatchOtherPayCostCodeId(null);

        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        savedDto.setBatchOtherPayCostCodeId(100);

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchOtherPayCostCodeId());
        verify(batchOtherPayCostCodeService, times(1)).saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeUpdateSuccess() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setBatchOtherPayCostCodeId(100);

        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        savedDto.setBatchOtherPayCostCodeId(100);

        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchOtherPayCostCodeId());
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeNullResult() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(null);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNull(result);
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
    void saveOrUpdateBatchOtherPayCostCodeWithNullBatchId() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setBatchId(null);

        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithNullContractId() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setContractId(null);

        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithNullOtherPayDefinitionId() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setOtherPayDefinitionId(null);

        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithSpecialCharacters() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setTk1Value("<script>alert('test')</script>");

        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithEffectiveDate() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setEffectiveDate("2024-12-31");

        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void setBatchOtherPayCostCodeServiceWorks() {
        BatchOtherPayCostCodeService newService = mock(BatchOtherPayCostCodeService.class);
        controller.setBatchOtherPayCostCodeService(newService);
        assertNotNull(controller);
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

    @Test
    void saveOrUpdateBatchOtherPayCostCodeConcurrencyException() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenThrow(new RuntimeException("Concurrency error"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchOtherPayCostCode(inputDto));
    }

    @Test
    void getBatchOtherPayCostCodeListDatabaseException() throws Exception {
        when(batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(anyLong(), anyInt()))
                .thenThrow(new RuntimeException("Connection timeout"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchOtherPayCostCodeList(1L, 100));
    }

    @Test
    void saveOrUpdateBatchOtherPayCostCodeWithAllFieldsSet() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        inputDto.setBatchOtherPayCostCodeId(1);
        inputDto.setBatchId(100L);
        inputDto.setContractId(50);
        inputDto.setOtherPayDefinitionId(25);
        inputDto.setEffectiveDate("2024-01-01");
        inputDto.setTk1Value("Test");

        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchOtherPayCostCodeDto result = controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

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
    void saveOrUpdateBatchOtherPayCostCodeVerifyServiceCall() throws Exception {
        BatchOtherPayCostCodeDto inputDto = createMockBatchOtherPayCostCodeDto();
        BatchOtherPayCostCodeDto savedDto = createMockBatchOtherPayCostCodeDto();
        when(batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class)))
                .thenReturn(savedDto);

        controller.saveOrUpdateBatchOtherPayCostCode(inputDto);

        verify(batchOtherPayCostCodeService).saveOrUpdateBatchOtherPayCostCode(any(BatchOtherPayCostCodeDto.class));
    }

    private List<BatchOtherPayCostCodeDto> createMockBatchOtherPayCostCodeList() {
        List<BatchOtherPayCostCodeDto> list = new ArrayList<>();

        BatchOtherPayCostCodeDto dto1 = createMockBatchOtherPayCostCodeDto();
        dto1.setBatchOtherPayCostCodeId(1);

        BatchOtherPayCostCodeDto dto2 = createMockBatchOtherPayCostCodeDto();
        dto2.setBatchOtherPayCostCodeId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private BatchOtherPayCostCodeDto createMockBatchOtherPayCostCodeDto() {
        BatchOtherPayCostCodeDto dto = new BatchOtherPayCostCodeDto();
        dto.setBatchOtherPayCostCodeId(1);
        dto.setBatchId(100L);
        dto.setContractId(50);
        dto.setOtherPayDefinitionId(25);
        dto.setEffectiveDate("2024-01-01");
        return dto;
    }
}

