package com.capspay.controller.reports;

import com.capspay.dto.reports.ReportManagerDto;
import com.capspay.dto.security.UserDto;
import com.capspay.service.reports.ReportManagerService;
import com.capspay.utils.ApplicationConstants;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ReportManagerControllerTest {

    @Mock
    private ReportManagerService reportManagerService;

    @Mock
    private HttpServletRequest request;

    @Mock
    private HttpSession session;

    @InjectMocks
    private ReportManagerController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getReportManagerListSuccess() throws Exception {
        UserDto userDto = new UserDto();
        userDto.setSecurityUserId(1);
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(userDto);

        List<ReportManagerDto> mockList = createMockReportManagerList();
        when(reportManagerService.getReportManagerList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<ReportManagerDto> result = controller.getReportManagerList(1, "daily", "search", 1, "type", 1, request);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(reportManagerService, times(1)).getReportManagerList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyInt());
    }

    @Test
    void getReportManagerListUserIdMismatch() throws Exception {
        UserDto userDto = new UserDto();
        userDto.setSecurityUserId(1);
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(userDto);

        List<ReportManagerDto> result = controller.getReportManagerList(2, "daily", "search", 1, "type", 1, request);

        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(reportManagerService, never()).getReportManagerList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyInt());
    }

    @Test
    void getReportManagerListEmptyResult() throws Exception {
        UserDto userDto = new UserDto();
        userDto.setSecurityUserId(1);
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(userDto);
        when(reportManagerService.getReportManagerList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ReportManagerDto> result = controller.getReportManagerList(1, "daily", "search", 1, "type", 1, request);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getReportManagerListThrowsException() throws Exception {
        UserDto userDto = new UserDto();
        userDto.setSecurityUserId(1);
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(userDto);
        when(reportManagerService.getReportManagerList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getReportManagerList(1, "daily", "search", 1, "type", 1, request));
    }

    @Test
    void getReportManagerListWithNullParameters() throws Exception {
        UserDto userDto = new UserDto();
        userDto.setSecurityUserId(1);
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(userDto);

        List<ReportManagerDto> mockList = createMockReportManagerList();
        when(reportManagerService.getReportManagerList(anyInt(), isNull(), isNull(), anyInt(), isNull(), anyInt()))
                .thenReturn(mockList);

        List<ReportManagerDto> result = controller.getReportManagerList(1, null, null, 1, null, 1, request);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getReportManagerListReturnsNull() throws Exception {
        UserDto userDto = new UserDto();
        userDto.setSecurityUserId(1);
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(userDto);
        when(reportManagerService.getReportManagerList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyInt()))
                .thenReturn(null);

        List<ReportManagerDto> result = controller.getReportManagerList(1, "daily", "search", 1, "type", 1, request);

        assertNull(result);
    }

    @Test
    void getReportManagerListNullPointerException() throws Exception {
        UserDto userDto = new UserDto();
        userDto.setSecurityUserId(1);
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute(ApplicationConstants.USER_INFO)).thenReturn(userDto);
        when(reportManagerService.getReportManagerList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyInt()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getReportManagerList(1, "daily", "search", 1, "type", 1, request));
    }

    private List<ReportManagerDto> createMockReportManagerList() {
        List<ReportManagerDto> list = new ArrayList<>();
        ReportManagerDto dto1 = new ReportManagerDto();
        list.add(dto1);

        ReportManagerDto dto2 = new ReportManagerDto();
        list.add(dto2);

        return list;
    }
}
