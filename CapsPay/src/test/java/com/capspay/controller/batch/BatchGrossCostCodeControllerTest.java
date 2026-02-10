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
    void getBatchGrossCostCodeListWithNegativeBatchId() throws Exception {
        List<BatchGrossCostCodeDto> mockList = Collections.emptyList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(eq(-1L)))
                .thenReturn(mockList);

        List<BatchGrossCostCodeDto> result = controller.getBatchGrossCostCodeList(-1L);

        assertNotNull(result);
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
    void getBatchGrossCostCodeListVerifyServiceCall() throws Exception {
        List<BatchGrossCostCodeDto> mockList = createMockBatchGrossCostCodeList();
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenReturn(mockList);

        controller.getBatchGrossCostCodeList(123L);

        verify(batchGrossCostCodeService).getBatchGrossCostCodeList(123L);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeCreateSuccess() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setBatchGrossCostCodeId(null);

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        savedDto.setBatchGrossCostCodeId(100);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchGrossCostCodeId());
        verify(batchGrossCostCodeService, times(1)).saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeUpdateSuccess() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setBatchGrossCostCodeId(100);

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        savedDto.setBatchGrossCostCodeId(100);

        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getBatchGrossCostCodeId());
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeNullResult() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(null);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNull(result);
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
    void saveOrUpdateBatchGrossCostCodeWithNullBatchId() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setBatchId(null);

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithZeroMultiplier() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setMultiplier(0);

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithNullContractId() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setContractId(null);

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithSpecialCharacters() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setTk1Value("<script>alert('test')</script>");

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithLargeMultiplier() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setMultiplier(999);

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void setBatchGrossCostCodeServiceWorks() {
        BatchGrossCostCodeService newService = mock(BatchGrossCostCodeService.class);
        controller.setBatchGrossCostCodeService(newService);
        assertNotNull(controller);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeConcurrencyException() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenThrow(new RuntimeException("Concurrency error"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateBatchGrossCostCode(inputDto));
    }

    @Test
    void getBatchGrossCostCodeListDatabaseException() throws Exception {
        when(batchGrossCostCodeService.getBatchGrossCostCodeList(anyLong()))
                .thenThrow(new RuntimeException("Connection timeout"));

        assertThrows(RuntimeException.class, () ->
                controller.getBatchGrossCostCodeList(1L));
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithAllFieldsSet() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setBatchGrossCostCodeId(1);
        inputDto.setBatchId(100L);
        inputDto.setContractId(25);
        inputDto.setMultiplier(2);
        inputDto.setHtgPayCode("OT");
        inputDto.setDayNumber("2");

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeVerifyServiceCall() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        controller.saveOrUpdateBatchGrossCostCode(inputDto);

        verify(batchGrossCostCodeService).saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class));
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithNullHtgPayCode() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setHtgPayCode(null);

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateBatchGrossCostCodeWithDayOfWeek() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        inputDto.setDayOfWeek("Monday");

        BatchGrossCostCodeDto savedDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenReturn(savedDto);

        BatchGrossCostCodeDto result = controller.saveOrUpdateBatchGrossCostCode(inputDto);

        assertNotNull(result);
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

    @Test
    void saveOrUpdateBatchGrossCostCodeValidationException() throws Exception {
        BatchGrossCostCodeDto inputDto = createMockBatchGrossCostCodeDto();
        when(batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(any(BatchGrossCostCodeDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid data"));

        assertThrows(IllegalArgumentException.class, () ->
                controller.saveOrUpdateBatchGrossCostCode(inputDto));
    }

    private List<BatchGrossCostCodeDto> createMockBatchGrossCostCodeList() {
        List<BatchGrossCostCodeDto> list = new ArrayList<>();

        BatchGrossCostCodeDto dto1 = createMockBatchGrossCostCodeDto();
        dto1.setBatchGrossCostCodeId(1);

        BatchGrossCostCodeDto dto2 = createMockBatchGrossCostCodeDto();
        dto2.setBatchGrossCostCodeId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private BatchGrossCostCodeDto createMockBatchGrossCostCodeDto() {
        BatchGrossCostCodeDto dto = new BatchGrossCostCodeDto();
        dto.setBatchGrossCostCodeId(1);
        dto.setBatchId(100L);
        dto.setContractId(25);
        dto.setMultiplier(1);
        dto.setHtgPayCode("REG");
        dto.setDayNumber("1");
        return dto;
    }
}

