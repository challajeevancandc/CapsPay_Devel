package com.capspay.controller.rules;

import com.capspay.dto.combo.ConsecDayRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayRulesDetailDto;
import com.capspay.dto.rules.ConsecDayRuleDto;
import com.capspay.service.rules.ConsecDayRulesService;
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
class ConsecDayRulesControllerTest {

    @Mock
    private ConsecDayRulesService consecDayRulesService;

    @InjectMocks
    private ConsecDayRulesController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getConsecDayRulesComboListSuccess() throws Exception {
        List<ConsecDayRulesComboDto> mockList = createMockConsecDayRulesComboList();
        when(consecDayRulesService.getConsecDayRulesComboList())
                .thenReturn(mockList);

        List<ConsecDayRulesComboDto> result = controller.getConsecDayRulesComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(consecDayRulesService, times(1)).getConsecDayRulesComboList();
    }

    @Test
    void getConsecDayRulesComboListEmptyResult() throws Exception {
        when(consecDayRulesService.getConsecDayRulesComboList())
                .thenReturn(Collections.emptyList());

        List<ConsecDayRulesComboDto> result = controller.getConsecDayRulesComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getConsecDayRulesComboListThrowsException() throws Exception {
        when(consecDayRulesService.getConsecDayRulesComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getConsecDayRulesComboList());
    }

    @Test
    void getConsecDayRuleListSuccess() throws Exception {
        List<ConsecDayRuleDto> mockList = createMockConsecDayRuleList();
        when(consecDayRulesService.getConsecDayRuleList())
                .thenReturn(mockList);

        List<ConsecDayRuleDto> result = controller.getConsecDayRuleList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(consecDayRulesService, times(1)).getConsecDayRuleList();
    }

    @Test
    void getConsecDayRuleListEmptyResult() throws Exception {
        when(consecDayRulesService.getConsecDayRuleList())
                .thenReturn(Collections.emptyList());

        List<ConsecDayRuleDto> result = controller.getConsecDayRuleList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getConsecDayRuleListThrowsException() throws Exception {
        when(consecDayRulesService.getConsecDayRuleList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getConsecDayRuleList());
    }

    @Test
    void getConsecDayRuleEfectiveDateComboListSuccess() throws Exception {
        Integer consecutiveDayRuleId = 1;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(consecDayRulesService.getConsecDayRuleEfectiveDateList(consecutiveDayRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getConsecDayRuleEfectiveDateComboList(consecutiveDayRuleId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(consecDayRulesService, times(1)).getConsecDayRuleEfectiveDateList(consecutiveDayRuleId);
    }

    @Test
    void getConsecDayRuleEfectiveDateComboListEmptyResult() throws Exception {
        Integer consecutiveDayRuleId = 1;
        when(consecDayRulesService.getConsecDayRuleEfectiveDateList(consecutiveDayRuleId))
                .thenReturn(Collections.emptyList());

        List<RulesEffectiveDateComboDto> result = controller.getConsecDayRuleEfectiveDateComboList(consecutiveDayRuleId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getConsecDayRuleEfectiveDateComboListThrowsException() throws Exception {
        Integer consecutiveDayRuleId = 1;
        when(consecDayRulesService.getConsecDayRuleEfectiveDateList(consecutiveDayRuleId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getConsecDayRuleEfectiveDateComboList(consecutiveDayRuleId));
    }

    @Test
    void getConsecDayRuleHeaderDetailsListSuccess() throws Exception {
        Integer consecutiveDayRuleId = 1;
        String effectiveDate = "2024-01-01";
        List<ConsecDayRulesDetailDto> mockList = createMockConsecDayRulesDetailList();
        when(consecDayRulesService.getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, effectiveDate))
                .thenReturn(mockList);

        List<ConsecDayRulesDetailDto> result = controller.getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, effectiveDate);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(consecDayRulesService, times(1)).getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, effectiveDate);
    }

    @Test
    void getConsecDayRuleHeaderDetailsListThrowsException() throws Exception {
        Integer consecutiveDayRuleId = 1;
        String effectiveDate = "2024-01-01";
        when(consecDayRulesService.getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, effectiveDate))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, effectiveDate));
    }

    @Test
    void saveOrUpdateConsecDayRuleSuccess() throws Exception {
        ConsecDayRuleDto dto = createMockConsecDayRuleDto();
        when(consecDayRulesService.saveOrUpdateConsecDayRules(any(ConsecDayRuleDto.class)))
                .thenReturn(dto);

        ConsecDayRuleDto result = controller.saveOrUpdateConsecDayRule(dto);

        assertNotNull(result);
        verify(consecDayRulesService, times(1)).saveOrUpdateConsecDayRules(any(ConsecDayRuleDto.class));
    }

    @Test
    void saveOrUpdateConsecDayRuleThrowsException() throws Exception {
        ConsecDayRuleDto dto = createMockConsecDayRuleDto();
        when(consecDayRulesService.saveOrUpdateConsecDayRules(any(ConsecDayRuleDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateConsecDayRule(dto));
    }

    @Test
    void setConsecDayRulesServiceTest() {
        ConsecDayRulesService newService = mock(ConsecDayRulesService.class);
        controller.setConsecDayRulesService(newService);
        assertDoesNotThrow(() -> controller.setConsecDayRulesService(newService));
    }

    @Test
    void getConsecDayRulesComboListReturnsNull() throws Exception {
        when(consecDayRulesService.getConsecDayRulesComboList())
                .thenReturn(null);

        List<ConsecDayRulesComboDto> result = controller.getConsecDayRulesComboList();

        assertNull(result);
    }

    @Test
    void getConsecDayRuleListReturnsNull() throws Exception {
        when(consecDayRulesService.getConsecDayRuleList())
                .thenReturn(null);

        List<ConsecDayRuleDto> result = controller.getConsecDayRuleList();

        assertNull(result);
    }

    @Test
    void saveOrUpdateConsecDayRuleReturnsNull() throws Exception {
        ConsecDayRuleDto dto = createMockConsecDayRuleDto();
        when(consecDayRulesService.saveOrUpdateConsecDayRules(any(ConsecDayRuleDto.class)))
                .thenReturn(null);

        ConsecDayRuleDto result = controller.saveOrUpdateConsecDayRule(dto);

        assertNull(result);
    }

    @Test
    void setConsecDayRulesServiceWithNull() {
        assertDoesNotThrow(() -> controller.setConsecDayRulesService(null));
    }

    @Test
    void getConsecDayRulesComboListThrowsNullPointerException() throws Exception {
        when(consecDayRulesService.getConsecDayRulesComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getConsecDayRulesComboList());
    }

    @Test
    void saveOrUpdateConsecDayRuleWithNullDto() throws Exception {
        when(consecDayRulesService.saveOrUpdateConsecDayRules(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateConsecDayRule(null));
    }

    @Test
    void getConsecDayRuleEfectiveDateComboListWithNullId() throws Exception {
        Integer consecutiveDayRuleId = null;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(consecDayRulesService.getConsecDayRuleEfectiveDateList(consecutiveDayRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getConsecDayRuleEfectiveDateComboList(consecutiveDayRuleId);

        assertNotNull(result);
    }

    @Test
    void getConsecDayRuleHeaderDetailsListWithNullEffectiveDate() throws Exception {
        Integer consecutiveDayRuleId = 1;
        String effectiveDate = null;
        List<ConsecDayRulesDetailDto> mockList = createMockConsecDayRulesDetailList();
        when(consecDayRulesService.getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, effectiveDate))
                .thenReturn(mockList);

        List<ConsecDayRulesDetailDto> result = controller.getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, effectiveDate);

        assertNotNull(result);
    }

    private List<ConsecDayRulesComboDto> createMockConsecDayRulesComboList() {
        List<ConsecDayRulesComboDto> list = new ArrayList<>();
        ConsecDayRulesComboDto dto1 = new ConsecDayRulesComboDto();
        list.add(dto1);

        ConsecDayRulesComboDto dto2 = new ConsecDayRulesComboDto();
        list.add(dto2);

        return list;
    }

    private List<ConsecDayRuleDto> createMockConsecDayRuleList() {
        List<ConsecDayRuleDto> list = new ArrayList<>();
        ConsecDayRuleDto dto1 = new ConsecDayRuleDto();
        list.add(dto1);

        ConsecDayRuleDto dto2 = new ConsecDayRuleDto();
        list.add(dto2);

        return list;
    }

    private List<RulesEffectiveDateComboDto> createMockEffectiveDateList() {
        List<RulesEffectiveDateComboDto> list = new ArrayList<>();
        RulesEffectiveDateComboDto dto1 = new RulesEffectiveDateComboDto();
        list.add(dto1);

        RulesEffectiveDateComboDto dto2 = new RulesEffectiveDateComboDto();
        list.add(dto2);

        return list;
    }

    private List<ConsecDayRulesDetailDto> createMockConsecDayRulesDetailList() {
        List<ConsecDayRulesDetailDto> list = new ArrayList<>();
        ConsecDayRulesDetailDto dto1 = new ConsecDayRulesDetailDto();
        list.add(dto1);

        ConsecDayRulesDetailDto dto2 = new ConsecDayRulesDetailDto();
        list.add(dto2);

        return list;
    }

    private ConsecDayRuleDto createMockConsecDayRuleDto() {
        ConsecDayRuleDto dto = new ConsecDayRuleDto();
        return dto;
    }
}
