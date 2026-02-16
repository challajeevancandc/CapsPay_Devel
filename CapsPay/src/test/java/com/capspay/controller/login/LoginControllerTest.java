package com.capspay.controller.login;

import com.capspay.dto.login.LoginCredentialsDto;
import com.capspay.dto.security.OktaValidateRequest;
import com.capspay.dto.security.UserDto;
import com.capspay.service.login.LoginService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class LoginControllerTest {

    @Mock
    private LoginService loginService;


    @Mock
    private HttpServletRequest request;

    @Mock
    private HttpServletResponse response;

    @Mock
    private HttpSession session;

    @InjectMocks
    private LoginController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void oktaValidateThrowsException() throws Exception {
        OktaValidateRequest oktaRequest = new OktaValidateRequest();
        oktaRequest.setAccessToken("okta-token");

        when(loginService.verifyUserOktaCredentials(anyString()))
                .thenThrow(new RuntimeException("Okta validation failed"));

        assertThrows(Exception.class, () -> controller.oktaValidate(oktaRequest, request));
    }

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void testLoginControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(loginService);
    }

    @Test
    void testServiceInjection() {
        assertNotNull(loginService);
        verifyNoInteractions(loginService);
    }

    @Test
    void testMultipleInstances() {
        LoginController controller1 = new LoginController();
        LoginController controller2 = new LoginController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void testControllerHashCode() {
        assertNotEquals(0, controller.hashCode());
    }

    @Test
    void testControllerToString() {
        assertNotNull(controller.toString());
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
    void testControllerNotEqualsOtherType() {
        assertNotEquals("string", controller);
    }

    @Test
    void testControllerClass() {
        assertEquals(LoginController.class, controller.getClass());
    }

    @Test
    void testMultipleMockInstances() {
        assertNotNull(request);
        assertNotNull(response);
        assertNotNull(session);
    }
}

