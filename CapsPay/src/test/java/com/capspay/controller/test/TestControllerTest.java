package com.capspay.controller.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;

@ExtendWith(MockitoExtension.class)
class TestControllerTest {

    @InjectMocks
    private TestController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void testControllerInstantiation() {
        TestController newController = new TestController();
        assertNotNull(newController);
    }

    @Test
    void testMultipleInstances() {
        TestController controller1 = new TestController();
        TestController controller2 = new TestController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void testControllerType() {
        assertTrue(controller instanceof TestController);
    }
}

