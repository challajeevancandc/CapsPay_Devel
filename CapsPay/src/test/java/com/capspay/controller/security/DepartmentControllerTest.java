package com.capspay.controller.security;

import com.capspay.dto.combo.SupervisorComboDto;
import com.capspay.dto.combo.TitleComboDto;
import com.capspay.dto.combo.UserNameComboDto;
import com.capspay.dto.security.DepartmentDto;
import com.capspay.service.security.DepartmentService;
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
class DepartmentControllerTest {

    @Mock
    private DepartmentService departmentService;

    @InjectMocks
    private DepartmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getDepartmentListSuccess() throws Exception {
        List<DepartmentDto> mockList = createMockDepartmentList();
        when(departmentService.getDepartmentList())
                .thenReturn(mockList);

        List<DepartmentDto> result = controller.getDepartmentList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(departmentService, times(1)).getDepartmentList();
    }

    @Test
    void getDepartmentListEmptyResult() throws Exception {
        when(departmentService.getDepartmentList())
                .thenReturn(Collections.emptyList());

        List<DepartmentDto> result = controller.getDepartmentList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getDepartmentListThrowsException() throws Exception {
        when(departmentService.getDepartmentList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getDepartmentList());
    }

    @Test
    void saveOrUpdateDepartmentSuccess() throws Exception {
        DepartmentDto dto = createMockDepartmentDto();
        when(departmentService.saveOrUpdateDepartment(any(DepartmentDto.class)))
                .thenReturn(dto);

        DepartmentDto result = controller.saveOrUpdateDepartment(dto);

        assertNotNull(result);
        verify(departmentService, times(1)).saveOrUpdateDepartment(any(DepartmentDto.class));
    }

    @Test
    void saveOrUpdateDepartmentThrowsException() throws Exception {
        DepartmentDto dto = createMockDepartmentDto();
        when(departmentService.saveOrUpdateDepartment(any(DepartmentDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateDepartment(dto));
    }

    @Test
    void getUserNameListSuccess() throws Exception {
        List<UserNameComboDto> mockList = createMockUserNameList();
        when(departmentService.getUserNameList())
                .thenReturn(mockList);

        List<UserNameComboDto> result = controller.getUserNameList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(departmentService, times(1)).getUserNameList();
    }

    @Test
    void getUserNameListEmptyResult() throws Exception {
        when(departmentService.getUserNameList())
                .thenReturn(Collections.emptyList());

        List<UserNameComboDto> result = controller.getUserNameList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUserNameListThrowsException() throws Exception {
        when(departmentService.getUserNameList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getUserNameList());
    }

    @Test
    void getSupervisorListSuccess() throws Exception {
        List<SupervisorComboDto> mockList = createMockSupervisorList();
        when(departmentService.getSupervisorList(anyInt()))
                .thenReturn(mockList);

        List<SupervisorComboDto> result = controller.getSupervisorList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(departmentService, times(1)).getSupervisorList(anyInt());
    }

    @Test
    void getSupervisorListEmptyResult() throws Exception {
        when(departmentService.getSupervisorList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<SupervisorComboDto> result = controller.getSupervisorList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSupervisorListThrowsException() throws Exception {
        when(departmentService.getSupervisorList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getSupervisorList(1));
    }

    @Test
    void getTitleListSuccess() throws Exception {
        List<TitleComboDto> mockList = createMockTitleList();
        when(departmentService.getTitleList())
                .thenReturn(mockList);

        List<TitleComboDto> result = controller.getTitleList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(departmentService, times(1)).getTitleList();
    }

    @Test
    void getTitleListEmptyResult() throws Exception {
        when(departmentService.getTitleList())
                .thenReturn(Collections.emptyList());

        List<TitleComboDto> result = controller.getTitleList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTitleListThrowsException() throws Exception {
        when(departmentService.getTitleList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTitleList());
    }

    @Test
    void setDepartmentServiceTest() {
        DepartmentService newService = mock(DepartmentService.class);
        controller.setDepartmentService(newService);
        assertDoesNotThrow(() -> controller.setDepartmentService(newService));
    }

    @Test
    void getDepartmentListReturnsNull() throws Exception {
        when(departmentService.getDepartmentList())
                .thenReturn(null);

        List<DepartmentDto> result = controller.getDepartmentList();

        assertNull(result);
    }

    @Test
    void saveOrUpdateDepartmentWithNullDto() throws Exception {
        when(departmentService.saveOrUpdateDepartment(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateDepartment(null));
    }

    private List<DepartmentDto> createMockDepartmentList() {
        List<DepartmentDto> list = new ArrayList<>();
        DepartmentDto dto1 = new DepartmentDto();
        list.add(dto1);

        DepartmentDto dto2 = new DepartmentDto();
        list.add(dto2);

        return list;
    }

    private List<UserNameComboDto> createMockUserNameList() {
        List<UserNameComboDto> list = new ArrayList<>();
        UserNameComboDto dto1 = new UserNameComboDto();
        list.add(dto1);

        UserNameComboDto dto2 = new UserNameComboDto();
        list.add(dto2);

        return list;
    }

    private List<SupervisorComboDto> createMockSupervisorList() {
        List<SupervisorComboDto> list = new ArrayList<>();
        SupervisorComboDto dto1 = new SupervisorComboDto();
        list.add(dto1);

        SupervisorComboDto dto2 = new SupervisorComboDto();
        list.add(dto2);

        return list;
    }

    private List<TitleComboDto> createMockTitleList() {
        List<TitleComboDto> list = new ArrayList<>();
        TitleComboDto dto1 = new TitleComboDto();
        list.add(dto1);

        TitleComboDto dto2 = new TitleComboDto();
        list.add(dto2);

        return list;
    }

    private DepartmentDto createMockDepartmentDto() {
        DepartmentDto dto = new DepartmentDto();
        return dto;
    }
}
