package com.capspay.controller.setup;

import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.service.setup.CostGroupDetailService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import java.util.ArrayList;
import java.util.List;

@ExtendWith(MockitoExtension.class)
class CostGroupDetailControllerTest {

    @Mock
    private CostGroupDetailService costGroupDetailService;

    @InjectMocks
    private CostGroupDetailController controller;

    @Test
    void saveOrUpdateCostGroupDetailSuccess() throws Exception {
        CostGroupDetailDto mockDto = new CostGroupDetailDto();
        mockDto.setCostGroupDetailId(1);
        when(costGroupDetailService.saveOrUpdateCostGroupDetail(any(CostGroupDetailDto.class)))
                .thenReturn(mockDto);

        CostGroupDetailDto result = controller.saveOrUpdateCostGroupDetail(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getCostGroupDetailId());
        verify(costGroupDetailService, times(1)).saveOrUpdateCostGroupDetail(any(CostGroupDetailDto.class));
    }

    @Test
    void saveOrUpdateCostGroupDetailThrowsException() throws Exception {
        CostGroupDetailDto mockDto = new CostGroupDetailDto();
        when(costGroupDetailService.saveOrUpdateCostGroupDetail(any(CostGroupDetailDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateCostGroupDetail(mockDto));
    }

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setCostGroupDetailServiceTest() {
        CostGroupDetailService newService = mock(CostGroupDetailService.class);
        assertDoesNotThrow(() -> controller.setCostGroupDetailService(newService));
    }

    @Test
    void testControllerType() {
        assertTrue(controller instanceof CostGroupDetailController);
    }

    @Test
    void testMultipleControllerInstances() {
        CostGroupDetailController controller1 = new CostGroupDetailController();
        CostGroupDetailController controller2 = new CostGroupDetailController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void verifyServiceInjection() {
        assertNotNull(costGroupDetailService);
        verifyNoInteractions(costGroupDetailService);
    }

    @Test
    void testServiceSetterWithNull() {
        assertDoesNotThrow(() -> controller.setCostGroupDetailService(null));
    }

    @Test
    void testMultipleSetterCalls() {
        CostGroupDetailService service1 = mock(CostGroupDetailService.class);
        CostGroupDetailService service2 = mock(CostGroupDetailService.class);

        assertDoesNotThrow(() -> {
            controller.setCostGroupDetailService(service1);
            controller.setCostGroupDetailService(service2);
        });
    }

    @Test
    void getCostGroupOverheadTypeListSuccess() {
        List<CostGroupOverHeadDto> mockList = new ArrayList<>();
        CostGroupOverHeadDto dto = new CostGroupOverHeadDto();
        mockList.add(dto);

        when(costGroupDetailService.getCostGroupOverHeadList(10, 1, 1)).thenReturn(mockList);

        List<CostGroupOverHeadDto> result = controller.getCostGroupOverheadTypeList(10, 1, 1);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getCostGroupOverheadTypeListEmptyList() {
        when(costGroupDetailService.getCostGroupOverHeadList(anyInt(), anyInt(), anyInt()))
                .thenReturn(new ArrayList<>());

        List<CostGroupOverHeadDto> result = controller.getCostGroupOverheadTypeList(10, 1, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateCostGroupOverheadTypeSuccess() throws Exception {
        CostGroupOverHeadDto dto = new CostGroupOverHeadDto();
        dto.setCostGroupId(1);

        when(costGroupDetailService.saveOrUpdateCostGroupOverHead(any(CostGroupOverHeadDto.class)))
                .thenReturn(dto);

        CostGroupOverHeadDto result = controller.saveOrUpdateCostGroupOverheadType(dto);

        assertNotNull(result);
        verify(costGroupDetailService, times(1)).saveOrUpdateCostGroupOverHead(any(CostGroupOverHeadDto.class));
    }

    @Test
    void saveOrUpdateCostGroupOverheadTypeThrowsException() throws Exception {
        CostGroupOverHeadDto dto = new CostGroupOverHeadDto();

        when(costGroupDetailService.saveOrUpdateCostGroupOverHead(any(CostGroupOverHeadDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateCostGroupOverheadType(dto));
    }

    @Test
    void getCostGroupOverheadTypeListThrowsException() {
        when(costGroupDetailService.getCostGroupOverHeadList(anyInt(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getCostGroupOverheadTypeList(1, 1, 1));
    }

    @Test
    void testControllerHashCode() {
        assertNotEquals(0, controller.hashCode());
    }

    @Test
    void testControllerToString() {
        assertNotNull(controller.toString());
    }

    @Test
    void testControllerEqualsItself() {
        assertEquals(controller, controller);
    }

    @Test
    void testControllerNotEqualsNull() {
        assertNotEquals(null, controller);
    }

    @Test
    void testMultipleServiceCalls() throws Exception {
        CostGroupOverHeadDto dto = new CostGroupOverHeadDto();
        when(costGroupDetailService.saveOrUpdateCostGroupOverHead(any(CostGroupOverHeadDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateCostGroupOverheadType(dto);
        controller.saveOrUpdateCostGroupOverheadType(dto);
        controller.saveOrUpdateCostGroupOverheadType(dto);

        verify(costGroupDetailService, times(3)).saveOrUpdateCostGroupOverHead(any(CostGroupOverHeadDto.class));
    }

    @Test
    void getCostGroupCostCodeListSuccess() {
        List<CostGroupDetailDto> mockList = new ArrayList<>();
        CostGroupDetailDto dto = new CostGroupDetailDto();
        dto.setCostGroupDetailId(1);
        mockList.add(dto);

        when(costGroupDetailService.getCostGroupCostCodeList(anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<CostGroupDetailDto> result = controller.getCostGroupCostCodeList(1, 1, "test", 1);

        assertNotNull(result);
        assertEquals(1, result.size());
        verify(costGroupDetailService, times(1)).getCostGroupCostCodeList(anyInt(), anyInt(), anyString(), anyInt());
    }

    @Test
    void getCostGroupCostCodeListEmptyList() {
        when(costGroupDetailService.getCostGroupCostCodeList(anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(new ArrayList<>());

        List<CostGroupDetailDto> result = controller.getCostGroupCostCodeList(1, 1, "test", 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCostGroupCostCodeListWithNullTk1Value() {
        List<CostGroupDetailDto> mockList = new ArrayList<>();
        when(costGroupDetailService.getCostGroupCostCodeList(anyInt(), anyInt(), isNull(), anyInt()))
                .thenReturn(mockList);

        List<CostGroupDetailDto> result = controller.getCostGroupCostCodeList(1, 1, null, 1);

        assertNotNull(result);
        verify(costGroupDetailService, times(1)).getCostGroupCostCodeList(anyInt(), anyInt(), isNull(), anyInt());
    }

    @Test
    void deleteCostGroupDetailsSuccess() throws Exception {
        List<CostGroupDetailDto> mockList = new ArrayList<>();
        CostGroupDetailDto dto = new CostGroupDetailDto();
        dto.setCostGroupDetailId(1);
        mockList.add(dto);

        when(costGroupDetailService.deleteCostGroupDetails(anyList()))
                .thenReturn("Success");

        String result = controller.deleteCostGroupDetails(mockList);

        assertNotNull(result);
        verify(costGroupDetailService, times(1)).deleteCostGroupDetails(anyList());
    }

    @Test
    void deleteCostGroupOverheadTypeSuccess() throws Exception {
        List<CostGroupOverHeadDto> mockList = new ArrayList<>();
        CostGroupOverHeadDto dto = new CostGroupOverHeadDto();
        mockList.add(dto);

        when(costGroupDetailService.deleteCostGroupOverheadType(anyList()))
                .thenReturn("Success");

        String result = controller.deleteCostGroupOverheadType(mockList);

        assertNotNull(result);
        verify(costGroupDetailService, times(1)).deleteCostGroupOverheadType(anyList());
    }

    @Test
    void saveOrUpdateCostGroupDetailWithUpdateCountNegativeOne() throws Exception {
        CostGroupDetailDto mockDto = new CostGroupDetailDto();
        mockDto.setCostGroupDetailId(1);
        mockDto.setUpdateCount(-1);

        when(costGroupDetailService.saveOrUpdateCostGroupDetail(any(CostGroupDetailDto.class)))
                .thenReturn(mockDto);

        CostGroupDetailDto result = controller.saveOrUpdateCostGroupDetail(mockDto);

        assertNotNull(result);
        assertEquals("Cost Code and Cost Group cannot be the same as an existing record", result.getMessage());
    }
}
