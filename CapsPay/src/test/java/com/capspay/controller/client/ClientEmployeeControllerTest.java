package com.capspay.controller.client;

import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.EorClientEmployeeDto;
import com.capspay.service.client.ClientEmployeeService;
import com.capspay.utils.ResponseList;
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
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ClientEmployeeControllerTest {

    @Mock
    private ClientEmployeeService clientEmployeeService;

    @Mock
    private PayrollModificationsNotifierDao payrollModificationsNotifierDao;

    @InjectMocks
    private ClientEmployeeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientEmployeeListSuccess() throws Exception {
        List<ClientEmployeeDto> mockList = createMockClientEmployeeList();
        when(clientEmployeeService.getClientEmployeeList(anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(clientEmployeeService.getTotalClientEmployees(anyInt(), anyString(), anyString()))
                .thenReturn(100);

        ResponseList<List<ClientEmployeeDto>> result = controller.getClientEmployeeList(1, "Smith", 0, 0, 10, "lastName", "asc", "");

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        assertTrue(result.getSuccess());
        assertEquals(100, result.getTotal());
        verify(clientEmployeeService, times(1)).getClientEmployeeList(anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString());
        verify(clientEmployeeService, times(1)).getTotalClientEmployees(anyInt(), anyString(), anyString());
    }

    @Test
    void getClientEmployeeListEmptyResult() throws Exception {
        when(clientEmployeeService.getClientEmployeeList(anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(Collections.emptyList());
        when(clientEmployeeService.getTotalClientEmployees(anyInt(), anyString(), anyString()))
                .thenReturn(0);

        ResponseList<List<ClientEmployeeDto>> result = controller.getClientEmployeeList(999, "NoName", 0, 0, 10, "lastName", "asc", "");

        assertNotNull(result);
        assertTrue(result.getData().isEmpty());
        assertEquals(0, result.getTotal());
    }

    @Test
    void saveOrUpdateClientEmployeeAddSuccess() throws Exception {
        ClientEmployeeDto mockDto = new ClientEmployeeDto();
        mockDto.setClientEmployeeId(1);
        mockDto.setDeleted(0);
        when(clientEmployeeService.saveOrUpdateClientEmployee(any(ClientEmployeeDto.class)))
                .thenReturn(mockDto);

        ClientEmployeeDto result = controller.saveOrUpdateClientEmployee(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getClientEmployeeId());
        verify(clientEmployeeService, times(1)).saveOrUpdateClientEmployee(any(ClientEmployeeDto.class));
    }

    @Test
    void saveOrUpdateClientEmployeeUpdateSuccess() throws Exception {
        ClientEmployeeDto mockDto = new ClientEmployeeDto();
        mockDto.setClientEmployeeId(1);
        mockDto.setDeleted(0);
        mockDto.setUpdateCount(1);
        when(clientEmployeeService.saveOrUpdateClientEmployee(any(ClientEmployeeDto.class)))
                .thenReturn(mockDto);

        ClientEmployeeDto result = controller.saveOrUpdateClientEmployee(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getClientEmployeeId());
    }

    @Test
    void saveOrUpdateClientEmployeeDeleteSuccess() throws Exception {
        ClientEmployeeDto mockDto = new ClientEmployeeDto();
        mockDto.setClientEmployeeId(1);
        mockDto.setDeleted(1);
        when(clientEmployeeService.saveOrUpdateClientEmployee(any(ClientEmployeeDto.class)))
                .thenReturn(mockDto);

        ClientEmployeeDto result = controller.saveOrUpdateClientEmployee(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getDeleted());
    }

    @Test
    void getClientEmployeeSearchListSuccess() throws Exception {
        List<EorClientEmployeeDto> mockList = createMockEorClientEmployeeList();
        when(clientEmployeeService.getClientEmployeeSearchList(anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<EorClientEmployeeDto> result = controller.getClientEmployeeSearchList(1, 1, "Smith", "John", "123456789", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientEmployeeService, times(1)).getClientEmployeeSearchList(anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt());
    }

    @Test
    void getClientEmployeeSearchListEmptyResult() throws Exception {
        when(clientEmployeeService.getClientEmployeeSearchList(anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<EorClientEmployeeDto> result = controller.getClientEmployeeSearchList(999, 999, "NoName", "NoFirst", "000", 999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientEmployeeSearchListThrowsException() throws Exception {
        when(clientEmployeeService.getClientEmployeeSearchList(anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientEmployeeSearchList(1, 1, "Smith", "John", "123", 1));
    }

    @Test
    void setClientEmployeeServiceTest() {
        ClientEmployeeService newService = mock(ClientEmployeeService.class);
        assertDoesNotThrow(() -> controller.setClientEmployeeService(newService));
    }

    private List<ClientEmployeeDto> createMockClientEmployeeList() {
        List<ClientEmployeeDto> list = new ArrayList<>();
        ClientEmployeeDto dto1 = new ClientEmployeeDto();
        dto1.setClientEmployeeId(1);
        list.add(dto1);

        ClientEmployeeDto dto2 = new ClientEmployeeDto();
        dto2.setClientEmployeeId(2);
        list.add(dto2);

        return list;
    }

    private List<EorClientEmployeeDto> createMockEorClientEmployeeList() {
        List<EorClientEmployeeDto> list = new ArrayList<>();
        list.add(new EorClientEmployeeDto());
        list.add(new EorClientEmployeeDto());
        return list;
    }
}
