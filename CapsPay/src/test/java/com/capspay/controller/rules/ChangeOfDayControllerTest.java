package com.capspay.controller.rules;

import com.capspay.dto.combo.ChangeOfDayComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ChangeOfDayDto;
import com.capspay.dto.rules.ChangeOfDayRuleDetailDto;
import com.capspay.service.rules.ChangeOfDayService;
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
class ChangeOfDayControllerTest {

    @Mock
    private ChangeOfDayService changeOfDayService;

    @InjectMocks
    private ChangeOfDayController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getChangeOfDayComboListSuccess() throws Exception {
        List<ChangeOfDayComboDto> mockList = createMockChangeOfDayComboList();
        when(changeOfDayService.getChangeOfDayComboList())
                .thenReturn(mockList);

        List<ChangeOfDayComboDto> result = controller.getChangeOfDayComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(changeOfDayService, times(1)).getChangeOfDayComboList();
    }

    @Test
    void getChangeOfDayComboListEmptyResult() throws Exception {
        when(changeOfDayService.getChangeOfDayComboList())
                .thenReturn(Collections.emptyList());

        List<ChangeOfDayComboDto> result = controller.getChangeOfDayComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getChangeOfDayComboListThrowsException() throws Exception {
        when(changeOfDayService.getChangeOfDayComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getChangeOfDayComboList());
    }

    @Test
    void getChangeOfDayEfectiveDateComboListSuccess() throws Exception {
        Integer changeOfDayRuleId = 1;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(changeOfDayService.getChangeOfDayEffectiveDateList(changeOfDayRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getChangeOfDayEfectiveDateComboList(changeOfDayRuleId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(changeOfDayService, times(1)).getChangeOfDayEffectiveDateList(changeOfDayRuleId);
    }

    @Test
    void getChangeOfDayEfectiveDateComboListEmptyResult() throws Exception {
        Integer changeOfDayRuleId = 1;
        when(changeOfDayService.getChangeOfDayEffectiveDateList(changeOfDayRuleId))
                .thenReturn(Collections.emptyList());

        List<RulesEffectiveDateComboDto> result = controller.getChangeOfDayEfectiveDateComboList(changeOfDayRuleId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getChangeOfDayEfectiveDateComboListThrowsException() throws Exception {
        Integer changeOfDayRuleId = 1;
        when(changeOfDayService.getChangeOfDayEffectiveDateList(changeOfDayRuleId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getChangeOfDayEfectiveDateComboList(changeOfDayRuleId));
    }

    @Test
    void getChangeOfDayListSuccess() throws Exception {
        List<ChangeOfDayDto> mockList = createMockChangeOfDayList();
        when(changeOfDayService.getChangeOfDayList())
                .thenReturn(mockList);

        List<ChangeOfDayDto> result = controller.getChangeOfDayList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(changeOfDayService, times(1)).getChangeOfDayList();
    }

    @Test
    void getChangeOfDayListEmptyResult() throws Exception {
        when(changeOfDayService.getChangeOfDayList())
                .thenReturn(Collections.emptyList());

        List<ChangeOfDayDto> result = controller.getChangeOfDayList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getChangeOfDayListThrowsException() throws Exception {
        when(changeOfDayService.getChangeOfDayList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getChangeOfDayList());
    }

    @Test
    void getChangeOfDayRulesDetailsListSuccess() throws Exception {
        Integer changeOfDayRuleId = 1;
        String effectiveDate = "2024-01-01";
        List<ChangeOfDayRuleDetailDto> mockList = createMockChangeOfDayRuleDetailList();
        when(changeOfDayService.getChangeOfDayRuleDetailList(changeOfDayRuleId, effectiveDate))
                .thenReturn(mockList);

        List<ChangeOfDayRuleDetailDto> result = controller.getChangeOfDayRulesDetailsList(changeOfDayRuleId, effectiveDate);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(changeOfDayService, times(1)).getChangeOfDayRuleDetailList(changeOfDayRuleId, effectiveDate);
    }

    @Test
    void getChangeOfDayRulesDetailsListThrowsException() throws Exception {
        Integer changeOfDayRuleId = 1;
        String effectiveDate = "2024-01-01";
        when(changeOfDayService.getChangeOfDayRuleDetailList(changeOfDayRuleId, effectiveDate))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getChangeOfDayRulesDetailsList(changeOfDayRuleId, effectiveDate));
    }

    @Test
    void saveOrUpdateChangeOfDaySuccess() throws Exception {
        ChangeOfDayDto dto = createMockChangeOfDayDto();
        when(changeOfDayService.saveOrUpdateChangeOfDay(any(ChangeOfDayDto.class)))
                .thenReturn(dto);

        ChangeOfDayDto result = controller.saveOrUpdateChangeOfDay(dto);

        assertNotNull(result);
        verify(changeOfDayService, times(1)).saveOrUpdateChangeOfDay(any(ChangeOfDayDto.class));
    }

    @Test
    void saveOrUpdateChangeOfDayThrowsException() throws Exception {
        ChangeOfDayDto dto = createMockChangeOfDayDto();
        when(changeOfDayService.saveOrUpdateChangeOfDay(any(ChangeOfDayDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateChangeOfDay(dto));
    }

    @Test
    void setChangeOfDayServiceTest() {
        ChangeOfDayService newService = mock(ChangeOfDayService.class);
        controller.setChangeOfDayService(newService);
        assertDoesNotThrow(() -> controller.setChangeOfDayService(newService));
    }

    @Test
    void getChangeOfDayComboListReturnsNull() throws Exception {
        when(changeOfDayService.getChangeOfDayComboList())
                .thenReturn(null);

        List<ChangeOfDayComboDto> result = controller.getChangeOfDayComboList();

        assertNull(result);
    }

    @Test
    void getChangeOfDayListReturnsNull() throws Exception {
        when(changeOfDayService.getChangeOfDayList())
                .thenReturn(null);

        List<ChangeOfDayDto> result = controller.getChangeOfDayList();

        assertNull(result);
    }

    @Test
    void saveOrUpdateChangeOfDayReturnsNull() throws Exception {
        ChangeOfDayDto dto = createMockChangeOfDayDto();
        when(changeOfDayService.saveOrUpdateChangeOfDay(any(ChangeOfDayDto.class)))
                .thenReturn(null);

        ChangeOfDayDto result = controller.saveOrUpdateChangeOfDay(dto);

        assertNull(result);
    }

    @Test
    void setChangeOfDayServiceWithNull() {
        assertDoesNotThrow(() -> controller.setChangeOfDayService(null));
    }

    @Test
    void getChangeOfDayComboListThrowsNullPointerException() throws Exception {
        when(changeOfDayService.getChangeOfDayComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getChangeOfDayComboList());
    }

    @Test
    void getChangeOfDayEfectiveDateComboListWithNullId() throws Exception {
        Integer changeOfDayRuleId = null;
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(changeOfDayService.getChangeOfDayEffectiveDateList(changeOfDayRuleId))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getChangeOfDayEfectiveDateComboList(changeOfDayRuleId);

        assertNotNull(result);
    }

    @Test
    void getChangeOfDayRulesDetailsListWithNullEffectiveDate() throws Exception {
        Integer changeOfDayRuleId = 1;
        String effectiveDate = null;
        List<ChangeOfDayRuleDetailDto> mockList = createMockChangeOfDayRuleDetailList();
        when(changeOfDayService.getChangeOfDayRuleDetailList(changeOfDayRuleId, effectiveDate))
                .thenReturn(mockList);

        List<ChangeOfDayRuleDetailDto> result = controller.getChangeOfDayRulesDetailsList(changeOfDayRuleId, effectiveDate);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateChangeOfDayWithNullDto() throws Exception {
        when(changeOfDayService.saveOrUpdateChangeOfDay(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateChangeOfDay(null));
    }

    private List<ChangeOfDayComboDto> createMockChangeOfDayComboList() {
        List<ChangeOfDayComboDto> list = new ArrayList<>();
        ChangeOfDayComboDto dto1 = new ChangeOfDayComboDto();
        list.add(dto1);

        ChangeOfDayComboDto dto2 = new ChangeOfDayComboDto();
        list.add(dto2);

        return list;
    }

    private List<ChangeOfDayDto> createMockChangeOfDayList() {
        List<ChangeOfDayDto> list = new ArrayList<>();
        ChangeOfDayDto dto1 = new ChangeOfDayDto();
        list.add(dto1);

        ChangeOfDayDto dto2 = new ChangeOfDayDto();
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

    private List<ChangeOfDayRuleDetailDto> createMockChangeOfDayRuleDetailList() {
        List<ChangeOfDayRuleDetailDto> list = new ArrayList<>();
        ChangeOfDayRuleDetailDto dto1 = new ChangeOfDayRuleDetailDto();
        list.add(dto1);

        ChangeOfDayRuleDetailDto dto2 = new ChangeOfDayRuleDetailDto();
        list.add(dto2);

        return list;
    }

    private ChangeOfDayDto createMockChangeOfDayDto() {
        ChangeOfDayDto dto = new ChangeOfDayDto();
        return dto;
    }
}
