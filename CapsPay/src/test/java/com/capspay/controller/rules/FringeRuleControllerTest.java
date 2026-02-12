package com.capspay.controller.rules;

import com.capspay.dto.combo.FringeRuleComboDto;
import com.capspay.dto.rules.FringeRuleDto;
import com.capspay.service.rules.FringeRuleService;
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
class FringeRuleControllerTest {

    @Mock
    private FringeRuleService fringeRuleService;

    @InjectMocks
    private FringeRuleController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getFringeRuleListSuccess() throws Exception {
        List<FringeRuleDto> mockList = createMockFringeRuleList();
        when(fringeRuleService.getFringeRuleList())
                .thenReturn(mockList);

        List<FringeRuleDto> result = controller.getFringeRuleList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(fringeRuleService, times(1)).getFringeRuleList();
    }

    @Test
    void getFringeRuleListEmptyResult() throws Exception {
        when(fringeRuleService.getFringeRuleList())
                .thenReturn(Collections.emptyList());

        List<FringeRuleDto> result = controller.getFringeRuleList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFringeRuleListThrowsException() throws Exception {
        when(fringeRuleService.getFringeRuleList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getFringeRuleList());
    }

    @Test
    void saveOrUpdateFringeRuleSuccess() throws Exception {
        FringeRuleDto dto = createMockFringeRuleDto();
        dto.setIsDuplicate(0);
        when(fringeRuleService.saveOrUpdateFringeRule(any(FringeRuleDto.class)))
                .thenReturn(dto);

        FringeRuleDto result = controller.saveOrUpdateFringeRule(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(fringeRuleService, times(1)).saveOrUpdateFringeRule(any(FringeRuleDto.class));
    }

    @Test
    void saveOrUpdateFringeRuleThrowsException() throws Exception {
        FringeRuleDto dto = createMockFringeRuleDto();
        dto.setIsDuplicate(0);
        when(fringeRuleService.saveOrUpdateFringeRule(any(FringeRuleDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateFringeRule(dto));
    }

    @Test
    void getFringeRuleComboListSuccess() throws Exception {
        List<FringeRuleComboDto> mockList = createMockFringeRuleComboList();
        when(fringeRuleService.getFringeRuleComboList())
                .thenReturn(mockList);

        List<FringeRuleComboDto> result = controller.getFringeRuleComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(fringeRuleService, times(1)).getFringeRuleComboList();
    }

    @Test
    void getFringeRuleComboListEmptyResult() throws Exception {
        when(fringeRuleService.getFringeRuleComboList())
                .thenReturn(Collections.emptyList());

        List<FringeRuleComboDto> result = controller.getFringeRuleComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFringeRuleComboListThrowsException() throws Exception {
        when(fringeRuleService.getFringeRuleComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getFringeRuleComboList());
    }

    @Test
    void setFringeRuleServiceTest() {
        FringeRuleService newService = mock(FringeRuleService.class);
        controller.setFringeRuleService(newService);
        assertDoesNotThrow(() -> controller.setFringeRuleService(newService));
    }

    @Test
    void getFringeRuleListReturnsNull() throws Exception {
        when(fringeRuleService.getFringeRuleList())
                .thenReturn(null);

        List<FringeRuleDto> result = controller.getFringeRuleList();

        assertNull(result);
    }

    @Test
    void getFringeRuleComboListReturnsNull() throws Exception {
        when(fringeRuleService.getFringeRuleComboList())
                .thenReturn(null);

        List<FringeRuleComboDto> result = controller.getFringeRuleComboList();

        assertNull(result);
    }

    @Test
    void getFringeRuleListMultipleCalls() throws Exception {
        List<FringeRuleDto> mockList = createMockFringeRuleList();
        when(fringeRuleService.getFringeRuleList())
                .thenReturn(mockList);

        controller.getFringeRuleList();
        controller.getFringeRuleList();

        verify(fringeRuleService, times(2)).getFringeRuleList();
    }

    @Test
    void saveOrUpdateFringeRuleMultipleCalls() throws Exception {
        FringeRuleDto dto = createMockFringeRuleDto();
        dto.setIsDuplicate(0);
        when(fringeRuleService.saveOrUpdateFringeRule(any(FringeRuleDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateFringeRule(dto);
        controller.saveOrUpdateFringeRule(dto);

        verify(fringeRuleService, times(2)).saveOrUpdateFringeRule(any(FringeRuleDto.class));
    }

    @Test
    void getFringeRuleComboListMultipleCalls() throws Exception {
        List<FringeRuleComboDto> mockList = createMockFringeRuleComboList();
        when(fringeRuleService.getFringeRuleComboList())
                .thenReturn(mockList);

        controller.getFringeRuleComboList();
        controller.getFringeRuleComboList();

        verify(fringeRuleService, times(2)).getFringeRuleComboList();
    }

    @Test
    void setFringeRuleServiceWithNull() {
        assertDoesNotThrow(() -> controller.setFringeRuleService(null));
    }

    @Test
    void getFringeRuleListThrowsNullPointerException() throws Exception {
        when(fringeRuleService.getFringeRuleList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getFringeRuleList());
    }

    @Test
    void saveOrUpdateFringeRuleThrowsNullPointerException() throws Exception {
        FringeRuleDto dto = createMockFringeRuleDto();
        dto.setIsDuplicate(0);
        when(fringeRuleService.saveOrUpdateFringeRule(any(FringeRuleDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateFringeRule(dto));
    }

    @Test
    void getFringeRuleComboListThrowsNullPointerException() throws Exception {
        when(fringeRuleService.getFringeRuleComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getFringeRuleComboList());
    }

    @Test
    void getFringeRuleListWithSingleItem() throws Exception {
        List<FringeRuleDto> singleList = new ArrayList<>();
        FringeRuleDto dto = new FringeRuleDto();
        singleList.add(dto);

        when(fringeRuleService.getFringeRuleList())
                .thenReturn(singleList);

        List<FringeRuleDto> result = controller.getFringeRuleList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateFringeRuleWithNullDto() throws Exception {

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateFringeRule(null));
    }

    @Test
    void getFringeRuleListThrowsIllegalArgumentException() throws Exception {
        when(fringeRuleService.getFringeRuleList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getFringeRuleList());
    }

    @Test
    void saveOrUpdateFringeRuleSetsSuccessFlag() throws Exception {
        FringeRuleDto dto = createMockFringeRuleDto();
        dto.setIsDuplicate(0);
        dto.setSuccess(false);
        when(fringeRuleService.saveOrUpdateFringeRule(any(FringeRuleDto.class)))
                .thenReturn(dto);

        FringeRuleDto result = controller.saveOrUpdateFringeRule(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    private List<FringeRuleDto> createMockFringeRuleList() {
        List<FringeRuleDto> list = new ArrayList<>();
        FringeRuleDto dto1 = new FringeRuleDto();
        list.add(dto1);

        FringeRuleDto dto2 = new FringeRuleDto();
        list.add(dto2);

        return list;
    }

    private List<FringeRuleComboDto> createMockFringeRuleComboList() {
        List<FringeRuleComboDto> list = new ArrayList<>();
        FringeRuleComboDto dto1 = new FringeRuleComboDto();
        list.add(dto1);

        FringeRuleComboDto dto2 = new FringeRuleComboDto();
        list.add(dto2);

        return list;
    }

    private FringeRuleDto createMockFringeRuleDto() {
        FringeRuleDto dto = new FringeRuleDto();
        return dto;
    }
}
