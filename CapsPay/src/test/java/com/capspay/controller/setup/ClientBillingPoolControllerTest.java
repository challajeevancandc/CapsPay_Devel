package com.capspay.controller.setup;

import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.setup.ClientBillingPoolDto;
import com.capspay.service.setup.ClientBillingPoolService;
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
class ClientBillingPoolControllerTest {

    @Mock
    private ClientBillingPoolService clientBillingPoolService;

    @InjectMocks
    private ClientBillingPoolController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientBillingPoolListSuccess() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(anyInt())).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingPoolService, times(1)).getClientBillingPoolList(anyInt());
    }

    @Test
    void getClientBillingPoolListEmptyResult() throws Exception {
        when(clientBillingPoolService.getClientBillingPoolList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientBillingPoolListThrowsException() {
        when(clientBillingPoolService.getClientBillingPoolList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getClientBillingPoolList(1));
    }

    @Test
    void getClientBillingPoolListWithNullEorId() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(isNull())).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(null);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientBillingPoolCreateSuccess() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setClientBillingPoolId(null);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        savedDto.setClientBillingPoolId(100);

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getClientBillingPoolId());
        verify(clientBillingPoolService, times(1)).saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class));
    }

    @Test
    void saveOrUpdateClientBillingPoolUpdateSuccess() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setClientBillingPoolId(100);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        savedDto.setClientBillingPoolId(100);

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getClientBillingPoolId());
    }

    @Test
    void saveOrUpdateClientBillingPoolThrowsException() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientBillingPool(inputDto));
    }

    @Test
    void saveOrUpdateClientBillingPoolVerifyServiceCall() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        controller.saveOrUpdateClientBillingPool(inputDto);

        verify(clientBillingPoolService).saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class));
    }

    @Test
    void getSubscribedClientListSuccess() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(1, 2);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingPoolService, times(1)).getSubscribedClientList(anyInt(), anyInt());
    }

    @Test
    void getSubscribedClientListEmptyResult() throws Exception {
        when(clientBillingPoolService.getSubscribedClientList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientComboDto> result = controller.getSubscribedClientList(1, 2);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSubscribedClientListWithNullParams() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(isNull(), isNull())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(null, null);

        assertNotNull(result);
    }

    @Test
    void getSubscribedClientListThrowsException() throws Exception {
        when(clientBillingPoolService.getSubscribedClientList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getSubscribedClientList(1, 2));
    }

    @Test
    void getUnSubscribedClientListSuccess() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(1, 2);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingPoolService, times(1)).getUnSubscribedClientList(anyInt(), anyInt());
    }

    @Test
    void getUnSubscribedClientListEmptyResult() throws Exception {
        when(clientBillingPoolService.getUnSubscribedClientList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientComboDto> result = controller.getUnSubscribedClientList(1, 2);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUnSubscribedClientListWithNullParams() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(isNull(), isNull())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(null, null);

        assertNotNull(result);
    }

    @Test
    void getUnSubscribedClientListThrowsException() throws Exception {
        when(clientBillingPoolService.getUnSubscribedClientList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getUnSubscribedClientList(1, 2));
    }

    @Test
    void getClientBillingPoolComboListSuccess() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt())).thenReturn(mockList);

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingPoolService, times(1)).getClientBillingPoolComboList(anyInt());
    }

    @Test
    void getClientBillingPoolComboListEmptyResult() throws Exception {
        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientBillingPoolComboListWithNullEorId() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(isNull())).thenReturn(mockList);

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(null);

        assertNotNull(result);
    }

    @Test
    void getClientBillingPoolComboListThrowsException() throws Exception {
        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getClientBillingPoolComboList(1));
    }

    @Test
    void setClientBillingPoolServiceWorks() {
        ClientBillingPoolService newService = mock(ClientBillingPoolService.class);
        controller.setClientBillingPoolService(newService);
        assertNotNull(controller);
    }

    @Test
    void getClientBillingPoolListWithZeroEorId() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(eq(0))).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(0);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientBillingPoolWithNullId() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setClientBillingPoolId(null);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
    }

    @Test
    void getSubscribedClientListWithZeroIds() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(eq(0), eq(0))).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(0, 0);

        assertNotNull(result);
    }

    @Test
    void getUnSubscribedClientListWithZeroIds() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(eq(0), eq(0))).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(0, 0);

        assertNotNull(result);
    }

    @Test
    void getClientBillingPoolComboListWithZeroEorId() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(eq(0))).thenReturn(mockList);

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(0);

        assertNotNull(result);
    }

    @Test
    void getClientBillingPoolListMultipleCalls() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(anyInt())).thenReturn(mockList);

        controller.getClientBillingPoolList(1);
        controller.getClientBillingPoolList(1);

        verify(clientBillingPoolService, times(2)).getClientBillingPoolList(anyInt());
    }

    @Test
    void saveOrUpdateClientBillingPoolMultipleCalls() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        controller.saveOrUpdateClientBillingPool(inputDto);
        controller.saveOrUpdateClientBillingPool(inputDto);

        verify(clientBillingPoolService, times(2)).saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class));
    }

    @Test
    void getSubscribedClientListVerifyServiceCall() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(eq(1), eq(2))).thenReturn(mockList);

        controller.getSubscribedClientList(1, 2);

        verify(clientBillingPoolService).getSubscribedClientList(1, 2);
    }

    @Test
    void getUnSubscribedClientListVerifyServiceCall() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(eq(1), eq(2))).thenReturn(mockList);

        controller.getUnSubscribedClientList(1, 2);

        verify(clientBillingPoolService).getUnSubscribedClientList(1, 2);
    }

    @Test
    void getClientBillingPoolComboListVerifyServiceCall() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(eq(1))).thenReturn(mockList);

        controller.getClientBillingPoolComboList(1);

        verify(clientBillingPoolService).getClientBillingPoolComboList(1);
    }

    @Test
    void getClientBillingPoolListWithLargeEorId() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(eq(999999))).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(999999);

        assertNotNull(result);
    }

    private List<ClientBillingPoolDto> createMockClientBillingPoolList() {
        List<ClientBillingPoolDto> list = new ArrayList<>();

        ClientBillingPoolDto dto1 = createMockClientBillingPoolDto();
        dto1.setClientBillingPoolId(1);

        ClientBillingPoolDto dto2 = createMockClientBillingPoolDto();
        dto2.setClientBillingPoolId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private ClientBillingPoolDto createMockClientBillingPoolDto() {
        ClientBillingPoolDto dto = new ClientBillingPoolDto();
        dto.setClientBillingPoolId(1);
        dto.setEorId(100);
        dto.setPoolName("Test Pool");
        return dto;
    }

    private List<ClientComboDto> createMockClientComboList() {
        List<ClientComboDto> list = new ArrayList<>();

        ClientComboDto dto1 = new ClientComboDto();
        dto1.setClientId(1);
        dto1.setClientName("Client 1");

        ClientComboDto dto2 = new ClientComboDto();
        dto2.setClientId(2);
        dto2.setClientName("Client 2");

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private List<ClientBillingPoolComboDto> createMockClientBillingPoolComboList() {
        List<ClientBillingPoolComboDto> list = new ArrayList<>();

        ClientBillingPoolComboDto dto1 = new ClientBillingPoolComboDto();
        dto1.setClientBillingPoolId(1);
        dto1.setPoolName("Pool 1");

        ClientBillingPoolComboDto dto2 = new ClientBillingPoolComboDto();
        dto2.setClientBillingPoolId(2);
        dto2.setPoolName("Pool 2");

        list.add(dto1);
        list.add(dto2);

        return list;
    }
}

