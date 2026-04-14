package com.capspay.controller.rules;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeLineDetailWelfareDaysDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.service.rules.FringeRuleLineService;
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
class FringeRuleLinesControllerTest {

    @Mock
    private FringeRuleLineService fringeRuleLineService;

    @InjectMocks
    private FringeRuleLinesController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getFringeRuleLineListSuccess() throws Exception {
        List<FringeRuleLineDto> mockList = createMockFringeRuleLineList();
        when(fringeRuleLineService.getFringeRuleLineList(anyInt()))
                .thenReturn(mockList);

        List<FringeRuleLineDto> result = controller.getFringeRuleLineList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(fringeRuleLineService, times(1)).getFringeRuleLineList(anyInt());
    }

    @Test
    void getFringeRuleLineListEmptyResult() throws Exception {
        when(fringeRuleLineService.getFringeRuleLineList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<FringeRuleLineDto> result = controller.getFringeRuleLineList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFringeRuleLineDetailsSuccess() throws Exception {
        FringeRuleLineDetailDto mockDto = new FringeRuleLineDetailDto();
        mockDto.setFringeLineDetailId(1);
        when(fringeRuleLineService.getFringeRuleLineDetails(anyInt(), anyString()))
                .thenReturn(mockDto);

        FringeRuleLineDetailDto result = controller.getFringeRuleLineDetails(1, "2024-01-01");

        assertNotNull(result);
        assertEquals(1, result.getFringeLineDetailId());
        verify(fringeRuleLineService, times(1)).getFringeRuleLineDetails(anyInt(), anyString());
    }

    @Test
    void getOtRuleEffectiveDateListSuccess() throws Exception {
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(fringeRuleLineService.getOtRuleEffectiveDateList(anyInt()))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getOtRuleEffectiveDateList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(fringeRuleLineService, times(1)).getOtRuleEffectiveDateList(anyInt());
    }

    @Test
    void saveOrUpdateFringeRuleLinesSuccess() throws Exception {
        FringeRuleLineDto mockDto = new FringeRuleLineDto();
        mockDto.setFringeLineDetailId(1);
        mockDto.setFringeRuleId(1);
        when(fringeRuleLineService.saveOrUpdateFringeRuleLine(any(FringeRuleLineDto.class)))
                .thenReturn(mockDto);

        FringeRuleLineDto result = controller.saveOrUpdateFringeRuleLines(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getFringeLineDetailId());
        verify(fringeRuleLineService, times(1)).saveOrUpdateFringeRuleLine(any(FringeRuleLineDto.class));
    }

    @Test
    void saveOrUpdateFringeRuleLinesThrowsException() throws Exception {
        FringeRuleLineDto mockDto = new FringeRuleLineDto();
        when(fringeRuleLineService.saveOrUpdateFringeRuleLine(any(FringeRuleLineDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateFringeRuleLines(mockDto));
    }

    @Test
    void getFringeLineDetailWelfareDaysSuccess() throws Exception {
        List<FringeLineDetailWelfareDaysDto> mockList = createMockWelfareDaysList();
        when(fringeRuleLineService.getFringeLineDetailWelfareDays(anyInt()))
                .thenReturn(mockList);

        List<FringeLineDetailWelfareDaysDto> result = controller.getFringeLineDetailWelfareDays(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(fringeRuleLineService, times(1)).getFringeLineDetailWelfareDays(anyInt());
    }

    @Test
    void saveOrUpdateWelfareDaysSuccess() throws Exception {
        FringeRuleLineDetailDto mockDto = new FringeRuleLineDetailDto();
        mockDto.setFringeLineDetailId(1);
        when(fringeRuleLineService.saveOrUpdateWelfareDays(any(FringeRuleLineDetailDto.class)))
                .thenReturn(mockDto);

        FringeRuleLineDetailDto result = controller.saveOrUpdateWelfareDays(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getFringeLineDetailId());
        verify(fringeRuleLineService, times(1)).saveOrUpdateWelfareDays(any(FringeRuleLineDetailDto.class));
    }

    @Test
    void setFringeRuleLineServiceTest() {
        FringeRuleLineService newService = mock(FringeRuleLineService.class);
        assertDoesNotThrow(() -> controller.setFringeRuleLineService(newService));
    }

    private List<FringeRuleLineDto> createMockFringeRuleLineList() {
        List<FringeRuleLineDto> list = new ArrayList<>();
        FringeRuleLineDto dto1 = new FringeRuleLineDto();
        dto1.setFringeLineDetailId(1);
        list.add(dto1);

        FringeRuleLineDto dto2 = new FringeRuleLineDto();
        dto2.setFringeLineDetailId(2);
        list.add(dto2);

        return list;
    }

    private List<RulesEffectiveDateComboDto> createMockEffectiveDateList() {
        List<RulesEffectiveDateComboDto> list = new ArrayList<>();
        list.add(new RulesEffectiveDateComboDto());
        list.add(new RulesEffectiveDateComboDto());
        return list;
    }

    private List<FringeLineDetailWelfareDaysDto> createMockWelfareDaysList() {
        List<FringeLineDetailWelfareDaysDto> list = new ArrayList<>();
        list.add(new FringeLineDetailWelfareDaysDto());
        list.add(new FringeLineDetailWelfareDaysDto());
        return list;
    }
}
