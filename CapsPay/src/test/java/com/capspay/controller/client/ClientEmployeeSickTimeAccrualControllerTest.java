package com.capspay.controller.client;

import com.capspay.dto.client.ClientEmployeeSickTimeAccrualDto;
import com.capspay.service.client.ClientEmployeeSickTimeAccrualService;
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
class ClientEmployeeSickTimeAccrualControllerTest {

    @Mock
    private ClientEmployeeSickTimeAccrualService clientEmployeeSickTimeAccrualService;

    @InjectMocks
    private ClientEmployeeSickTimeAccrualController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientEmployeeSickTimeAccrualListSuccess() throws Exception {
        Integer clientId = 1;
        List<ClientEmployeeSickTimeAccrualDto> mockList = createMockClientEmployeeSickTimeAccrualList();
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenReturn(mockList);

        List<ClientEmployeeSickTimeAccrualDto> result = controller.getClientEmployeeSickTimeAccrualList(clientId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientEmployeeSickTimeAccrualService, times(1)).getClientEmployeeSickTimeAccrualList(clientId);
    }

    @Test
    void getClientEmployeeSickTimeAccrualListEmptyResult() throws Exception {
        Integer clientId = 1;
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenReturn(Collections.emptyList());

        List<ClientEmployeeSickTimeAccrualDto> result = controller.getClientEmployeeSickTimeAccrualList(clientId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientEmployeeSickTimeAccrualListThrowsException() throws Exception {
        Integer clientId = 1;
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientEmployeeSickTimeAccrualList(clientId));
    }

    @Test
    void saveOrUpdateClientEmployeeSickTimeAccrualSuccess() throws Exception {
        ClientEmployeeSickTimeAccrualDto dto = createMockClientEmployeeSickTimeAccrualDto();
        when(clientEmployeeSickTimeAccrualService.saveOrUpdateClientEmployeeSickTimeAccrual(any(ClientEmployeeSickTimeAccrualDto.class)))
                .thenReturn(dto);

        ClientEmployeeSickTimeAccrualDto result = controller.saveOrUpdateClientEmployeeSickTimeAccrual(dto);

        assertNotNull(result);
        verify(clientEmployeeSickTimeAccrualService, times(1)).saveOrUpdateClientEmployeeSickTimeAccrual(any(ClientEmployeeSickTimeAccrualDto.class));
    }

    @Test
    void saveOrUpdateClientEmployeeSickTimeAccrualThrowsException() throws Exception {
        ClientEmployeeSickTimeAccrualDto dto = createMockClientEmployeeSickTimeAccrualDto();
        when(clientEmployeeSickTimeAccrualService.saveOrUpdateClientEmployeeSickTimeAccrual(any(ClientEmployeeSickTimeAccrualDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientEmployeeSickTimeAccrual(dto));
    }

    @Test
    void setClientEmployeeSickTimeAccrualServiceTest() {
        ClientEmployeeSickTimeAccrualService newService = mock(ClientEmployeeSickTimeAccrualService.class);
        controller.setClientEmployeeSickTimeAccrualService(newService);
        assertDoesNotThrow(() -> controller.setClientEmployeeSickTimeAccrualService(newService));
    }

    @Test
    void getClientEmployeeSickTimeAccrualListWithNullClientId() throws Exception {
        List<ClientEmployeeSickTimeAccrualDto> mockList = createMockClientEmployeeSickTimeAccrualList();
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(null))
                .thenReturn(mockList);

        List<ClientEmployeeSickTimeAccrualDto> result = controller.getClientEmployeeSickTimeAccrualList(null);

        assertNotNull(result);
    }

    @Test
    void getClientEmployeeSickTimeAccrualListReturnsNull() throws Exception {
        Integer clientId = 1;
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenReturn(null);

        List<ClientEmployeeSickTimeAccrualDto> result = controller.getClientEmployeeSickTimeAccrualList(clientId);

        assertNull(result);
    }

    @Test
    void getClientEmployeeSickTimeAccrualListMultipleCalls() throws Exception {
        Integer clientId = 1;
        List<ClientEmployeeSickTimeAccrualDto> mockList = createMockClientEmployeeSickTimeAccrualList();
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenReturn(mockList);

        controller.getClientEmployeeSickTimeAccrualList(clientId);
        controller.getClientEmployeeSickTimeAccrualList(clientId);

        verify(clientEmployeeSickTimeAccrualService, times(2)).getClientEmployeeSickTimeAccrualList(clientId);
    }

    @Test
    void saveOrUpdateClientEmployeeSickTimeAccrualMultipleCalls() throws Exception {
        ClientEmployeeSickTimeAccrualDto dto = createMockClientEmployeeSickTimeAccrualDto();
        when(clientEmployeeSickTimeAccrualService.saveOrUpdateClientEmployeeSickTimeAccrual(any(ClientEmployeeSickTimeAccrualDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateClientEmployeeSickTimeAccrual(dto);
        controller.saveOrUpdateClientEmployeeSickTimeAccrual(dto);

        verify(clientEmployeeSickTimeAccrualService, times(2)).saveOrUpdateClientEmployeeSickTimeAccrual(any(ClientEmployeeSickTimeAccrualDto.class));
    }

    @Test
    void setClientEmployeeSickTimeAccrualServiceWithNull() {
        assertDoesNotThrow(() -> controller.setClientEmployeeSickTimeAccrualService(null));
    }

    @Test
    void getClientEmployeeSickTimeAccrualListThrowsNullPointerException() throws Exception {
        Integer clientId = 1;
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getClientEmployeeSickTimeAccrualList(clientId));
    }

    @Test
    void saveOrUpdateClientEmployeeSickTimeAccrualThrowsNullPointerException() throws Exception {
        ClientEmployeeSickTimeAccrualDto dto = createMockClientEmployeeSickTimeAccrualDto();
        when(clientEmployeeSickTimeAccrualService.saveOrUpdateClientEmployeeSickTimeAccrual(any(ClientEmployeeSickTimeAccrualDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientEmployeeSickTimeAccrual(dto));
    }

    @Test
    void getClientEmployeeSickTimeAccrualListWithSingleItem() throws Exception {
        Integer clientId = 1;
        List<ClientEmployeeSickTimeAccrualDto> singleList = new ArrayList<>();
        ClientEmployeeSickTimeAccrualDto dto = new ClientEmployeeSickTimeAccrualDto();
        singleList.add(dto);

        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenReturn(singleList);

        List<ClientEmployeeSickTimeAccrualDto> result = controller.getClientEmployeeSickTimeAccrualList(clientId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateClientEmployeeSickTimeAccrualReturnsNull() throws Exception {
        ClientEmployeeSickTimeAccrualDto dto = createMockClientEmployeeSickTimeAccrualDto();
        when(clientEmployeeSickTimeAccrualService.saveOrUpdateClientEmployeeSickTimeAccrual(any(ClientEmployeeSickTimeAccrualDto.class)))
                .thenReturn(null);

        ClientEmployeeSickTimeAccrualDto result = controller.saveOrUpdateClientEmployeeSickTimeAccrual(dto);

        assertNull(result);
    }

    @Test
    void getClientEmployeeSickTimeAccrualListServiceFailureOnSecondCall() throws Exception {
        Integer clientId = 1;
        List<ClientEmployeeSickTimeAccrualDto> mockList = createMockClientEmployeeSickTimeAccrualList();
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<ClientEmployeeSickTimeAccrualDto> result = controller.getClientEmployeeSickTimeAccrualList(clientId);
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getClientEmployeeSickTimeAccrualList(clientId));
    }

    @Test
    void saveOrUpdateClientEmployeeSickTimeAccrualWithNullDto() throws Exception {
        when(clientEmployeeSickTimeAccrualService.saveOrUpdateClientEmployeeSickTimeAccrual(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientEmployeeSickTimeAccrual(null));
    }

    @Test
    void getClientEmployeeSickTimeAccrualListThrowsIllegalArgumentException() throws Exception {
        Integer clientId = 1;
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getClientEmployeeSickTimeAccrualList(clientId));
    }

    @Test
    void getClientEmployeeSickTimeAccrualListWithZeroClientId() throws Exception {
        Integer clientId = 0;
        List<ClientEmployeeSickTimeAccrualDto> mockList = createMockClientEmployeeSickTimeAccrualList();
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenReturn(mockList);

        List<ClientEmployeeSickTimeAccrualDto> result = controller.getClientEmployeeSickTimeAccrualList(clientId);

        assertNotNull(result);
    }

    @Test
    void getClientEmployeeSickTimeAccrualListWithNegativeClientId() throws Exception {
        Integer clientId = -1;
        when(clientEmployeeSickTimeAccrualService.getClientEmployeeSickTimeAccrualList(clientId))
                .thenReturn(Collections.emptyList());

        List<ClientEmployeeSickTimeAccrualDto> result = controller.getClientEmployeeSickTimeAccrualList(clientId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    private List<ClientEmployeeSickTimeAccrualDto> createMockClientEmployeeSickTimeAccrualList() {
        List<ClientEmployeeSickTimeAccrualDto> list = new ArrayList<>();
        ClientEmployeeSickTimeAccrualDto dto1 = new ClientEmployeeSickTimeAccrualDto();
        list.add(dto1);

        ClientEmployeeSickTimeAccrualDto dto2 = new ClientEmployeeSickTimeAccrualDto();
        list.add(dto2);

        return list;
    }

    private ClientEmployeeSickTimeAccrualDto createMockClientEmployeeSickTimeAccrualDto() {
        ClientEmployeeSickTimeAccrualDto dto = new ClientEmployeeSickTimeAccrualDto();
        return dto;
    }
}
