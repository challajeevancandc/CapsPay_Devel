package com.capspay.controller.rules;

import com.capspay.dto.combo.OtRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtRuleDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.service.rules.OtRuleService;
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
class OtRulesControllerTest {

    @Mock
    private OtRuleService otRuleService;

    @InjectMocks
    private OtRulesController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getOtRulesComboListSuccess() throws Exception {
        List<OtRuleComboDto> mockList = createMockOtRuleComboList();
        when(otRuleService.getOtRuleComboList())
                .thenReturn(mockList);

        List<OtRuleComboDto> result = controller.getOtRulesComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otRuleService, times(1)).getOtRuleComboList();
    }

    @Test
    void getOtRulesComboListEmptyResult() throws Exception {
        when(otRuleService.getOtRuleComboList())
                .thenReturn(Collections.emptyList());

        List<OtRuleComboDto> result = controller.getOtRulesComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOtRulesComboListThrowsException() throws Exception {
        when(otRuleService.getOtRuleComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOtRulesComboList());
    }

    @Test
    void getOtRuleListSuccess() throws Exception {
        List<OtRuleDto> mockList = createMockOtRuleList();
        when(otRuleService.getOtRuleList())
                .thenReturn(mockList);

        List<OtRuleDto> result = controller.getOtRuleList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otRuleService, times(1)).getOtRuleList();
    }

    @Test
    void getOtRuleListEmptyResult() throws Exception {
        when(otRuleService.getOtRuleList())
                .thenReturn(Collections.emptyList());

        List<OtRuleDto> result = controller.getOtRuleList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOtRuleListThrowsException() throws Exception {
        when(otRuleService.getOtRuleList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOtRuleList());
    }

    @Test
    void getOtRuleEffectiveDatesSuccess() throws Exception {
        Integer otRuleId = 1;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(otRuleService.getOtRuleEffectiveDateList(otRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getOtRuleEffectiveDates(otRuleId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otRuleService, times(1)).getOtRuleEffectiveDateList(otRuleId);
    }

    @Test
    void getOtRuleEffectiveDatesEmptyResult() throws Exception {
        Integer otRuleId = 1;
        when(otRuleService.getOtRuleEffectiveDateList(otRuleId))
                .thenReturn(Collections.emptyList());

        List<RulesEffectiveDateComboDto> result = controller.getOtRuleEffectiveDates(otRuleId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOtRuleEffectiveDatesThrowsException() throws Exception {
        Integer otRuleId = 1;
        when(otRuleService.getOtRuleEffectiveDateList(otRuleId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOtRuleEffectiveDates(otRuleId));
    }

    @Test
    void getOtRuleHeaderDetailsSuccess() throws Exception {
        Integer otRuleId = 1;
        String effectiveDate = "2024-01-01";
        OtRuleHeaderDto mockDto = new OtRuleHeaderDto();
        when(otRuleService.getOtHeaderDetailsList(otRuleId, effectiveDate))
                .thenReturn(mockDto);

        OtRuleHeaderDto result = controller.getOtRuleHeaderDetails(otRuleId, effectiveDate);

        assertNotNull(result);
        verify(otRuleService, times(1)).getOtHeaderDetailsList(otRuleId, effectiveDate);
    }

    @Test
    void getOtRuleHeaderDetailsThrowsException() throws Exception {
        Integer otRuleId = 1;
        String effectiveDate = "2024-01-01";
        when(otRuleService.getOtHeaderDetailsList(otRuleId, effectiveDate))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOtRuleHeaderDetails(otRuleId, effectiveDate));
    }

    @Test
    void saveOrUpdateOtRuleSuccess() throws Exception {
        OtRuleDto dto = createMockOtRuleDto();
        when(otRuleService.saveOrUpdateOtRule(any(OtRuleDto.class)))
                .thenReturn(dto);

        OtRuleDto result = controller.saveOrUpdateOtRule(dto);

        assertNotNull(result);
        verify(otRuleService, times(1)).saveOrUpdateOtRule(any(OtRuleDto.class));
    }

    @Test
    void saveOrUpdateOtRuleThrowsException() throws Exception {
        OtRuleDto dto = createMockOtRuleDto();
        when(otRuleService.saveOrUpdateOtRule(any(OtRuleDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateOtRule(dto));
    }

    @Test
    void setOtRuleServiceTest() {
        OtRuleService newService = mock(OtRuleService.class);
        controller.setOtRuleService(newService);
        assertDoesNotThrow(() -> controller.setOtRuleService(newService));
    }

    @Test
    void getOtRulesComboListReturnsNull() throws Exception {
        when(otRuleService.getOtRuleComboList())
                .thenReturn(null);

        List<OtRuleComboDto> result = controller.getOtRulesComboList();

        assertNull(result);
    }

    @Test
    void getOtRuleListReturnsNull() throws Exception {
        when(otRuleService.getOtRuleList())
                .thenReturn(null);

        List<OtRuleDto> result = controller.getOtRuleList();

        assertNull(result);
    }

    @Test
    void getOtRuleEffectiveDatesReturnsNull() throws Exception {
        Integer otRuleId = 1;
        when(otRuleService.getOtRuleEffectiveDateList(otRuleId))
                .thenReturn(null);

        List<RulesEffectiveDateComboDto> result = controller.getOtRuleEffectiveDates(otRuleId);

        assertNull(result);
    }

    @Test
    void getOtRuleHeaderDetailsReturnsNull() throws Exception {
        Integer otRuleId = 1;
        String effectiveDate = "2024-01-01";
        when(otRuleService.getOtHeaderDetailsList(otRuleId, effectiveDate))
                .thenReturn(null);

        OtRuleHeaderDto result = controller.getOtRuleHeaderDetails(otRuleId, effectiveDate);

        assertNull(result);
    }

    @Test
    void saveOrUpdateOtRuleReturnsNull() throws Exception {
        OtRuleDto dto = createMockOtRuleDto();
        when(otRuleService.saveOrUpdateOtRule(any(OtRuleDto.class)))
                .thenReturn(null);

        OtRuleDto result = controller.saveOrUpdateOtRule(dto);

        assertNull(result);
    }

    @Test
    void getOtRulesComboListWithNullOtRuleId() throws Exception {
        Integer otRuleId = null;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(otRuleService.getOtRuleEffectiveDateList(otRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getOtRuleEffectiveDates(otRuleId);

        assertNotNull(result);
    }

    @Test
    void getOtRuleHeaderDetailsWithNullEffectiveDate() throws Exception {
        Integer otRuleId = 1;
        String effectiveDate = null;
        OtRuleHeaderDto mockDto = new OtRuleHeaderDto();
        when(otRuleService.getOtHeaderDetailsList(otRuleId, effectiveDate))
                .thenReturn(mockDto);

        OtRuleHeaderDto result = controller.getOtRuleHeaderDetails(otRuleId, effectiveDate);

        assertNotNull(result);
    }

    @Test
    void setOtRuleServiceWithNull() {
        assertDoesNotThrow(() -> controller.setOtRuleService(null));
    }

    @Test
    void saveOrUpdateOtRuleWithNullDto() throws Exception {
        when(otRuleService.saveOrUpdateOtRule(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateOtRule(null));
    }

    @Test
    void getOtRulesComboListThrowsNullPointerException() throws Exception {
        when(otRuleService.getOtRuleComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getOtRulesComboList());
    }

    @Test
    void getOtRuleListThrowsNullPointerException() throws Exception {
        when(otRuleService.getOtRuleList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getOtRuleList());
    }

    private List<OtRuleComboDto> createMockOtRuleComboList() {
        List<OtRuleComboDto> list = new ArrayList<>();
        OtRuleComboDto dto1 = new OtRuleComboDto();
        list.add(dto1);

        OtRuleComboDto dto2 = new OtRuleComboDto();
        list.add(dto2);

        return list;
    }

    private List<OtRuleDto> createMockOtRuleList() {
        List<OtRuleDto> list = new ArrayList<>();
        OtRuleDto dto1 = new OtRuleDto();
        list.add(dto1);

        OtRuleDto dto2 = new OtRuleDto();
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

    private OtRuleDto createMockOtRuleDto() {
        OtRuleDto dto = new OtRuleDto();
        return dto;
    }
}
