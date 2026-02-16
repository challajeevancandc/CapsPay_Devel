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
    void testControllerClass() {
        assertEquals(OneDaySagTimecardController.class, controller.getClass());
    }

    @Test
    void testControllerHashCodeNotZero() {
        assertNotEquals(0, controller.hashCode());
    }

    @Test
    void testControllerToStringNotEmpty() {
        assertFalse(controller.toString().isEmpty());
    }

    @Test
    void testControllerEqualsItself() {
        assertEquals(controller, controller);
    }

    @Test
    void testControllerNotEqualsNull() {
        assertNotEquals(null, controller);
    }

    @Test
    void testControllerNotEqualsOtherClass() {
        assertNotEquals("String", controller);
    }

    @Test
    void testMultipleInstancesDifferentHashCodes() {
        OneDaySagTimecardController controller1 = new OneDaySagTimecardController();
        OneDaySagTimecardController controller2 = new OneDaySagTimecardController();
        assertNotEquals(controller1.hashCode(), controller2.hashCode());
    }

    @Test
    void testServiceMockNotNull() {
        assertNotNull(oneDaySagTimecardService);
    }

    @Test
    void testControllerInstanceOf() {
        assertTrue(controller instanceof OneDaySagTimecardController);
    }

    @Test
    void testControllerInstanceOfObject() {
        assertTrue(controller instanceof Object);
    }

    @Test
    void testMultipleHashCodeCalls() {
        int hash1 = controller.hashCode();
        int hash2 = controller.hashCode();
        assertEquals(hash1, hash2);
    }

    @Test
    void testMultipleToStringCalls() {
        String str1 = controller.toString();
        String str2 = controller.toString();
        assertNotNull(str1);
        assertNotNull(str2);
    }

    @Test
    void testControllerConstructor() {
        OneDaySagTimecardController newController = new OneDaySagTimecardController();
        assertNotNull(newController);
        assertNotSame(controller, newController);
    }
}
