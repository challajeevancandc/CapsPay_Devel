package com.capspay.controller.rules;

import com.capspay.dto.combo.OtLongDayRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtLongDayRuleDetailDto;
import com.capspay.dto.rules.OtLongDayRuleDto;
import com.capspay.service.rules.OTLongDayRuleService;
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
class OtLongDayRuleControllerTest {

    @Mock
    private OTLongDayRuleService otLongDayRuleService;

    @InjectMocks
    private OtLongDayRuleController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getOTLongDayRuleComboListSuccess() throws Exception {
        List<OtLongDayRuleComboDto> mockList = createMockOtLongDayRuleComboList();
        when(otLongDayRuleService.getOTLongDayRuleComboList())
                .thenReturn(mockList);

        List<OtLongDayRuleComboDto> result = controller.getOTLongDayRuleComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otLongDayRuleService, times(1)).getOTLongDayRuleComboList();
    }

    @Test
    void getOTLongDayRuleComboListEmptyResult() throws Exception {
        when(otLongDayRuleService.getOTLongDayRuleComboList())
                .thenReturn(Collections.emptyList());

        List<OtLongDayRuleComboDto> result = controller.getOTLongDayRuleComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOTLongDayRuleComboListThrowsException() throws Exception {
        when(otLongDayRuleService.getOTLongDayRuleComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOTLongDayRuleComboList());
    }

    @Test
    void getOTLongDayRuleListSuccess() throws Exception {
        List<OtLongDayRuleDto> mockList = createMockOtLongDayRuleList();
        when(otLongDayRuleService.getOTLongDayRuleList())
                .thenReturn(mockList);

        List<OtLongDayRuleDto> result = controller.getOTLongDayRuleList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otLongDayRuleService, times(1)).getOTLongDayRuleList();
    }

    @Test
    void getOTLongDayRuleListEmptyResult() throws Exception {
        when(otLongDayRuleService.getOTLongDayRuleList())
                .thenReturn(Collections.emptyList());

        List<OtLongDayRuleDto> result = controller.getOTLongDayRuleList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOTLongDayRuleListThrowsException() throws Exception {
        when(otLongDayRuleService.getOTLongDayRuleList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOTLongDayRuleList());
    }

    @Test
    void getOTLongDayRuleDetailListSuccess() throws Exception {
        String effectiveDate = "2024-01-01";
        Integer otLongDayRuleId = 1;
        List<OtLongDayRuleDetailDto> mockList = createMockOtLongDayRuleDetailList();
        when(otLongDayRuleService.getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId))
                .thenReturn(mockList);

        List<OtLongDayRuleDetailDto> result = controller.getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otLongDayRuleService, times(1)).getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId);
    }

    @Test
    void getOTLongDayRuleDetailListEmptyResult() throws Exception {
        String effectiveDate = "2024-01-01";
        Integer otLongDayRuleId = 1;
        when(otLongDayRuleService.getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId))
                .thenReturn(Collections.emptyList());

        List<OtLongDayRuleDetailDto> result = controller.getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOTLongDayRuleDetailListThrowsException() throws Exception {
        String effectiveDate = "2024-01-01";
        Integer otLongDayRuleId = 1;
        when(otLongDayRuleService.getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId));
    }

    @Test
    void getOtLongDayRuleEfectiveDateListSuccess() throws Exception {
        Integer otLongDayRuleId = 1;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(otLongDayRuleService.getOtLongDayRuleEfectiveDateList(otLongDayRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getOtLongDayRuleEfectiveDateList(otLongDayRuleId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otLongDayRuleService, times(1)).getOtLongDayRuleEfectiveDateList(otLongDayRuleId);
    }

    @Test
    void getOtLongDayRuleEfectiveDateListEmptyResult() throws Exception {
        Integer otLongDayRuleId = 1;
        when(otLongDayRuleService.getOtLongDayRuleEfectiveDateList(otLongDayRuleId))
                .thenReturn(Collections.emptyList());

        List<RulesEffectiveDateComboDto> result = controller.getOtLongDayRuleEfectiveDateList(otLongDayRuleId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOtLongDayRuleEfectiveDateListThrowsException() throws Exception {
        Integer otLongDayRuleId = 1;
        when(otLongDayRuleService.getOtLongDayRuleEfectiveDateList(otLongDayRuleId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOtLongDayRuleEfectiveDateList(otLongDayRuleId));
    }

    @Test
    void saveOrUpdateOtLongDayRuleSuccess() throws Exception {
        OtLongDayRuleDto dto = createMockOtLongDayRuleDto();
        when(otLongDayRuleService.saveOrUpdateOtLongDayRule(any(OtLongDayRuleDto.class)))
                .thenReturn(dto);

        OtLongDayRuleDto result = controller.saveOrUpdateOtLongDayRule(dto);

        assertNotNull(result);
        verify(otLongDayRuleService, times(1)).saveOrUpdateOtLongDayRule(any(OtLongDayRuleDto.class));
    }

    @Test
    void saveOrUpdateOtLongDayRuleThrowsException() throws Exception {
        OtLongDayRuleDto dto = createMockOtLongDayRuleDto();
        when(otLongDayRuleService.saveOrUpdateOtLongDayRule(any(OtLongDayRuleDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateOtLongDayRule(dto));
    }

    @Test
    void setOtLongDayRuleServiceTest() {
        OTLongDayRuleService newService = mock(OTLongDayRuleService.class);
        controller.setOtLongDayRuleService(newService);
        assertDoesNotThrow(() -> controller.setOtLongDayRuleService(newService));
    }

    @Test
    void getOTLongDayRuleComboListReturnsNull() throws Exception {
        when(otLongDayRuleService.getOTLongDayRuleComboList())
                .thenReturn(null);

        List<OtLongDayRuleComboDto> result = controller.getOTLongDayRuleComboList();

        assertNull(result);
    }

    @Test
    void getOTLongDayRuleListReturnsNull() throws Exception {
        when(otLongDayRuleService.getOTLongDayRuleList())
                .thenReturn(null);

        List<OtLongDayRuleDto> result = controller.getOTLongDayRuleList();

        assertNull(result);
    }

    @Test
    void saveOrUpdateOtLongDayRuleReturnsNull() throws Exception {
        OtLongDayRuleDto dto = createMockOtLongDayRuleDto();
        when(otLongDayRuleService.saveOrUpdateOtLongDayRule(any(OtLongDayRuleDto.class)))
                .thenReturn(null);

        OtLongDayRuleDto result = controller.saveOrUpdateOtLongDayRule(dto);

        assertNull(result);
    }

    @Test
    void setOtLongDayRuleServiceWithNull() {
        assertDoesNotThrow(() -> controller.setOtLongDayRuleService(null));
    }

    @Test
    void getOTLongDayRuleDetailListWithNullEffectiveDate() throws Exception {
        String effectiveDate = null;
        Integer otLongDayRuleId = 1;
        List<OtLongDayRuleDetailDto> mockList = createMockOtLongDayRuleDetailList();
        when(otLongDayRuleService.getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId))
                .thenReturn(mockList);

        List<OtLongDayRuleDetailDto> result = controller.getOTLongDayRuleDetailList(effectiveDate, otLongDayRuleId);

        assertNotNull(result);
    }

    @Test
    void getOtLongDayRuleEfectiveDateListWithNullId() throws Exception {
        Integer otLongDayRuleId = null;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(otLongDayRuleService.getOtLongDayRuleEfectiveDateList(otLongDayRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getOtLongDayRuleEfectiveDateList(otLongDayRuleId);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateOtLongDayRuleWithNullDto() throws Exception {
        when(otLongDayRuleService.saveOrUpdateOtLongDayRule(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateOtLongDayRule(null));
    }

    @Test
    void getOTLongDayRuleComboListThrowsNullPointerException() throws Exception {
        when(otLongDayRuleService.getOTLongDayRuleComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getOTLongDayRuleComboList());
    }

    private List<OtLongDayRuleComboDto> createMockOtLongDayRuleComboList() {
        List<OtLongDayRuleComboDto> list = new ArrayList<>();
        OtLongDayRuleComboDto dto1 = new OtLongDayRuleComboDto();
        list.add(dto1);

        OtLongDayRuleComboDto dto2 = new OtLongDayRuleComboDto();
        list.add(dto2);

        return list;
    }

    private List<OtLongDayRuleDto> createMockOtLongDayRuleList() {
        List<OtLongDayRuleDto> list = new ArrayList<>();
        OtLongDayRuleDto dto1 = new OtLongDayRuleDto();
        list.add(dto1);

        OtLongDayRuleDto dto2 = new OtLongDayRuleDto();
        list.add(dto2);

        return list;
    }

    private List<OtLongDayRuleDetailDto> createMockOtLongDayRuleDetailList() {
        List<OtLongDayRuleDetailDto> list = new ArrayList<>();
        OtLongDayRuleDetailDto dto1 = new OtLongDayRuleDetailDto();
        list.add(dto1);

        OtLongDayRuleDetailDto dto2 = new OtLongDayRuleDetailDto();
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

    private OtLongDayRuleDto createMockOtLongDayRuleDto() {
        OtLongDayRuleDto dto = new OtLongDayRuleDto();
        return dto;
    }
}
