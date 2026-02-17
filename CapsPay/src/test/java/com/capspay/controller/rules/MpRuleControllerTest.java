package com.capspay.controller.rules;

import com.capspay.dto.combo.MPRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.MpRuleDto;
import com.capspay.dto.rules.MpRuleHeaderDto;
import com.capspay.service.rules.MpRuleService;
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
class MpRuleControllerTest {

    @Mock
    private MpRuleService mpRuleService;

    @InjectMocks
    private MpRuleController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getMPRulesComboListSuccess() throws Exception {
        List<MPRulesComboDto> mockList = createMockMPRulesComboList();
        when(mpRuleService.getMPRulesComboList())
                .thenReturn(mockList);

        List<MPRulesComboDto> result = controller.getMPRulesComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(mpRuleService, times(1)).getMPRulesComboList();
    }

    @Test
    void getMPRulesComboListEmptyResult() throws Exception {
        when(mpRuleService.getMPRulesComboList())
                .thenReturn(Collections.emptyList());

        List<MPRulesComboDto> result = controller.getMPRulesComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMPRulesComboListThrowsException() throws Exception {
        when(mpRuleService.getMPRulesComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getMPRulesComboList());
    }

    @Test
    void getMPRulesListSuccess() throws Exception {
        List<MpRuleDto> mockList = createMockMpRuleList();
        when(mpRuleService.getMPRulesList())
                .thenReturn(mockList);

        List<MpRuleDto> result = controller.getMPRulesList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(mpRuleService, times(1)).getMPRulesList();
    }

    @Test
    void getMPRulesListEmptyResult() throws Exception {
        when(mpRuleService.getMPRulesList())
                .thenReturn(Collections.emptyList());

        List<MpRuleDto> result = controller.getMPRulesList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMPRulesListThrowsException() throws Exception {
        when(mpRuleService.getMPRulesList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getMPRulesList());
    }

    @Test
    void getMPRulesEffectiveDatesSuccess() throws Exception {
        Integer mpRuleId = 1;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(mpRuleService.getMPRulesEffectiveDates(mpRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getMPRulesEffectiveDates(mpRuleId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(mpRuleService, times(1)).getMPRulesEffectiveDates(mpRuleId);
    }

    @Test
    void getMPRulesEffectiveDatesEmptyResult() throws Exception {
        Integer mpRuleId = 1;
        when(mpRuleService.getMPRulesEffectiveDates(mpRuleId))
                .thenReturn(Collections.emptyList());

        List<RulesEffectiveDateComboDto> result = controller.getMPRulesEffectiveDates(mpRuleId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMPRulesEffectiveDatesThrowsException() throws Exception {
        Integer mpRuleId = 1;
        when(mpRuleService.getMPRulesEffectiveDates(mpRuleId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getMPRulesEffectiveDates(mpRuleId));
    }

    @Test
    void getMpHeaderDetailsListSuccess() throws Exception {
        Integer mpRuleId = 1;
        String effectiveDate = "2024-01-01";
        MpRuleHeaderDto mockDto = new MpRuleHeaderDto();
        when(mpRuleService.getMpHeaderDetailsList(mpRuleId, effectiveDate))
                .thenReturn(mockDto);

        MpRuleHeaderDto result = controller.getMpHeaderDetailsList(mpRuleId, effectiveDate);

        assertNotNull(result);
        verify(mpRuleService, times(1)).getMpHeaderDetailsList(mpRuleId, effectiveDate);
    }

    @Test
    void getMpHeaderDetailsListThrowsException() throws Exception {
        Integer mpRuleId = 1;
        String effectiveDate = "2024-01-01";
        when(mpRuleService.getMpHeaderDetailsList(mpRuleId, effectiveDate))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getMpHeaderDetailsList(mpRuleId, effectiveDate));
    }

    @Test
    void saveOrUpdateMpRuleSuccess() throws Exception {
        MpRuleDto dto = createMockMpRuleDto();
        when(mpRuleService.saveOrUpdateMpRule(any(MpRuleDto.class)))
                .thenReturn(dto);

        MpRuleDto result = controller.saveOrUpdateMpRule(dto);

        assertNotNull(result);
        verify(mpRuleService, times(1)).saveOrUpdateMpRule(any(MpRuleDto.class));
    }

    @Test
    void saveOrUpdateMpRuleThrowsException() throws Exception {
        MpRuleDto dto = createMockMpRuleDto();
        when(mpRuleService.saveOrUpdateMpRule(any(MpRuleDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateMpRule(dto));
    }

    @Test
    void setMpRulesServiceTest() {
        MpRuleService newService = mock(MpRuleService.class);
        controller.setMpRulesService(newService);
        assertDoesNotThrow(() -> controller.setMpRulesService(newService));
    }

    @Test
    void getMPRulesComboListReturnsNull() throws Exception {
        when(mpRuleService.getMPRulesComboList())
                .thenReturn(null);

        List<MPRulesComboDto> result = controller.getMPRulesComboList();

        assertNull(result);
    }

    @Test
    void getMPRulesListReturnsNull() throws Exception {
        when(mpRuleService.getMPRulesList())
                .thenReturn(null);

        List<MpRuleDto> result = controller.getMPRulesList();

        assertNull(result);
    }

    @Test
    void getMPRulesEffectiveDatesReturnsNull() throws Exception {
        Integer mpRuleId = 1;
        when(mpRuleService.getMPRulesEffectiveDates(mpRuleId))
                .thenReturn(null);

        List<RulesEffectiveDateComboDto> result = controller.getMPRulesEffectiveDates(mpRuleId);

        assertNull(result);
    }

    @Test
    void getMpHeaderDetailsListReturnsNull() throws Exception {
        Integer mpRuleId = 1;
        String effectiveDate = "2024-01-01";
        when(mpRuleService.getMpHeaderDetailsList(mpRuleId, effectiveDate))
                .thenReturn(null);

        MpRuleHeaderDto result = controller.getMpHeaderDetailsList(mpRuleId, effectiveDate);

        assertNull(result);
    }

    @Test
    void saveOrUpdateMpRuleReturnsNull() throws Exception {
        MpRuleDto dto = createMockMpRuleDto();
        when(mpRuleService.saveOrUpdateMpRule(any(MpRuleDto.class)))
                .thenReturn(null);

        MpRuleDto result = controller.saveOrUpdateMpRule(dto);

        assertNull(result);
    }

    @Test
    void getMPRulesEffectiveDatesWithNullMpRuleId() throws Exception {
        Integer mpRuleId = null;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(mpRuleService.getMPRulesEffectiveDates(mpRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getMPRulesEffectiveDates(mpRuleId);

        assertNotNull(result);
    }

    @Test
    void getMpHeaderDetailsListWithNullEffectiveDate() throws Exception {
        Integer mpRuleId = 1;
        String effectiveDate = null;
        MpRuleHeaderDto mockDto = new MpRuleHeaderDto();
        when(mpRuleService.getMpHeaderDetailsList(mpRuleId, effectiveDate))
                .thenReturn(mockDto);

        MpRuleHeaderDto result = controller.getMpHeaderDetailsList(mpRuleId, effectiveDate);

        assertNotNull(result);
    }

    @Test
    void setMpRulesServiceWithNull() {
        assertDoesNotThrow(() -> controller.setMpRulesService(null));
    }

    @Test
    void saveOrUpdateMpRuleWithNullDto() throws Exception {
        when(mpRuleService.saveOrUpdateMpRule(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateMpRule(null));
    }

    @Test
    void getMPRulesComboListThrowsNullPointerException() throws Exception {
        when(mpRuleService.getMPRulesComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getMPRulesComboList());
    }

    @Test
    void getMPRulesListThrowsNullPointerException() throws Exception {
        when(mpRuleService.getMPRulesList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getMPRulesList());
    }

    private List<MPRulesComboDto> createMockMPRulesComboList() {
        List<MPRulesComboDto> list = new ArrayList<>();
        MPRulesComboDto dto1 = new MPRulesComboDto();
        list.add(dto1);

        MPRulesComboDto dto2 = new MPRulesComboDto();
        list.add(dto2);

        return list;
    }

    private List<MpRuleDto> createMockMpRuleList() {
        List<MpRuleDto> list = new ArrayList<>();
        MpRuleDto dto1 = new MpRuleDto();
        list.add(dto1);

        MpRuleDto dto2 = new MpRuleDto();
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

    private MpRuleDto createMockMpRuleDto() {
        MpRuleDto dto = new MpRuleDto();
        return dto;
    }
}
