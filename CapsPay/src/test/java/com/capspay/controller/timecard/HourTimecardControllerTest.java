package com.capspay.controller.timecard;

import com.capspay.service.timecard.HourTimecardService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class HourTimecardControllerTest {

    @Mock
    private HourTimecardService hourTimecardService;

    @InjectMocks
    private HourTimecardController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setHourTimecardServiceTest() {
        HourTimecardService newService = mock(HourTimecardService.class);
        assertDoesNotThrow(() -> controller.setHourTimecardService(newService));
    }

    @Test
    void testHourTimecardControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(hourTimecardService);
    }

    @Test
    void testControllerType() {
        assertTrue(controller instanceof HourTimecardController);
    }
}

