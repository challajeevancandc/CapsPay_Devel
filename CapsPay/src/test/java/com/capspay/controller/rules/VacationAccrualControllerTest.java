package com.capspay.controller.rules;

import com.capspay.service.rules.VacationAccrualService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;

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
    void testVacationAccrualControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(vacationAccrualService);
    }

    @Test
    void testControllerType() {
        assertNotNull(controller);
    }
}

