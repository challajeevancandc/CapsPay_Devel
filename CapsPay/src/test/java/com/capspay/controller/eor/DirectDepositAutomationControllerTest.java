package com.capspay.controller.eor;

import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.dto.eor.PaymentRecordUpdateDto;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.utils.ResponseList;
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
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class DirectDepositAutomationControllerTest {

    @Mock
    private DirectDepositAutomationService directDepositAutomationService;

    @InjectMocks
    private DirectDepositAutomationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getDirectDepositAutomationListSuccess() throws Exception {
        List<DirectDepositAutomationDto> mockList = createMockDirectDepositAutomationList();
        when(directDepositAutomationService.getDirectDepositAutomationList(anyInt(), anyInt(), anyString(), 
                anyString(), anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);

        ResponseList<List<DirectDepositAutomationDto>> result = controller.getDirectDepositAutomationList(
                1, 0, "col", "asc", 10, "filter", 1);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(2, result.getTotal());
        verify(directDepositAutomationService, times(1)).getDirectDepositAutomationList(
                anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyString(), anyInt());
    }

    @Test
    void getDirectDepositAutomationListWithNullFilter() throws Exception {
        List<DirectDepositAutomationDto> mockList = createMockDirectDepositAutomationList();
        when(directDepositAutomationService.getDirectDepositAutomationList(anyInt(), anyInt(), anyString(), 
                anyString(), anyInt(), any(), anyInt()))
                .thenReturn(mockList);

        ResponseList<List<DirectDepositAutomationDto>> result = controller.getDirectDepositAutomationList(
                1, 0, "col", "asc", 10, null, 1);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void getDirectDepositAutomationListEmptyResult() throws Exception {
        when(directDepositAutomationService.getDirectDepositAutomationList(anyInt(), anyInt(), anyString(), 
                anyString(), anyInt(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        ResponseList<List<DirectDepositAutomationDto>> result = controller.getDirectDepositAutomationList(
                1, 0, "col", "asc", 10, "filter", 1);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(0, result.getTotal());
    }

    @Test
    void getDirectDepositAutomationListThrowsException() throws Exception {
        when(directDepositAutomationService.getDirectDepositAutomationList(anyInt(), anyInt(), anyString(), 
                anyString(), anyInt(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getDirectDepositAutomationList(
                1, 0, "col", "asc", 10, "filter", 1));
    }

    @Test
    void generateDDFileSuccess() throws Exception {
        List<DirectDepositAutomationDto> mockInputList = createMockDirectDepositAutomationList();
        List<DirectDepositAutomationDto> mockResultList = createMockGeneratedDDList();
        
        when(directDepositAutomationService.getLatestBatchNumber()).thenReturn(100);
        when(directDepositAutomationService.generateDDFile(anyList())).thenReturn(mockResultList.get(0));
        doNothing().when(directDepositAutomationService).updateBatchNumberForBank(anyInt(), anyInt());
        when(directDepositAutomationService.updateChecksAsSentToBank(anyList())).thenReturn(1);

        List<DirectDepositAutomationDto> result = controller.generateDDFile(mockInputList);

        assertNotNull(result);
        assertFalse(result.isEmpty());
        verify(directDepositAutomationService, times(1)).getLatestBatchNumber();
    }

    @Test
    void generateDDFileThrowsException() throws Exception {
        List<DirectDepositAutomationDto> mockInputList = createMockDirectDepositAutomationList();
        
        when(directDepositAutomationService.getLatestBatchNumber())
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.generateDDFile(mockInputList));
    }

    private List<DirectDepositAutomationDto> createMockDirectDepositAutomationList() {
        List<DirectDepositAutomationDto> list = new ArrayList<>();
        
        DirectDepositAutomationDto dto1 = new DirectDepositAutomationDto();
        dto1.setBankId(1);
        dto1.setDdEffectiveDate("2024-01-15");
        dto1.setTotalCount(2);
        dto1.setCheckAmount(new BigDecimal("1000.00"));
        list.add(dto1);
        
        DirectDepositAutomationDto dto2 = new DirectDepositAutomationDto();
        dto2.setBankId(1);
        dto2.setDdEffectiveDate("2024-01-15");
        dto2.setTotalCount(2);
        dto2.setCheckAmount(new BigDecimal("1500.00"));
        list.add(dto2);
        
        return list;
    }

    private List<DirectDepositAutomationDto> createMockGeneratedDDList() {
        List<DirectDepositAutomationDto> list = new ArrayList<>();
        
        DirectDepositAutomationDto dto = new DirectDepositAutomationDto();
        dto.setGeneratedFileName("DD_File_100.txt");
        dto.setCheckNumbers(new ArrayList<PaymentRecordUpdateDto>());
        dto.setBatchNumber(100);
        dto.setSize(2L);
        list.add(dto);
        
        return list;
    }
}
