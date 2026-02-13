package com.capspay.controller.login;

import com.capspay.dto.login.LoginCredentialsDto;
import com.capspay.dto.login.ForgotPasswordDto;
import com.capspay.dto.login.ResetPasswordDto;
import com.capspay.dto.security.OktaValidateRequest;
import com.capspay.dto.security.UserDto;
import com.capspay.service.login.LoginService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.env.Environment;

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
    private Environment environment;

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
    void loginSuccess() throws Exception {
        LoginCredentialsDto loginDto = new LoginCredentialsDto();
        loginDto.setUserId("testuser");
        loginDto.setPwrd("U2FsdGVkX1+encrypted");

        UserDto mockUser = new UserDto();
        mockUser.setUserId("testuser");
        mockUser.setLoginSuccess(true);
        mockUser.setSecuredToken("mock-token");
        mockUser.setSalt("");
        mockUser.setPwrdHash("");
        mockUser.setSecurityAnswer1("");
        mockUser.setSecurityAnswer2("");
        mockUser.setSecurityAnswer3("");
        mockUser.setSecurityAnswerSalt("");

        when(request.getSession(false)).thenReturn(null);
        when(request.getSession(true)).thenReturn(session);
        when(loginService.verifyUserCredentials(anyString(), anyString()))
                .thenReturn(mockUser);

        UserDto result = controller.login(loginDto, request, response);

        assertNotNull(result);
        assertTrue(result.isLoginSuccess());
        verify(session, times(3)).setAttribute(anyString(), any());
    }

    @Test
    void loginFailure() throws Exception {
        LoginCredentialsDto loginDto = new LoginCredentialsDto();
        loginDto.setUserId("testuser");
        loginDto.setPwrd("U2FsdGVkX1+encrypted");

        UserDto mockUser = new UserDto();
        mockUser.setUserId("testuser");
        mockUser.setLoginSuccess(false);

        when(request.getSession(false)).thenReturn(null);
        when(loginService.verifyUserCredentials(anyString(), anyString()))
                .thenReturn(mockUser);

        UserDto result = controller.login(loginDto, request, response);

        assertNotNull(result);
        assertFalse(result.isLoginSuccess());
    }

    @Test
    void loginInvalidatesExistingSession() throws Exception {
        LoginCredentialsDto loginDto = new LoginCredentialsDto();
        loginDto.setUserId("testuser");
        loginDto.setPwrd("U2FsdGVkX1+encrypted");

        UserDto mockUser = new UserDto();
        mockUser.setUserId("testuser");
        mockUser.setLoginSuccess(true);
        mockUser.setSecuredToken("mock-token");

        when(request.getSession(false)).thenReturn(session);
        when(request.getSession(true)).thenReturn(session);
        when(loginService.verifyUserCredentials(anyString(), anyString()))
                .thenReturn(mockUser);

        UserDto result = controller.login(loginDto, request, response);

        assertNotNull(result);
        verify(session, times(1)).invalidate();
    }

    @Test
    void oktaValidateSuccess() throws Exception {
        OktaValidateRequest oktaRequest = new OktaValidateRequest();
        oktaRequest.setAccessToken("okta-token");

        UserDto mockUser = new UserDto();
        mockUser.setUserId("oktauser");
        mockUser.setSecuredToken("okta-token");
        List<UserDto> mockUserList = new ArrayList<>();
        mockUserList.add(mockUser);

        when(request.getSession(false)).thenReturn(null);
        when(request.getSession(true)).thenReturn(session);
        when(loginService.verifyUserOktaCredentials(anyString()))
                .thenReturn(mockUserList);

        List<UserDto> result = controller.oktaValidate(oktaRequest, request);

        assertNotNull(result);
        assertEquals(1, result.size());
        verify(session, times(3)).setAttribute(anyString(), any());
    }

    @Test
    void oktaValidateEmptyUserList() throws Exception {
        OktaValidateRequest oktaRequest = new OktaValidateRequest();
        oktaRequest.setAccessToken("okta-token");

        when(request.getSession(false)).thenReturn(null);
        when(loginService.verifyUserOktaCredentials(anyString()))
                .thenReturn(new ArrayList<>());

        List<UserDto> result = controller.oktaValidate(oktaRequest, request);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void oktaValidateThrowsException() throws Exception {
        OktaValidateRequest oktaRequest = new OktaValidateRequest();
        oktaRequest.setAccessToken("okta-token");

        when(loginService.verifyUserOktaCredentials(anyString()))
                .thenThrow(new RuntimeException("Okta validation failed"));

        assertThrows(Exception.class, () -> controller.oktaValidate(oktaRequest, request));
    }
}

