package com.capspay.controller.rules;

import com.capspay.service.rules.VacationAccrualService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class VacationAccrualControllerTest {

    @Mock
    private VacationAccrualService vacationAccrualService;

    @InjectMocks
    private VacationAccrualController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void setVacationAccrualServiceTest() {
        VacationAccrualService newService = mock(VacationAccrualService.class);
        assertDoesNotThrow(() -> controller.setVacationAccrualService(newService));
    }

    @Test
    void testVacationAccrualControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(vacationAccrualService);
    }

    @Test
    void testControllerType() {
        assertTrue(controller instanceof VacationAccrualController);
    }
}

