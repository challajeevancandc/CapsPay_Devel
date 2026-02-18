package com.capspay.controller.system;

import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.service.system.LookupService;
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
class LookupTableControllerTest {

    @Mock
    private LookupService lookupService;

    @InjectMocks
    private LookupTableController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAllLookupValuesSuccess() throws Exception {
        List<LookupDto> mockList = createMockLookupDtoList();
        when(lookupService.getAllLookupDetails())
                .thenReturn(mockList);

        List<LookupDto> result = controller.getAllLookupValues();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(lookupService, times(1)).getAllLookupDetails();
    }

    @Test
    void getAllLookupValuesEmptyResult() throws Exception {
        when(lookupService.getAllLookupDetails())
                .thenReturn(Collections.emptyList());

        List<LookupDto> result = controller.getAllLookupValues();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAllLookupValuesThrowsException() throws Exception {
        when(lookupService.getAllLookupDetails())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getAllLookupValues());
    }

    @Test
    void addLookupFormSuccess() throws Exception {
        LookupDto mockDto = new LookupDto();
        mockDto.setLookupId(1);
        mockDto.setLookupName("TEST_LOOKUP");
        when(lookupService.addLookupForm(any(LookupDto.class)))
                .thenReturn(mockDto);

        LookupDto result = controller.addLookupForm(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getLookupId());
        verify(lookupService, times(1)).addLookupForm(any(LookupDto.class));
    }

    @Test
    void addLookupFormThrowsException() throws Exception {
        LookupDto mockDto = new LookupDto();
        when(lookupService.addLookupForm(any(LookupDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.addLookupForm(mockDto));
    }

    @Test
    void getLookupComboListSuccess() throws Exception {
        List<LookupComboDto> mockList = createMockLookupComboList();
        when(lookupService.getLookupComboList(anyString()))
                .thenReturn(mockList);

        List<LookupComboDto> result = controller.getLookupComboList("CONTRACT_TYPE");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(lookupService, times(1)).getLookupComboList(anyString());
    }

    @Test
    void getLookupComboListEmptyResult() throws Exception {
        when(lookupService.getLookupComboList(anyString()))
                .thenReturn(Collections.emptyList());

        List<LookupComboDto> result = controller.getLookupComboList("UNKNOWN");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getLookupComboListThrowsException() throws Exception {
        when(lookupService.getLookupComboList(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getLookupComboList("TEST"));
    }

    @Test
    void getProjectSpecialRuleListSuccess() throws Exception {
        List<LookupComboDto> mockList = createMockLookupComboList();
        when(lookupService.getProjectSpecialRuleList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<LookupComboDto> result = controller.getProjectSpecialRuleList(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(lookupService, times(1)).getProjectSpecialRuleList(anyInt(), anyInt());
    }

    @Test
    void getProjectSpecialRuleListEmptyResult() throws Exception {
        when(lookupService.getProjectSpecialRuleList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<LookupComboDto> result = controller.getProjectSpecialRuleList(999, 999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectSpecialRuleListThrowsException() throws Exception {
        when(lookupService.getProjectSpecialRuleList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getProjectSpecialRuleList(1, 1));
    }

    @Test
    void setLookupServiceTest() {
        LookupService newService = mock(LookupService.class);
        assertDoesNotThrow(() -> controller.setLookupService(newService));
    }

    private List<LookupDto> createMockLookupDtoList() {
        List<LookupDto> list = new ArrayList<>();
        LookupDto dto1 = new LookupDto();
        dto1.setLookupId(1);
        dto1.setLookupName("CONTRACT_TYPE");
        list.add(dto1);

        LookupDto dto2 = new LookupDto();
        dto2.setLookupId(2);
        dto2.setLookupName("EMPLOYEE_STATUS");
        list.add(dto2);

        return list;
    }

    private List<LookupComboDto> createMockLookupComboList() {
        List<LookupComboDto> list = new ArrayList<>();
        list.add(new LookupComboDto());
        list.add(new LookupComboDto());
        return list;
    }
}
