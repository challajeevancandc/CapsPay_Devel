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
}

