package com.capspay.controller.rules;

import com.capspay.dto.combo.ConsecDayPayBandComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayPayBandDetailDto;
import com.capspay.dto.rules.ConsecDayPayBandDto;
import com.capspay.service.rules.ConsecDayPayBandService;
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
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ConsecDayPayBandControllerTest {

    @Mock
    private ConsecDayPayBandService consecDayPayBandService;

    @InjectMocks
    private ConsecDayPayBandController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getConsecDayPayBandComboListSuccess() throws Exception {
        List<ConsecDayPayBandComboDto> mockList = createMockConsecDayPayBandComboList();
        when(consecDayPayBandService.getConsecDayPayBandComboList())
                .thenReturn(mockList);

        List<ConsecDayPayBandComboDto> result = controller.getConsecDayPayBandComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(consecDayPayBandService, times(1)).getConsecDayPayBandComboList();
    }

    @Test
    void getConsecDayPayBandComboListEmptyResult() throws Exception {
        when(consecDayPayBandService.getConsecDayPayBandComboList())
                .thenReturn(Collections.emptyList());

        List<ConsecDayPayBandComboDto> result = controller.getConsecDayPayBandComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getConsecDayPayBandComboListThrowsException() throws Exception {
        when(consecDayPayBandService.getConsecDayPayBandComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getConsecDayPayBandComboList());
    }

    @Test
    void getConsecDayPayBandListSuccess() throws Exception {
        List<ConsecDayPayBandDto> mockList = createMockConsecDayPayBandList();
        when(consecDayPayBandService.getConsecDayPayBandList())
                .thenReturn(mockList);

        List<ConsecDayPayBandDto> result = controller.getConsecDayPayBandList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(consecDayPayBandService, times(1)).getConsecDayPayBandList();
    }

    @Test
    void getConsecDayPayBandListEmptyResult() throws Exception {
        when(consecDayPayBandService.getConsecDayPayBandList())
                .thenReturn(Collections.emptyList());

        List<ConsecDayPayBandDto> result = controller.getConsecDayPayBandList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getConsecDayPayBandListThrowsException() throws Exception {
        when(consecDayPayBandService.getConsecDayPayBandList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getConsecDayPayBandList());
    }

    @Test
    void getConsecDayPayBandEfectiveDateComboListSuccess() throws Exception {
        List<RulesEffectiveDateComboDto> mockList = createMockRulesEffectiveDateComboList();
        when(consecDayPayBandService.getConsecDayPayBandRuleEfectiveDateList(anyInt()))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getConsecDayPayBandEfectiveDateComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(consecDayPayBandService, times(1)).getConsecDayPayBandRuleEfectiveDateList(anyInt());
    }

    @Test
    void getConsecDayPayBandEfectiveDateComboListEmptyResult() throws Exception {
        when(consecDayPayBandService.getConsecDayPayBandRuleEfectiveDateList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<RulesEffectiveDateComboDto> result = controller.getConsecDayPayBandEfectiveDateComboList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getConsecDayPayBandEfectiveDateComboListThrowsException() throws Exception {
        when(consecDayPayBandService.getConsecDayPayBandRuleEfectiveDateList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getConsecDayPayBandEfectiveDateComboList(1));
    }

    @Test
    void getConsecDayPayBandDetailListSuccess() throws Exception {
        List<ConsecDayPayBandDetailDto> mockList = createMockConsecDayPayBandDetailList();
        when(consecDayPayBandService.getConsecDayPayBandDetailList(anyInt(), anyString()))
                .thenReturn(mockList);

        List<ConsecDayPayBandDetailDto> result = controller.getConsecDayPayBandDetailList(1, "2024-01-01");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(consecDayPayBandService, times(1)).getConsecDayPayBandDetailList(anyInt(), anyString());
    }

    @Test
    void getConsecDayPayBandDetailListEmptyResult() throws Exception {
        when(consecDayPayBandService.getConsecDayPayBandDetailList(anyInt(), anyString()))
                .thenReturn(Collections.emptyList());

        List<ConsecDayPayBandDetailDto> result = controller.getConsecDayPayBandDetailList(1, "2024-01-01");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getConsecDayPayBandDetailListThrowsException() throws Exception {
        when(consecDayPayBandService.getConsecDayPayBandDetailList(anyInt(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getConsecDayPayBandDetailList(1, "2024-01-01"));
    }

    @Test
    void saveOrUpdateConsecDayPayBandSuccess() throws Exception {
        ConsecDayPayBandDto dto = createMockConsecDayPayBandDto();
        when(consecDayPayBandService.saveOrUpdateConsecDayPayBand(any(ConsecDayPayBandDto.class)))
                .thenReturn(dto);

        ConsecDayPayBandDto result = controller.saveOrUpdateConsecDayPayBand(dto);

        assertNotNull(result);
        verify(consecDayPayBandService, times(1)).saveOrUpdateConsecDayPayBand(any(ConsecDayPayBandDto.class));
    }

    @Test
    void saveOrUpdateConsecDayPayBandThrowsException() throws Exception {
        ConsecDayPayBandDto dto = createMockConsecDayPayBandDto();
        when(consecDayPayBandService.saveOrUpdateConsecDayPayBand(any(ConsecDayPayBandDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateConsecDayPayBand(dto));
    }

    @Test
    void setConsecDayPayBandServiceTest() {
        ConsecDayPayBandService newService = mock(ConsecDayPayBandService.class);
        controller.setConsecDayPayBandService(newService);
        assertDoesNotThrow(() -> controller.setConsecDayPayBandService(newService));
    }

    @Test
    void saveOrUpdateConsecDayPayBandWithNullDto() throws Exception {
        when(consecDayPayBandService.saveOrUpdateConsecDayPayBand(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateConsecDayPayBand(null));
    }

    @Test
    void getConsecDayPayBandDetailListWithNullEffectiveDate() throws Exception {
        List<ConsecDayPayBandDetailDto> mockList = createMockConsecDayPayBandDetailList();
        when(consecDayPayBandService.getConsecDayPayBandDetailList(anyInt(), isNull()))
                .thenReturn(mockList);

        List<ConsecDayPayBandDetailDto> result = controller.getConsecDayPayBandDetailList(1, null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    private List<ConsecDayPayBandComboDto> createMockConsecDayPayBandComboList() {
        List<ConsecDayPayBandComboDto> list = new ArrayList<>();
        ConsecDayPayBandComboDto dto1 = new ConsecDayPayBandComboDto();
        list.add(dto1);

        ConsecDayPayBandComboDto dto2 = new ConsecDayPayBandComboDto();
        list.add(dto2);

        return list;
    }

    private List<ConsecDayPayBandDto> createMockConsecDayPayBandList() {
        List<ConsecDayPayBandDto> list = new ArrayList<>();
        ConsecDayPayBandDto dto1 = new ConsecDayPayBandDto();
        list.add(dto1);

        ConsecDayPayBandDto dto2 = new ConsecDayPayBandDto();
        list.add(dto2);

        return list;
    }

    private List<RulesEffectiveDateComboDto> createMockRulesEffectiveDateComboList() {
        List<RulesEffectiveDateComboDto> list = new ArrayList<>();
        RulesEffectiveDateComboDto dto1 = new RulesEffectiveDateComboDto();
        list.add(dto1);

        RulesEffectiveDateComboDto dto2 = new RulesEffectiveDateComboDto();
        list.add(dto2);

        return list;
    }

    private List<ConsecDayPayBandDetailDto> createMockConsecDayPayBandDetailList() {
        List<ConsecDayPayBandDetailDto> list = new ArrayList<>();
        ConsecDayPayBandDetailDto dto1 = new ConsecDayPayBandDetailDto();
        list.add(dto1);

        ConsecDayPayBandDetailDto dto2 = new ConsecDayPayBandDetailDto();
        list.add(dto2);

        return list;
    }

    private ConsecDayPayBandDto createMockConsecDayPayBandDto() {
        ConsecDayPayBandDto dto = new ConsecDayPayBandDto();
        return dto;
    }
}
