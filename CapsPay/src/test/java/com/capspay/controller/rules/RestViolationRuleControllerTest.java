package com.capspay.controller.rules;

import com.capspay.dto.combo.RestViolationRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.RestViolationRuleDetailDto;
import com.capspay.dto.rules.RestViolationRuleDto;
import com.capspay.service.rules.RestViolationRuleService;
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
class RestViolationRuleControllerTest {

    @Mock
    private RestViolationRuleService restViolationRuleService;

    @InjectMocks
    private RestViolationRuleController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getRestViolationRulesComboListSuccess() throws Exception {
        List<RestViolationRuleComboDto> mockList = createMockRestViolationRuleComboList();
        when(restViolationRuleService.getRestViolationRuleComboList())
                .thenReturn(mockList);

        List<RestViolationRuleComboDto> result = controller.getRestViolationRulesComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(restViolationRuleService, times(1)).getRestViolationRuleComboList();
    }

    @Test
    void getRestViolationRulesComboListEmptyResult() throws Exception {
        when(restViolationRuleService.getRestViolationRuleComboList())
                .thenReturn(Collections.emptyList());

        List<RestViolationRuleComboDto> result = controller.getRestViolationRulesComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getRestViolationRulesComboListThrowsException() throws Exception {
        when(restViolationRuleService.getRestViolationRuleComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getRestViolationRulesComboList());
    }

    @Test
    void getRestViolationRuleListSuccess() throws Exception {
        List<RestViolationRuleDto> mockList = createMockRestViolationRuleList();
        when(restViolationRuleService.getRestViolationRuleList())
                .thenReturn(mockList);

        List<RestViolationRuleDto> result = controller.getRestViolationRuleList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(restViolationRuleService, times(1)).getRestViolationRuleList();
    }

    @Test
    void getRestViolationRuleListEmptyResult() throws Exception {
        when(restViolationRuleService.getRestViolationRuleList())
                .thenReturn(Collections.emptyList());

        List<RestViolationRuleDto> result = controller.getRestViolationRuleList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getRestViolationRuleListThrowsException() throws Exception {
        when(restViolationRuleService.getRestViolationRuleList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getRestViolationRuleList());
    }

    @Test
    void getRestViolationRuleEffectiveDatesSuccess() throws Exception {
        Integer restViolationRuleId = 1;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(restViolationRuleService.getRestViolationRuleEffectiveDateList(restViolationRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getRestViolationRuleEffectiveDates(restViolationRuleId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(restViolationRuleService, times(1)).getRestViolationRuleEffectiveDateList(restViolationRuleId);
    }

    @Test
    void getRestViolationRuleEffectiveDatesEmptyResult() throws Exception {
        Integer restViolationRuleId = 1;
        when(restViolationRuleService.getRestViolationRuleEffectiveDateList(restViolationRuleId))
                .thenReturn(Collections.emptyList());

        List<RulesEffectiveDateComboDto> result = controller.getRestViolationRuleEffectiveDates(restViolationRuleId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getRestViolationRuleEffectiveDatesThrowsException() throws Exception {
        Integer restViolationRuleId = 1;
        when(restViolationRuleService.getRestViolationRuleEffectiveDateList(restViolationRuleId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getRestViolationRuleEffectiveDates(restViolationRuleId));
    }

    @Test
    void getRestViolationRuleDetailsSuccess() throws Exception {
        Integer restViolationRuleId = 1;
        String effectiveDate = "2024-01-01";
        RestViolationRuleDetailDto mockDto = new RestViolationRuleDetailDto();
        when(restViolationRuleService.getRestViolationRuleDetailsList(restViolationRuleId, effectiveDate))
                .thenReturn(mockDto);

        RestViolationRuleDetailDto result = controller.getRestViolationRuleDetails(restViolationRuleId, effectiveDate);

        assertNotNull(result);
        verify(restViolationRuleService, times(1)).getRestViolationRuleDetailsList(restViolationRuleId, effectiveDate);
    }

    @Test
    void getRestViolationRuleDetailsThrowsException() throws Exception {
        Integer restViolationRuleId = 1;
        String effectiveDate = "2024-01-01";
        when(restViolationRuleService.getRestViolationRuleDetailsList(restViolationRuleId, effectiveDate))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getRestViolationRuleDetails(restViolationRuleId, effectiveDate));
    }

    @Test
    void saveOrUpdateRestViolationRuleSuccess() throws Exception {
        RestViolationRuleDto dto = createMockRestViolationRuleDto();
        when(restViolationRuleService.saveOrUpdatRestViolationRule(any(RestViolationRuleDto.class)))
                .thenReturn(dto);

        RestViolationRuleDto result = controller.saveOrUpdateRestViolationRule(dto);

        assertNotNull(result);
        verify(restViolationRuleService, times(1)).saveOrUpdatRestViolationRule(any(RestViolationRuleDto.class));
    }

    @Test
    void saveOrUpdateRestViolationRuleThrowsException() throws Exception {
        RestViolationRuleDto dto = createMockRestViolationRuleDto();
        when(restViolationRuleService.saveOrUpdatRestViolationRule(any(RestViolationRuleDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateRestViolationRule(dto));
    }

    @Test
    void setRestViolationRuleServiceTest() {
        RestViolationRuleService newService = mock(RestViolationRuleService.class);
        controller.setRestViolationRuleService(newService);
        assertDoesNotThrow(() -> controller.setRestViolationRuleService(newService));
    }

    @Test
    void getRestViolationRulesComboListReturnsNull() throws Exception {
        when(restViolationRuleService.getRestViolationRuleComboList())
                .thenReturn(null);

        List<RestViolationRuleComboDto> result = controller.getRestViolationRulesComboList();

        assertNull(result);
    }

    @Test
    void getRestViolationRuleListReturnsNull() throws Exception {
        when(restViolationRuleService.getRestViolationRuleList())
                .thenReturn(null);

        List<RestViolationRuleDto> result = controller.getRestViolationRuleList();

        assertNull(result);
    }

    @Test
    void getRestViolationRuleEffectiveDatesReturnsNull() throws Exception {
        Integer restViolationRuleId = 1;
        when(restViolationRuleService.getRestViolationRuleEffectiveDateList(restViolationRuleId))
                .thenReturn(null);

        List<RulesEffectiveDateComboDto> result = controller.getRestViolationRuleEffectiveDates(restViolationRuleId);

        assertNull(result);
    }

    @Test
    void getRestViolationRuleDetailsReturnsNull() throws Exception {
        Integer restViolationRuleId = 1;
        String effectiveDate = "2024-01-01";
        when(restViolationRuleService.getRestViolationRuleDetailsList(restViolationRuleId, effectiveDate))
                .thenReturn(null);

        RestViolationRuleDetailDto result = controller.getRestViolationRuleDetails(restViolationRuleId, effectiveDate);

        assertNull(result);
    }

    @Test
    void saveOrUpdateRestViolationRuleReturnsNull() throws Exception {
        RestViolationRuleDto dto = createMockRestViolationRuleDto();
        when(restViolationRuleService.saveOrUpdatRestViolationRule(any(RestViolationRuleDto.class)))
                .thenReturn(null);

        RestViolationRuleDto result = controller.saveOrUpdateRestViolationRule(dto);

        assertNull(result);
    }

    @Test
    void getRestViolationRuleEffectiveDatesWithNullId() throws Exception {
        Integer restViolationRuleId = null;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(restViolationRuleService.getRestViolationRuleEffectiveDateList(restViolationRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getRestViolationRuleEffectiveDates(restViolationRuleId);

        assertNotNull(result);
    }

    @Test
    void getRestViolationRuleDetailsWithNullEffectiveDate() throws Exception {
        Integer restViolationRuleId = 1;
        String effectiveDate = null;
        RestViolationRuleDetailDto mockDto = new RestViolationRuleDetailDto();
        when(restViolationRuleService.getRestViolationRuleDetailsList(restViolationRuleId, effectiveDate))
                .thenReturn(mockDto);

        RestViolationRuleDetailDto result = controller.getRestViolationRuleDetails(restViolationRuleId, effectiveDate);

        assertNotNull(result);
    }

    @Test
    void setRestViolationRuleServiceWithNull() {
        assertDoesNotThrow(() -> controller.setRestViolationRuleService(null));
    }

    @Test
    void saveOrUpdateRestViolationRuleWithNullDto() throws Exception {
        when(restViolationRuleService.saveOrUpdatRestViolationRule(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateRestViolationRule(null));
    }

    @Test
    void getRestViolationRulesComboListThrowsNullPointerException() throws Exception {
        when(restViolationRuleService.getRestViolationRuleComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getRestViolationRulesComboList());
    }

    private List<RestViolationRuleComboDto> createMockRestViolationRuleComboList() {
        List<RestViolationRuleComboDto> list = new ArrayList<>();
        RestViolationRuleComboDto dto1 = new RestViolationRuleComboDto();
        list.add(dto1);

        RestViolationRuleComboDto dto2 = new RestViolationRuleComboDto();
        list.add(dto2);

        return list;
    }

    private List<RestViolationRuleDto> createMockRestViolationRuleList() {
        List<RestViolationRuleDto> list = new ArrayList<>();
        RestViolationRuleDto dto1 = new RestViolationRuleDto();
        list.add(dto1);

        RestViolationRuleDto dto2 = new RestViolationRuleDto();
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

    private RestViolationRuleDto createMockRestViolationRuleDto() {
        RestViolationRuleDto dto = new RestViolationRuleDto();
        return dto;
    }
}
