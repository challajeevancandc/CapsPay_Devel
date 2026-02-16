package com.capspay.controller.setup;

import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.service.setup.CostGroupDetailService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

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
}

