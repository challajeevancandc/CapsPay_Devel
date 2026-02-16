package com.capspay.controller.timecard;

import com.capspay.service.timecard.OneDaySagTimecardService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class OneDaySagTimecardControllerTest {

    @Mock
    private OneDaySagTimecardService oneDaySagTimecardService;

    @InjectMocks
    private OneDaySagTimecardController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setOneDaySagTimecardServiceTest() {
        OneDaySagTimecardService newService = mock(OneDaySagTimecardService.class);
        assertDoesNotThrow(() -> controller.setOneDaySagTimecardService(newService));
    }

    @Test
    void testOneDaySagTimecardControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(oneDaySagTimecardService);
    }

    @Test
    void testControllerType() {
        assertNotNull(controller);
    }

    @Test
    void testMultipleControllerInstances() {
        OneDaySagTimecardController controller1 = new OneDaySagTimecardController();
        OneDaySagTimecardController controller2 = new OneDaySagTimecardController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void verifyServiceInjection() {
        assertNotNull(oneDaySagTimecardService);
        verifyNoInteractions(oneDaySagTimecardService);
    }

    @Test
    void testServiceSetterWithNull() {
        assertDoesNotThrow(() -> controller.setOneDaySagTimecardService(null));
    }

    @Test
    void testMultipleSetterCalls() {
        OneDaySagTimecardService service1 = mock(OneDaySagTimecardService.class);
        OneDaySagTimecardService service2 = mock(OneDaySagTimecardService.class);

        assertDoesNotThrow(() -> {
            controller.setOneDaySagTimecardService(service1);
            controller.setOneDaySagTimecardService(service2);
        });
    }
}

