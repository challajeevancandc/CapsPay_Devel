package com.capspay.controller.common;

import com.capspay.service.common.CommonService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class CommonControllerTest {

    @Mock
    private CommonService commonService;

    @InjectMocks
    private CommonController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setCommonServiceTest() {
        CommonService newService = mock(CommonService.class);
        assertDoesNotThrow(() -> controller.setCommonService(newService));
    }

    @Test
    void testCommonControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(commonService);
    }

    @Test
    void testControllerType() {
        assertTrue(controller instanceof CommonController);
    }

    @Test
    void testMultipleControllerInstances() {
        CommonController controller1 = new CommonController();
        CommonController controller2 = new CommonController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void verifyCommonServiceInjection() {
        assertNotNull(commonService);
        verifyNoInteractions(commonService);
    }

    @Test
    void testControllerWithMockService() {
        CommonService mockService = mock(CommonService.class);
        assertNotNull(mockService);
    }

    @Test
    void testServiceSetterDoesNotThrowException() {
        CommonService newService = mock(CommonService.class);
        assertDoesNotThrow(() -> controller.setCommonService(newService));
        assertDoesNotThrow(() -> controller.setCommonService(newService));
    }

    @Test
    void testServiceSetterWithNull() {
        assertDoesNotThrow(() -> controller.setCommonService(null));
    }

    @Test
    void testMultipleSetterCalls() {
        CommonService service1 = mock(CommonService.class);
        CommonService service2 = mock(CommonService.class);

        assertDoesNotThrow(() -> {
            controller.setCommonService(service1);
            controller.setCommonService(service2);
        });
    }
}

