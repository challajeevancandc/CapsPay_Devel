package com.capspay.controller.security;

import com.capspay.dao.security.RedisDAO;
import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.SecurableDto;
import com.capspay.dto.security.SecurityRoleDto;
import com.capspay.service.security.RoleService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class RoleControllerTest {

    @Mock
    private RoleService roleService;

    @Mock
    private RedisDAO redisDAO;

    @InjectMocks
    private RoleController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getRolesListSuccess() throws Exception {
        List<RoleDto> mockList = createMockRoleList();
        when(roleService.getRolesList())
                .thenReturn(mockList);

        List<RoleDto> result = controller.getRolesList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(roleService, times(1)).getRolesList();
    }

    @Test
    void getRolesListEmptyResult() throws Exception {
        when(roleService.getRolesList())
                .thenReturn(Collections.emptyList());

        List<RoleDto> result = controller.getRolesList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getRolesListThrowsException() throws Exception {
        when(roleService.getRolesList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getRolesList());
    }

    @Test
    void getSecurableListSuccess() throws Exception {
        List<SecurableDto> mockList = createMockSecurableList();
        when(roleService.getSecurableList(anyInt()))
                .thenReturn(mockList);

        List<SecurableDto> result = controller.getSecurableList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(roleService, times(1)).getSecurableList(anyInt());
    }

    @Test
    void getSecurableListEmptyResult() throws Exception {
        when(roleService.getSecurableList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<SecurableDto> result = controller.getSecurableList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSecurableListThrowsException() throws Exception {
        when(roleService.getSecurableList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getSecurableList(1));
    }

    @Test
    void saveOrUpdateRoleSecurablesSuccess() throws Exception {
        SecurityRoleDto dto = createMockSecurityRoleDto();
        when(roleService.saveOrUpdateRoleSecurables(any(SecurityRoleDto.class)))
                .thenReturn(dto);

        SecurityRoleDto result = controller.saveOrUpdateRoleSecurables(dto);

        assertNotNull(result);
        verify(roleService, times(1)).saveOrUpdateRoleSecurables(any(SecurityRoleDto.class));
    }

    @Test
    void saveOrUpdateRoleSecurablesThrowsException() throws Exception {
        SecurityRoleDto dto = createMockSecurityRoleDto();
        when(roleService.saveOrUpdateRoleSecurables(any(SecurityRoleDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateRoleSecurables(dto));
    }

    @Test
    void setRoleServiceTest() {
        RoleService newService = mock(RoleService.class);
        controller.setRoleService(newService);
        assertDoesNotThrow(() -> controller.setRoleService(newService));
    }

    @Test
    void getRolesListReturnsNull() throws Exception {
        when(roleService.getRolesList())
                .thenReturn(null);

        List<RoleDto> result = controller.getRolesList();

        assertNull(result);
    }

    @Test
    void getSecurableListReturnsNull() throws Exception {
        when(roleService.getSecurableList(anyInt()))
                .thenReturn(null);

        List<SecurableDto> result = controller.getSecurableList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateRoleSecurablesWithNullDto() throws Exception {
        when(roleService.saveOrUpdateRoleSecurables(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateRoleSecurables(null));
    }

    @Test
    void getRolesListThrowsNullPointerException() throws Exception {
        when(roleService.getRolesList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getRolesList());
    }

    @Test
    void getSecurableListWithNullSecurityRoleId() throws Exception {
        List<SecurableDto> mockList = createMockSecurableList();
        when(roleService.getSecurableList(null))
                .thenReturn(mockList);

        List<SecurableDto> result = controller.getSecurableList(null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    private List<RoleDto> createMockRoleList() {
        List<RoleDto> list = new ArrayList<>();
        RoleDto dto1 = new RoleDto();
        list.add(dto1);

        RoleDto dto2 = new RoleDto();
        list.add(dto2);

        return list;
    }

    private List<SecurableDto> createMockSecurableList() {
        List<SecurableDto> list = new ArrayList<>();
        SecurableDto dto1 = new SecurableDto();
        list.add(dto1);

        SecurableDto dto2 = new SecurableDto();
        list.add(dto2);

        return list;
    }

    private SecurityRoleDto createMockSecurityRoleDto() {
        SecurityRoleDto dto = new SecurityRoleDto();
        return dto;
    }
}
