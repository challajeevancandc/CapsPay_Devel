package com.capspay.controller.setup;

import com.capspay.service.setup.ContractUnionScheduleOccupationScaleService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;

@ExtendWith(MockitoExtension.class)
class ContractUnionScheduleOccupationScaleControllerTest {

    @Mock
    private ContractUnionScheduleOccupationScaleService contractUnionScheduleOccupationScaleService;

    @InjectMocks
    private ContractUnionScheduleOccupationScaleController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void testContractUnionScheduleOccupationScaleControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(contractUnionScheduleOccupationScaleService);
    }

    @Test
    void testControllerType() {
        assertNotNull(controller);
    }
}

