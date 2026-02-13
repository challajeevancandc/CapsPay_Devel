package com.capspay.controller.setup;

import com.capspay.dto.combo.CostCodeComboDto;
import com.capspay.service.setup.CostCodeService;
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
class CostCodeControllerTest {

    @Mock
    private CostCodeService costCodeService;

    @InjectMocks
    private CostCodeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getCostCodeComboListSuccess() throws Exception {
        List<CostCodeComboDto> mockList = createMockCostCodeComboList();
        when(costCodeService.getCostCodeComboList(anyString(), anyString(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        List<CostCodeComboDto> result = controller.getCostCodeComboList("tk1", "tk2", "tk3", "tk4", "tk5");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(costCodeService, times(1)).getCostCodeComboList(anyString(), anyString(), anyString(), anyString(), anyString());
    }

    @Test
    void getCostCodeComboListWithNullParameters() throws Exception {
        List<CostCodeComboDto> mockList = createMockCostCodeComboList();
        when(costCodeService.getCostCodeComboList(any(), any(), any(), any(), any()))
                .thenReturn(mockList);

        List<CostCodeComboDto> result = controller.getCostCodeComboList(null, null, null, null, null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getCostCodeComboListEmptyResult() throws Exception {
        when(costCodeService.getCostCodeComboList(anyString(), anyString(), anyString(), anyString(), anyString()))
                .thenReturn(Collections.emptyList());

        List<CostCodeComboDto> result = controller.getCostCodeComboList("tk1", "tk2", "tk3", "tk4", "tk5");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCostCodeComboListThrowsException() throws Exception {
        when(costCodeService.getCostCodeComboList(anyString(), anyString(), anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getCostCodeComboList("tk1", "tk2", "tk3", "tk4", "tk5"));
    }

    @Test
    void setCostCodeServiceTest() {
        CostCodeService newService = mock(CostCodeService.class);
        controller.setCostCodeService(newService);
        assertDoesNotThrow(() -> controller.setCostCodeService(newService));
    }

    @Test
    void getCostCodeComboListWithPartialParameters() throws Exception {
        List<CostCodeComboDto> mockList = createMockCostCodeComboList();
        when(costCodeService.getCostCodeComboList(anyString(), any(), any(), any(), any()))
                .thenReturn(mockList);

        List<CostCodeComboDto> result = controller.getCostCodeComboList("tk1", null, null, null, null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getCostCodeComboListMultipleCalls() throws Exception {
        List<CostCodeComboDto> mockList = createMockCostCodeComboList();
        when(costCodeService.getCostCodeComboList(anyString(), anyString(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        controller.getCostCodeComboList("tk1", "tk2", "tk3", "tk4", "tk5");
        controller.getCostCodeComboList("tk1", "tk2", "tk3", "tk4", "tk5");

        verify(costCodeService, times(2)).getCostCodeComboList(anyString(), anyString(), anyString(), anyString(), anyString());
    }

    @Test
    void getCostCodeComboListWithAllParametersNull() throws Exception {
        List<CostCodeComboDto> mockList = createMockCostCodeComboList();
        when(costCodeService.getCostCodeComboList(isNull(), isNull(), isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        List<CostCodeComboDto> result = controller.getCostCodeComboList(null, null, null, null, null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getCostCodeComboListWithOnlyOneParameter() throws Exception {
        List<CostCodeComboDto> mockList = createMockCostCodeComboList();
        when(costCodeService.getCostCodeComboList(eq("tk1Value"), isNull(), isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        List<CostCodeComboDto> result = controller.getCostCodeComboList("tk1Value", null, null, null, null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getCostCodeComboListWithAllParametersFilled() throws Exception {
        List<CostCodeComboDto> mockList = createMockCostCodeComboList();
        when(costCodeService.getCostCodeComboList(eq("tk1"), eq("tk2"), eq("tk3"), eq("tk4"), eq("tk5")))
                .thenReturn(mockList);

        List<CostCodeComboDto> result = controller.getCostCodeComboList("tk1", "tk2", "tk3", "tk4", "tk5");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(costCodeService, times(1)).getCostCodeComboList(eq("tk1"), eq("tk2"), eq("tk3"), eq("tk4"), eq("tk5"));
    }

    private List<CostCodeComboDto> createMockCostCodeComboList() {
        List<CostCodeComboDto> list = new ArrayList<>();

        CostCodeComboDto dto1 = new CostCodeComboDto();
        dto1.setCostCodeId(1);
        list.add(dto1);

        CostCodeComboDto dto2 = new CostCodeComboDto();
        dto2.setCostCodeId(2);
        list.add(dto2);

        return list;
    }
}
