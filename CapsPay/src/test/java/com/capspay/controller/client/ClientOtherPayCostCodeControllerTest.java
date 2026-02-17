package com.capspay.controller.client;

import com.capspay.dto.client.ClientOtherPayCostCodeDto;
import com.capspay.service.client.ClientOtherPayCostCodeService;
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
class ClientOtherPayCostCodeControllerTest {

    @Mock
    private ClientOtherPayCostCodeService clientOtherPayCostCodeService;

    @InjectMocks
    private ClientOtherPayCostCodeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientOtherPayCostCodeListSuccess() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        List<ClientOtherPayCostCodeDto> mockList = createMockClientOtherPayCostCodeList();
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenReturn(mockList);

        List<ClientOtherPayCostCodeDto> result = controller.getClientOtherPayCostCodeList(clientId, contractId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientOtherPayCostCodeService, times(1)).getClientOtherPayCostCodeList(clientId, contractId);
    }

    @Test
    void getClientOtherPayCostCodeListEmptyResult() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenReturn(Collections.emptyList());

        List<ClientOtherPayCostCodeDto> result = controller.getClientOtherPayCostCodeList(clientId, contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientOtherPayCostCodeListThrowsException() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientOtherPayCostCodeList(clientId, contractId));
    }

    @Test
    void saveOrUpdateClientOtherPayCostCodeSuccess() throws Exception {
        ClientOtherPayCostCodeDto dto = createMockClientOtherPayCostCodeDto();
        when(clientOtherPayCostCodeService.saveOrUpdateClientExpenseCostCode(any(ClientOtherPayCostCodeDto.class)))
                .thenReturn(dto);

        ClientOtherPayCostCodeDto result = controller.saveOrUpdateClientOtherPayCostCode(dto);

        assertNotNull(result);
        verify(clientOtherPayCostCodeService, times(1)).saveOrUpdateClientExpenseCostCode(any(ClientOtherPayCostCodeDto.class));
    }

    @Test
    void saveOrUpdateClientOtherPayCostCodeThrowsException() throws Exception {
        ClientOtherPayCostCodeDto dto = createMockClientOtherPayCostCodeDto();
        when(clientOtherPayCostCodeService.saveOrUpdateClientExpenseCostCode(any(ClientOtherPayCostCodeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientOtherPayCostCode(dto));
    }

    @Test
    void setClientOtherPayCostCodeServiceTest() {
        ClientOtherPayCostCodeService newService = mock(ClientOtherPayCostCodeService.class);
        controller.setClientOtherPayCostCodeService(newService);
        assertDoesNotThrow(() -> controller.setClientOtherPayCostCodeService(newService));
    }

    @Test
    void getClientOtherPayCostCodeListWithNullClientId() throws Exception {
        Integer contractId = 1;
        List<ClientOtherPayCostCodeDto> mockList = createMockClientOtherPayCostCodeList();
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(null, contractId))
                .thenReturn(mockList);

        List<ClientOtherPayCostCodeDto> result = controller.getClientOtherPayCostCodeList(null, contractId);

        assertNotNull(result);
    }

    @Test
    void getClientOtherPayCostCodeListWithNullContractId() throws Exception {
        Integer clientId = 1;
        List<ClientOtherPayCostCodeDto> mockList = createMockClientOtherPayCostCodeList();
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, null))
                .thenReturn(mockList);

        List<ClientOtherPayCostCodeDto> result = controller.getClientOtherPayCostCodeList(clientId, null);

        assertNotNull(result);
    }

    @Test
    void getClientOtherPayCostCodeListReturnsNull() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenReturn(null);

        List<ClientOtherPayCostCodeDto> result = controller.getClientOtherPayCostCodeList(clientId, contractId);

        assertNull(result);
    }

    @Test
    void getClientOtherPayCostCodeListMultipleCalls() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        List<ClientOtherPayCostCodeDto> mockList = createMockClientOtherPayCostCodeList();
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenReturn(mockList);

        controller.getClientOtherPayCostCodeList(clientId, contractId);
        controller.getClientOtherPayCostCodeList(clientId, contractId);

        verify(clientOtherPayCostCodeService, times(2)).getClientOtherPayCostCodeList(clientId, contractId);
    }

    @Test
    void saveOrUpdateClientOtherPayCostCodeMultipleCalls() throws Exception {
        ClientOtherPayCostCodeDto dto = createMockClientOtherPayCostCodeDto();
        when(clientOtherPayCostCodeService.saveOrUpdateClientExpenseCostCode(any(ClientOtherPayCostCodeDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateClientOtherPayCostCode(dto);
        controller.saveOrUpdateClientOtherPayCostCode(dto);

        verify(clientOtherPayCostCodeService, times(2)).saveOrUpdateClientExpenseCostCode(any(ClientOtherPayCostCodeDto.class));
    }

    @Test
    void setClientOtherPayCostCodeServiceWithNull() {
        assertDoesNotThrow(() -> controller.setClientOtherPayCostCodeService(null));
    }

    @Test
    void getClientOtherPayCostCodeListThrowsNullPointerException() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getClientOtherPayCostCodeList(clientId, contractId));
    }

    @Test
    void saveOrUpdateClientOtherPayCostCodeThrowsNullPointerException() throws Exception {
        ClientOtherPayCostCodeDto dto = createMockClientOtherPayCostCodeDto();
        when(clientOtherPayCostCodeService.saveOrUpdateClientExpenseCostCode(any(ClientOtherPayCostCodeDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientOtherPayCostCode(dto));
    }

    @Test
    void getClientOtherPayCostCodeListWithSingleItem() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        List<ClientOtherPayCostCodeDto> singleList = new ArrayList<>();
        ClientOtherPayCostCodeDto dto = new ClientOtherPayCostCodeDto();
        singleList.add(dto);

        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenReturn(singleList);

        List<ClientOtherPayCostCodeDto> result = controller.getClientOtherPayCostCodeList(clientId, contractId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateClientOtherPayCostCodeReturnsNull() throws Exception {
        ClientOtherPayCostCodeDto dto = createMockClientOtherPayCostCodeDto();
        when(clientOtherPayCostCodeService.saveOrUpdateClientExpenseCostCode(any(ClientOtherPayCostCodeDto.class)))
                .thenReturn(null);

        ClientOtherPayCostCodeDto result = controller.saveOrUpdateClientOtherPayCostCode(dto);

        assertNull(result);
    }

    @Test
    void getClientOtherPayCostCodeListWithZeroIds() throws Exception {
        Integer clientId = 0;
        Integer contractId = 0;
        List<ClientOtherPayCostCodeDto> mockList = createMockClientOtherPayCostCodeList();
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenReturn(mockList);

        List<ClientOtherPayCostCodeDto> result = controller.getClientOtherPayCostCodeList(clientId, contractId);

        assertNotNull(result);
    }

    @Test
    void getClientOtherPayCostCodeListWithNegativeIds() throws Exception {
        Integer clientId = -1;
        Integer contractId = -1;
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenReturn(Collections.emptyList());

        List<ClientOtherPayCostCodeDto> result = controller.getClientOtherPayCostCodeList(clientId, contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateClientOtherPayCostCodeWithNullDto() throws Exception {
        when(clientOtherPayCostCodeService.saveOrUpdateClientExpenseCostCode(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientOtherPayCostCode(null));
    }

    @Test
    void getClientOtherPayCostCodeListThrowsIllegalArgumentException() throws Exception {
        Integer clientId = 1;
        Integer contractId = 1;
        when(clientOtherPayCostCodeService.getClientOtherPayCostCodeList(clientId, contractId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getClientOtherPayCostCodeList(clientId, contractId));
    }

    private List<ClientOtherPayCostCodeDto> createMockClientOtherPayCostCodeList() {
        List<ClientOtherPayCostCodeDto> list = new ArrayList<>();
        ClientOtherPayCostCodeDto dto1 = new ClientOtherPayCostCodeDto();
        list.add(dto1);

        ClientOtherPayCostCodeDto dto2 = new ClientOtherPayCostCodeDto();
        list.add(dto2);

        return list;
    }

    private ClientOtherPayCostCodeDto createMockClientOtherPayCostCodeDto() {
        ClientOtherPayCostCodeDto dto = new ClientOtherPayCostCodeDto();
        return dto;
    }
}
