package com.capspay.controller.rules;

import com.capspay.service.rules.SickTimeZipCodesService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;

@ExtendWith(MockitoExtension.class)
class SickTimeZipCodesControllerTest {

    @Mock
    private SickTimeZipCodesService sickTimeZipCodesService;

    @InjectMocks
    private SickTimeZipCodesController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void testSickTimeZipCodesControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(sickTimeZipCodesService);
    }

    @Test
    void testControllerType() {
        assertNotNull(controller);
    }
}

