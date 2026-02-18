package com.capspay.controller.security;

import com.capspay.dto.security.RoleMappingDto;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.service.login.LoginService;
import com.capspay.service.security.UserService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.ResponseList;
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
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class UserControllerTest {

    @Mock
    private UserService userService;

    @Mock
    private LoginService loginService;

    @Mock
    private HttpServletRequest request;

    @Mock
    private HttpServletResponse response;

    @Mock
    private HttpSession session;

    @InjectMocks
    private UserController controller;

    private UserDto testUserDto;
    private SecurityUserDto testSecurityUserDto;

    @BeforeEach
    void setUp() {
        testUserDto = new UserDto();
        testUserDto.setUserId("1");
        testUserDto.setEmail("testuser@example.com");
        testUserDto.setFirstName("Test");
        testUserDto.setLastName("User");
        testUserDto.setTotalCount(10);

        testSecurityUserDto = new SecurityUserDto();
        testSecurityUserDto.setUserId("1");
        testSecurityUserDto.setEmail("testuser@example.com");
        testSecurityUserDto.setFirstName("Test");
        testSecurityUserDto.setLastName("User");
    }

    @Test
    void getUserListWithAllParametersSuccessfully() throws Exception {
        List<UserDto> mockList = createMockUserList(11);
        when(userService.getUserList(1, 0, 10, "username", "ASC", "filter"))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 10, "username", "ASC", "filter");

        assertNotNull(result);
        assertEquals(10, result.getData().size());
        assertEquals(10, result.getTotal());
        verify(userService, times(1)).getUserList(1, 0, 10, "username", "ASC", "filter");
    }

    @Test
    void getUserListWithNullShowClientUserParameter() throws Exception {
        List<UserDto> mockList = createMockUserList(2);
        when(userService.getUserList(isNull(), eq(0), eq(10), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(null, 0, 10, "username", "ASC", "filter");

        assertNotNull(result);
        assertEquals(1, result.getData().size());
        verify(userService, times(1)).getUserList(null, 0, 10, "username", "ASC", "filter");
    }

    @Test
    void getUserListWithNullFilterParameter() throws Exception {
        List<UserDto> mockList = createMockUserList(3);
        when(userService.getUserList(eq(1), anyInt(), anyInt(), anyString(), anyString(), isNull()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 10, "username", "ASC", null);

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        verify(userService, times(1)).getUserList(1, 0, 10, "username", "ASC", null);
    }

    @Test
    void getUserListWithEmptyListResult() throws Exception {
        UserDto countDto = new UserDto();
        countDto.setTotalCount(0);
        List<UserDto> mockList = new ArrayList<>();
        mockList.add(countDto);

        when(userService.getUserList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 10, "username", "ASC", "filter");

        assertNotNull(result);
        assertEquals(0, result.getData().size());
        assertEquals(0, result.getTotal());
    }

    @Test
    void getUserListWithDifferentSortColumnEmail() throws Exception {
        List<UserDto> mockList = createMockUserList(2);
        when(userService.getUserList(anyInt(), anyInt(), anyInt(), eq("email"), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 10, "email", "ASC", "filter");

        assertNotNull(result);
        verify(userService, times(1)).getUserList(1, 0, 10, "email", "ASC", "filter");
    }

    @Test
    void getUserListWithDifferentSortColumnFirstName() throws Exception {
        List<UserDto> mockList = createMockUserList(2);
        when(userService.getUserList(anyInt(), anyInt(), anyInt(), eq("firstName"), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 10, "firstName", "DESC", "filter");

        assertNotNull(result);
        verify(userService, times(1)).getUserList(1, 0, 10, "firstName", "DESC", "filter");
    }

    @Test
    void getUserListWithDescendingOrder() throws Exception {
        List<UserDto> mockList = createMockUserList(2);
        when(userService.getUserList(anyInt(), anyInt(), anyInt(), anyString(), eq("DESC"), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 10, "username", "DESC", "filter");

        assertNotNull(result);
        verify(userService, times(1)).getUserList(1, 0, 10, "username", "DESC", "filter");
    }

    @Test
    void getUserListWithLargePageSize() throws Exception {
        List<UserDto> mockList = createMockUserList(51);
        when(userService.getUserList(anyInt(), anyInt(), eq(50), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 50, "username", "ASC", "filter");

        assertNotNull(result);
        assertEquals(50, result.getData().size());
        verify(userService, times(1)).getUserList(1, 0, 50, "username", "ASC", "filter");
    }

    @Test
    void getUserListWithPagination() throws Exception {
        List<UserDto> mockList = createMockUserList(2);
        when(userService.getUserList(anyInt(), eq(20), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 20, 10, "username", "ASC", "filter");

        assertNotNull(result);
        verify(userService, times(1)).getUserList(1, 20, 10, "username", "ASC", "filter");
    }

    @Test
    void getUserListWithSpecialCharactersInFilter() throws Exception {
        List<UserDto> mockList = createMockUserList(2);
        when(userService.getUserList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 10, "username", "ASC", "test@#$%");

        assertNotNull(result);
        verify(userService, times(1)).getUserList(eq(1), eq(0), eq(10), eq("username"), eq("ASC"), anyString());
    }

    @Test
    void getUserListServiceThrowsException() throws Exception {
        when(userService.getUserList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () ->
            controller.getUserList(1, 0, 10, "username", "ASC", "filter"));
    }

    @Test
    void getUserListWithNegativeStartIndex() throws Exception {
        List<UserDto> mockList = createMockUserList(2);
        when(userService.getUserList(anyInt(), eq(-1), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, -1, 10, "username", "ASC", "filter");

        assertNotNull(result);
        verify(userService, times(1)).getUserList(1, -1, 10, "username", "ASC", "filter");
    }

    @Test
    void getUserListWithZeroPageSize() throws Exception {
        List<UserDto> mockList = createMockUserList(1);
        when(userService.getUserList(anyInt(), anyInt(), eq(0), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 0, "username", "ASC", "filter");

        assertNotNull(result);
        verify(userService, times(1)).getUserList(1, 0, 0, "username", "ASC", "filter");
    }

    @Test
    void getUserListWithShowClientUserZero() throws Exception {
        List<UserDto> mockList = createMockUserList(2);
        when(userService.getUserList(eq(0), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(0, 0, 10, "username", "ASC", "filter");

        assertNotNull(result);
        verify(userService, times(1)).getUserList(0, 0, 10, "username", "ASC", "filter");
    }

    @Test
    void getUserListWithEmptyFilter() throws Exception {
        List<UserDto> mockList = createMockUserList(2);
        when(userService.getUserList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), eq("")))
                .thenReturn(mockList);

        ResponseList<List<UserDto>> result = controller.getUserList(1, 0, 10, "username", "ASC", "");

        assertNotNull(result);
        verify(userService, times(1)).getUserList(1, 0, 10, "username", "ASC", "");
    }

    @Test
    void getUserRoleListSuccessfully() throws Exception {
        List<RoleMappingDto> mockRoles = createMockRoleList(3);
        when(userService.getUserRoleList(1))
                .thenReturn(mockRoles);

        List<RoleMappingDto> result = controller.getUserRoleList(1);

        assertNotNull(result);
        assertEquals(3, result.size());
        verify(userService, times(1)).getUserRoleList(1);
    }

    @Test
    void getUserRoleListWithNullUserId() throws Exception {
        List<RoleMappingDto> mockRoles = new ArrayList<>();
        when(userService.getUserRoleList(null))
                .thenReturn(mockRoles);

        List<RoleMappingDto> result = controller.getUserRoleList(null);

        assertNotNull(result);
        assertEquals(0, result.size());
        verify(userService, times(1)).getUserRoleList(null);
    }

    @Test
    void getUserRoleListWithEmptyResult() throws Exception {
        when(userService.getUserRoleList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<RoleMappingDto> result = controller.getUserRoleList(1);

        assertNotNull(result);
        assertEquals(0, result.size());
    }

    @Test
    void getUserRoleListWithDifferentUserId() throws Exception {
        List<RoleMappingDto> mockRoles = createMockRoleList(2);
        when(userService.getUserRoleList(999))
                .thenReturn(mockRoles);

        List<RoleMappingDto> result = controller.getUserRoleList(999);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(userService, times(1)).getUserRoleList(999);
    }

    @Test
    void getUserRoleListServiceThrowsException() throws Exception {
        when(userService.getUserRoleList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getUserRoleList(1));
    }

    @Test
    void saveOrUpdateUserRolesSuccessfully() throws Exception {
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(testUserDto);
        when(userService.saveOrUpdateUserRoles(any(SecurityUserDto.class))).thenReturn(testSecurityUserDto);
        when(loginService.getUserSecurables(anyString())).thenReturn(createSecurablesList());

        SecurityUserDto result = controller.saveOrUpdateUserRoles(testSecurityUserDto, request, response, session);

        assertNotNull(result);
        assertEquals("1", result.getUserId());
        verify(userService, times(1)).saveOrUpdateUserRoles(any(SecurityUserDto.class));
        verify(loginService, times(1)).getUserSecurables(anyString());
    }

    @Test
    void saveOrUpdateUserRolesWithNullUserInSession() {
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(null);

        assertThrows(Exception.class, () ->
            controller.saveOrUpdateUserRoles(testSecurityUserDto, request, response, session));
    }

    @Test
    void saveOrUpdateUserRolesUpdatesSessionForSameUser() throws Exception {
        testSecurityUserDto.setUserId("1");
        testUserDto.setUserId("1");

        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(testUserDto);
        when(userService.saveOrUpdateUserRoles(any(SecurityUserDto.class))).thenReturn(testSecurityUserDto);
        when(loginService.getUserSecurables(anyString())).thenReturn(createSecurablesList());

        SecurityUserDto result = controller.saveOrUpdateUserRoles(testSecurityUserDto, request, response, session);

        assertNotNull(result);
        verify(session, times(1)).setAttribute(eq(ApplicationConstants.USER_INFO), any(UserDto.class));
    }

    @Test
    void saveOrUpdateUserRolesDoesNotUpdateSessionForDifferentUser() throws Exception {
        testSecurityUserDto.setUserId("2");
        testUserDto.setUserId("1");

        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(testUserDto);
        when(userService.saveOrUpdateUserRoles(any(SecurityUserDto.class))).thenReturn(testSecurityUserDto);
        when(loginService.getUserSecurables(anyString())).thenReturn(createSecurablesList());

        SecurityUserDto result = controller.saveOrUpdateUserRoles(testSecurityUserDto, request, response, session);

        assertNotNull(result);
        verify(session, never()).setAttribute(eq(ApplicationConstants.USER_INFO), any(UserDto.class));
    }

    @Test
    void saveOrUpdateUserRolesClearsSensitiveData() throws Exception {
        testSecurityUserDto.setSalt("testSalt");
        testSecurityUserDto.setPwrdHash("testHash");

        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(testUserDto);
        when(userService.saveOrUpdateUserRoles(any(SecurityUserDto.class))).thenReturn(testSecurityUserDto);
        when(loginService.getUserSecurables(anyString())).thenReturn(createSecurablesList());

        SecurityUserDto result = controller.saveOrUpdateUserRoles(testSecurityUserDto, request, response, session);

        assertEquals("", result.getSalt());
        assertEquals("", result.getPwrdHash());
    }

    @Test
    void saveOrUpdateUserRolesServiceThrowsException() throws Exception {
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(testUserDto);
        when(userService.saveOrUpdateUserRoles(any(SecurityUserDto.class)))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () ->
            controller.saveOrUpdateUserRoles(testSecurityUserDto, request, response, session));
    }

    @Test
    void saveOrUpdateUserRolesWithNewUser() throws Exception {
        SecurityUserDto newUser = new SecurityUserDto();
        newUser.setUserId("100");
        newUser.setEmail("newuser@example.com");

        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(testUserDto);
        when(userService.saveOrUpdateUserRoles(any(SecurityUserDto.class))).thenReturn(newUser);
        when(loginService.getUserSecurables(anyString())).thenReturn(createSecurablesList());

        SecurityUserDto result = controller.saveOrUpdateUserRoles(newUser, request, response, session);

        assertNotNull(result);
        assertEquals("100", result.getUserId());
    }

    @Test
    void saveOrUpdateUserRolesWithEmptySecurables() throws Exception {
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(testUserDto);
        when(userService.saveOrUpdateUserRoles(any(SecurityUserDto.class))).thenReturn(testSecurityUserDto);
        when(loginService.getUserSecurables(anyString())).thenReturn(Collections.emptyList());

        SecurityUserDto result = controller.saveOrUpdateUserRoles(testSecurityUserDto, request, response, session);

        assertNotNull(result);
        assertEquals(0, result.getSecurables().size());
    }

    @Test
    void saveOrUpdateUserRolesUpdatesRedisData() throws Exception {
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(testUserDto);
        when(userService.saveOrUpdateUserRoles(any(SecurityUserDto.class))).thenReturn(testSecurityUserDto);
        when(loginService.getUserSecurables(anyString())).thenReturn(createSecurablesList());

        controller.saveOrUpdateUserRoles(testSecurityUserDto, request, response, session);

        verify(userService, times(1)).updateRedisDataBySecurableWhenRolesUpdate(any(SecurityUserDto.class));
    }

    private List<UserDto> createMockUserList(int count) {
        List<UserDto> list = new ArrayList<>();
        for (int i = 0; i < count - 1; i++) {
            UserDto dto = new UserDto();
            dto.setUserId(String.valueOf(i + 1));
            dto.setEmail("user" + i + "@example.com");
            dto.setFirstName("First" + i);
            dto.setLastName("Last" + i);
            list.add(dto);
        }
        UserDto lastDto = new UserDto();
        lastDto.setTotalCount(count - 1);
        list.add(lastDto);
        return list;
    }

    private List<RoleMappingDto> createMockRoleList(int count) {
        List<RoleMappingDto> list = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            RoleMappingDto dto = new RoleMappingDto();
            dto.setRoleName("Role" + i);
            list.add(dto);
        }
        return list;
    }

    private List<Integer> createSecurablesList() {
        List<Integer> securables = new ArrayList<>();
        securables.add(1);
        securables.add(2);
        securables.add(3);
        return securables;
    }
}

