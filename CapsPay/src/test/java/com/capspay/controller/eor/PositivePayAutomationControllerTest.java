package com.capspay.controller.eor;

import com.capspay.dto.eor.PositivePayAutomationFileDto;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.service.eor.PositivePayAutomationService;
import com.capspay.utils.ResponseList;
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
class PositivePayAutomationControllerTest {

    @Mock
    private PositivePayAutomationService positivePayAutomationService;

    @Mock
    private DirectDepositAutomationService directDepositAutomationService;

    @InjectMocks
    private PositivePayAutomationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getPositivePayAutomationDataListSuccess() throws Exception {
        List<PositivePayAutomationFileDto> mockList = createMockPositivePayListWithTotal();
        when(positivePayAutomationService.getPositivePayAutomationDataList(anyInt(), anyInt(), anyString(),
                anyString(), anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);

        ResponseList<List<PositivePayAutomationFileDto>> result = controller.getPositivePayAutomationDataList(
                1, 0, "createdDate", "ASC", 10, "filter", 1);

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        assertTrue(result.getSuccess());
        assertEquals(100, result.getTotal());
    }

    @Test
    void getPositivePayAutomationDataListEmptyResult() throws Exception {
        when(positivePayAutomationService.getPositivePayAutomationDataList(anyInt(), anyInt(), anyString(),
                anyString(), anyInt(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        ResponseList<List<PositivePayAutomationFileDto>> result = controller.getPositivePayAutomationDataList(
                1, 0, "createdDate", "ASC", 10, "filter", 1);

        assertNotNull(result);
        assertTrue(result.getData().isEmpty());
        assertEquals(0, result.getTotal());
    }

    @Test
    void generatePositivePayFileSuccess() throws Exception {
        List<PositivePayAutomationFileDto> mockInputList = createMockPositivePayList();
        PositivePayAutomationFileDto mockResult = new PositivePayAutomationFileDto();
        mockResult.setCheckNumbers(new ArrayList<>());

        when(positivePayAutomationService.generatePositivePayFile(anyList()))
                .thenReturn(mockResult);
        when(directDepositAutomationService.updateChecksAsSentToBank(anyList()))
                .thenReturn(1);

        PositivePayAutomationFileDto result = controller.generatePositivePayFile(mockInputList);

        assertNotNull(result);
        verify(positivePayAutomationService, times(1)).generatePositivePayFile(anyList());
        verify(directDepositAutomationService, times(1)).updateChecksAsSentToBank(anyList());
    }

    @Test
    void generatePositivePayFileWithNullResult() throws Exception {
        List<PositivePayAutomationFileDto> mockInputList = createMockPositivePayList();

        when(positivePayAutomationService.generatePositivePayFile(anyList()))
                .thenReturn(null);

        PositivePayAutomationFileDto result = controller.generatePositivePayFile(mockInputList);

        assertNull(result);
        verify(directDepositAutomationService, never()).updateChecksAsSentToBank(anyList());
    }

    private List<PositivePayAutomationFileDto> createMockPositivePayList() {
        List<PositivePayAutomationFileDto> list = new ArrayList<>();
        list.add(new PositivePayAutomationFileDto());
        list.add(new PositivePayAutomationFileDto());
        return list;
    }

    private List<PositivePayAutomationFileDto> createMockPositivePayListWithTotal() {
        List<PositivePayAutomationFileDto> list = new ArrayList<>();
        PositivePayAutomationFileDto dto1 = new PositivePayAutomationFileDto();
        dto1.setTotalCount(100);
        list.add(dto1);

        PositivePayAutomationFileDto dto2 = new PositivePayAutomationFileDto();
        dto2.setTotalCount(100);
        list.add(dto2);

        return list;
    }
}
