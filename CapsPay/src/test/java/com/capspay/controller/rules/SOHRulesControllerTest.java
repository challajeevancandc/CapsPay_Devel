package com.capspay.controller.rules;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.SOHRulesDto;
import com.capspay.dto.rules.SOHRulesHeaderDto;
import com.capspay.service.rules.SOHRulesService;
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
class SOHRulesControllerTest {

    @Mock
    private SOHRulesService sohRulesService;

    @InjectMocks
    private SOHRulesController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getSOHRuleListSuccess() throws Exception {
        List<SOHRulesDto> mockList = createMockSOHRulesList();
        when(sohRulesService.getSOHRuleList())
                .thenReturn(mockList);

        List<SOHRulesDto> result = controller.getSOHRuleList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(sohRulesService, times(1)).getSOHRuleList();
    }

    @Test
    void getSOHRuleListEmptyResult() throws Exception {
        when(sohRulesService.getSOHRuleList())
                .thenReturn(Collections.emptyList());

        List<SOHRulesDto> result = controller.getSOHRuleList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSOHRuleEfectiveDateComboListSuccess() throws Exception {
        List<RulesEffectiveDateComboDto> mockList = createMockEffectiveDateList();
        when(sohRulesService.getSOHRuleEfectiveDateList(anyInt()))
                .thenReturn(mockList);

        List<RulesEffectiveDateComboDto> result = controller.getSOHRuleEfectiveDateComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(sohRulesService, times(1)).getSOHRuleEfectiveDateList(anyInt());
    }

    @Test
    void getSOHRuleHeaderListSuccess() throws Exception {
        List<SOHRulesHeaderDto> mockList = createMockSOHRulesHeaderList();
        when(sohRulesService.getSOHRuleHeaderList(anyInt(), anyString()))
                .thenReturn(mockList);

        List<SOHRulesHeaderDto> result = controller.getSOHRuleHeaderList(1, "2024-01-01");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(sohRulesService, times(1)).getSOHRuleHeaderList(anyInt(), anyString());
    }

    @Test
    void saveOrUpdateSOHRuleSuccess() throws Exception {
        SOHRulesDto mockDto = new SOHRulesDto();
        mockDto.setSohRuleId(1);
        mockDto.setDeleted(0);
        SOHRulesHeaderDto headerDto = new SOHRulesHeaderDto();
        headerDto.setLocationId(1L);
        headerDto.setWorkState("CA");
        mockDto.setSohRulesHeaderDto(headerDto);

        when(sohRulesService.checkDuplicateSOH(anyInt(), anyLong()))
                .thenReturn("");
        when(sohRulesService.checkLocationExistInStateMinWage(anyString()))
                .thenReturn("EXISTS");
        when(sohRulesService.saveOrUpdateSOHRules(any(SOHRulesDto.class)))
                .thenReturn(mockDto);

        SOHRulesDto result = controller.saveOrUpdateSOHRule(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getSohRuleId());
        verify(sohRulesService, times(1)).saveOrUpdateSOHRules(any(SOHRulesDto.class));
    }

    @Test
    void saveOrUpdateSOHRuleDeleteInUseThrowsException() throws Exception {
        SOHRulesDto mockDto = new SOHRulesDto();
        mockDto.setSohRuleId(1);
        mockDto.setDeleted(1);

        when(sohRulesService.checkSOHInUse(anyInt()))
                .thenReturn("SOH_001");

        Exception exception = assertThrows(Exception.class, () -> controller.saveOrUpdateSOHRule(mockDto));
        assertTrue(exception.getMessage().contains("Cannot delete SOH Rule"));
    }

    @Test
    void saveOrUpdateSOHRuleDuplicateThrowsException() throws Exception {
        SOHRulesDto mockDto = new SOHRulesDto();
        mockDto.setSohRuleId(1);
        mockDto.setDeleted(0);
        SOHRulesHeaderDto headerDto = new SOHRulesHeaderDto();
        headerDto.setLocationId(1L);
        mockDto.setSohRulesHeaderDto(headerDto);

        when(sohRulesService.checkDuplicateSOH(anyInt(), anyLong()))
                .thenReturn("EXISTING_RULE");

        Exception exception = assertThrows(Exception.class, () -> controller.saveOrUpdateSOHRule(mockDto));
        assertTrue(exception.getMessage().contains("Cannot save SOH Rule"));
    }

    @Test
    void saveOrUpdateSOHRuleWithMinWageWarning() throws Exception {
        SOHRulesDto mockDto = new SOHRulesDto();
        mockDto.setSohRuleId(1);
        mockDto.setDeleted(0);
        SOHRulesHeaderDto headerDto = new SOHRulesHeaderDto();
        headerDto.setLocationId(1L);
        headerDto.setWorkState("CA");
        mockDto.setSohRulesHeaderDto(headerDto);

        when(sohRulesService.checkDuplicateSOH(anyInt(), anyLong()))
                .thenReturn("");
        when(sohRulesService.checkLocationExistInStateMinWage(anyString()))
                .thenReturn(null);
        when(sohRulesService.saveOrUpdateSOHRules(any(SOHRulesDto.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        SOHRulesDto result = controller.saveOrUpdateSOHRule(mockDto);

        assertNotNull(result);
        assertNotNull(result.getMessage());
    }

    @Test
    void getSOHRulesComboListSuccess() throws Exception {
        List<SOHRulesDto> mockList = createMockSOHRulesList();
        when(sohRulesService.getSOHRulesComboList())
                .thenReturn(mockList);

        List<SOHRulesDto> result = controller.getSOHRulesComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(sohRulesService, times(1)).getSOHRulesComboList();
    }

    @Test
    void setSohRulesServiceTest() {
        SOHRulesService newService = mock(SOHRulesService.class);
        assertDoesNotThrow(() -> controller.setSohRulesService(newService));
    }

    private List<SOHRulesDto> createMockSOHRulesList() {
        List<SOHRulesDto> list = new ArrayList<>();
        SOHRulesDto dto1 = new SOHRulesDto();
        dto1.setSohRuleId(1);
        list.add(dto1);

        SOHRulesDto dto2 = new SOHRulesDto();
        dto2.setSohRuleId(2);
        list.add(dto2);

        return list;
    }

    private List<RulesEffectiveDateComboDto> createMockEffectiveDateList() {
        List<RulesEffectiveDateComboDto> list = new ArrayList<>();
        list.add(new RulesEffectiveDateComboDto());
        list.add(new RulesEffectiveDateComboDto());
        return list;
    }

    private List<SOHRulesHeaderDto> createMockSOHRulesHeaderList() {
        List<SOHRulesHeaderDto> list = new ArrayList<>();
        list.add(new SOHRulesHeaderDto());
        list.add(new SOHRulesHeaderDto());
        return list;
    }
}
