package com.capspay.controller.client;

import com.capspay.dto.client.ClientExpenseCostCodeDto;
import com.capspay.service.client.ClientExpenseCostCodeService;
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
class ClientExpenseCostCodeControllerTest {

    @Mock
    private ClientExpenseCostCodeService clientExpenseCostCodeService;

    @InjectMocks
    private ClientExpenseCostCodeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientExpenseCostCodeListSuccess() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        List<ClientExpenseCostCodeDto> mockList = createMockClientExpenseCostCodeList();
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenReturn(mockList);

        List<ClientExpenseCostCodeDto> result = controller.getClientExpenseCostCodeList(clientId, contractId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientExpenseCostCodeService, times(1)).getClientExpenseCostCodeList(clientId, contractId);
    }

    @Test
    void getClientExpenseCostCodeListEmptyResult() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenReturn(Collections.emptyList());

        List<ClientExpenseCostCodeDto> result = controller.getClientExpenseCostCodeList(clientId, contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientExpenseCostCodeListThrowsException() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientExpenseCostCodeList(clientId, contractId));
    }

    @Test
    void saveOrUpdateClientExpenseCostCodeSuccess() throws Exception {
        ClientExpenseCostCodeDto dto = createMockClientExpenseCostCodeDto();
        when(clientExpenseCostCodeService.saveOrUpdateClientExpenseCostCodeDto(any(ClientExpenseCostCodeDto.class)))
                .thenReturn(dto);

        ClientExpenseCostCodeDto result = controller.saveOrUpdateClientExpenseCostCode(dto);

        assertNotNull(result);
        verify(clientExpenseCostCodeService, times(1)).saveOrUpdateClientExpenseCostCodeDto(any(ClientExpenseCostCodeDto.class));
    }

    @Test
    void saveOrUpdateClientExpenseCostCodeThrowsException() throws Exception {
        ClientExpenseCostCodeDto dto = createMockClientExpenseCostCodeDto();
        when(clientExpenseCostCodeService.saveOrUpdateClientExpenseCostCodeDto(any(ClientExpenseCostCodeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientExpenseCostCode(dto));
    }

    @Test
    void setClientExpenseCostCodeServiceTest() {
        ClientExpenseCostCodeService newService = mock(ClientExpenseCostCodeService.class);
        controller.setClientExpenseCostCodeService(newService);
        assertDoesNotThrow(() -> controller.setClientExpenseCostCodeService(newService));
    }

    @Test
    void getClientExpenseCostCodeListWithNullClientId() throws Exception {
        Integer contractId = 1;
        List<ClientExpenseCostCodeDto> mockList = createMockClientExpenseCostCodeList();
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(null, contractId))
                .thenReturn(mockList);

        List<ClientExpenseCostCodeDto> result = controller.getClientExpenseCostCodeList(null, contractId);

        assertNotNull(result);
    }

    @Test
    void getClientExpenseCostCodeListWithNullContractId() throws Exception {
        Integer clientId = 1;
        List<ClientExpenseCostCodeDto> mockList = createMockClientExpenseCostCodeList();
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, null))
                .thenReturn(mockList);

        List<ClientExpenseCostCodeDto> result = controller.getClientExpenseCostCodeList(clientId, null);

        assertNotNull(result);
    }

    @Test
    void getClientExpenseCostCodeListReturnsNull() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenReturn(null);

        List<ClientExpenseCostCodeDto> result = controller.getClientExpenseCostCodeList(clientId, contractId);

        assertNull(result);
    }

    @Test
    void getClientExpenseCostCodeListMultipleCalls() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        List<ClientExpenseCostCodeDto> mockList = createMockClientExpenseCostCodeList();
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenReturn(mockList);

        controller.getClientExpenseCostCodeList(clientId, contractId);
        controller.getClientExpenseCostCodeList(clientId, contractId);

        verify(clientExpenseCostCodeService, times(2)).getClientExpenseCostCodeList(clientId, contractId);
    }

    @Test
    void saveOrUpdateClientExpenseCostCodeMultipleCalls() throws Exception {
        ClientExpenseCostCodeDto dto = createMockClientExpenseCostCodeDto();
        when(clientExpenseCostCodeService.saveOrUpdateClientExpenseCostCodeDto(any(ClientExpenseCostCodeDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateClientExpenseCostCode(dto);
        controller.saveOrUpdateClientExpenseCostCode(dto);

        verify(clientExpenseCostCodeService, times(2)).saveOrUpdateClientExpenseCostCodeDto(any(ClientExpenseCostCodeDto.class));
    }

    @Test
    void setClientExpenseCostCodeServiceWithNull() {
        assertDoesNotThrow(() -> controller.setClientExpenseCostCodeService(null));
    }

    @Test
    void getClientExpenseCostCodeListThrowsNullPointerException() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getClientExpenseCostCodeList(clientId, contractId));
    }

    @Test
    void saveOrUpdateClientExpenseCostCodeThrowsNullPointerException() throws Exception {
        ClientExpenseCostCodeDto dto = createMockClientExpenseCostCodeDto();
        when(clientExpenseCostCodeService.saveOrUpdateClientExpenseCostCodeDto(any(ClientExpenseCostCodeDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientExpenseCostCode(dto));
    }

    @Test
    void getClientExpenseCostCodeListWithSingleItem() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        List<ClientExpenseCostCodeDto> singleList = new ArrayList<>();
        ClientExpenseCostCodeDto dto = new ClientExpenseCostCodeDto();
        singleList.add(dto);

        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenReturn(singleList);

        List<ClientExpenseCostCodeDto> result = controller.getClientExpenseCostCodeList(clientId, contractId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateClientExpenseCostCodeReturnsNull() throws Exception {
        ClientExpenseCostCodeDto dto = createMockClientExpenseCostCodeDto();
        when(clientExpenseCostCodeService.saveOrUpdateClientExpenseCostCodeDto(any(ClientExpenseCostCodeDto.class)))
                .thenReturn(null);

        ClientExpenseCostCodeDto result = controller.saveOrUpdateClientExpenseCostCode(dto);

        assertNull(result);
    }

    @Test
    void getClientExpenseCostCodeListWithZeroIds() throws Exception {
        Integer clientId = 0;
        Integer contractId = 0;
        List<ClientExpenseCostCodeDto> mockList = createMockClientExpenseCostCodeList();
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenReturn(mockList);

        List<ClientExpenseCostCodeDto> result = controller.getClientExpenseCostCodeList(clientId, contractId);

        assertNotNull(result);
    }

    @Test
    void getClientExpenseCostCodeListWithNegativeIds() throws Exception {
        Integer clientId = -1;
        Integer contractId = -1;
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenReturn(Collections.emptyList());

        List<ClientExpenseCostCodeDto> result = controller.getClientExpenseCostCodeList(clientId, contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateClientExpenseCostCodeWithNullDto() throws Exception {
        when(clientExpenseCostCodeService.saveOrUpdateClientExpenseCostCodeDto(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientExpenseCostCode(null));
    }

    @Test
    void getClientExpenseCostCodeListThrowsIllegalArgumentException() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientExpenseCostCodeService.getClientExpenseCostCodeList(clientId, contractId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getClientExpenseCostCodeList(clientId, contractId));
    }

    private List<ClientExpenseCostCodeDto> createMockClientExpenseCostCodeList() {
        List<ClientExpenseCostCodeDto> list = new ArrayList<>();
        ClientExpenseCostCodeDto dto1 = new ClientExpenseCostCodeDto();
        list.add(dto1);

        ClientExpenseCostCodeDto dto2 = new ClientExpenseCostCodeDto();
        list.add(dto2);

        return list;
    }

    private ClientExpenseCostCodeDto createMockClientExpenseCostCodeDto() {
        ClientExpenseCostCodeDto dto = new ClientExpenseCostCodeDto();
        return dto;
    }
}
