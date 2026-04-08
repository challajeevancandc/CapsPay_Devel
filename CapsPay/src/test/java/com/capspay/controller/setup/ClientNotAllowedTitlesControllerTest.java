package com.capspay.controller.setup;

import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ClientNotAllowedTitlesDto;
import com.capspay.service.setup.ClientNotAllowedTitlesService;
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
class ClientNotAllowedTitlesControllerTest {

    @Mock
    private ClientNotAllowedTitlesService clientNotAllowedTitlesService;

    @InjectMocks
    private ClientNotAllowedTitlesController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientNotAllowedTitlesListSuccess() throws Exception {
        List<ClientNotAllowedTitlesDto> mockList = createMockClientNotAllowedTitlesList();
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getClientNotAllowedTitlesList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(mockList);

        List<ClientNotAllowedTitlesDto> result = controller.getClientNotAllowedTitlesList(inputDto);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientNotAllowedTitlesService, times(1)).getClientNotAllowedTitlesList(any(ClientNotAllowedTitlesDto.class));
    }

    @Test
    void getClientNotAllowedTitlesListEmptyResult() throws Exception {
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getClientNotAllowedTitlesList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(Collections.emptyList());

        List<ClientNotAllowedTitlesDto> result = controller.getClientNotAllowedTitlesList(inputDto);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractComboListSuccess() throws Exception {
        List<ContractComboDto> mockList = createMockContractComboList();
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getContractComboList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(mockList);

        List<ContractComboDto> result = controller.getContractComboList(inputDto);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientNotAllowedTitlesService, times(1)).getContractComboList(any(ClientNotAllowedTitlesDto.class));
    }

    @Test
    void saveOrUpdateClientNotAllowedTitlesSuccess() throws Exception {
        ClientNotAllowedTitlesDto inputDto = createMockClientNotAllowedTitlesDto();
        ClientNotAllowedTitlesDto savedDto = createMockClientNotAllowedTitlesDto();
        savedDto.setClientNotAllowedTitleId(1);

        when(clientNotAllowedTitlesService.saveOrUpdateClientNotAllowedTitles(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(savedDto);

        ClientNotAllowedTitlesDto result = controller.saveOrUpdateClientNotAllowedTitles(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getClientNotAllowedTitleId());
        verify(clientNotAllowedTitlesService, times(1)).saveOrUpdateClientNotAllowedTitles(any(ClientNotAllowedTitlesDto.class));
    }

    @Test
    void getClientNotAllowedTitlesListThrowsException() throws Exception {
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getClientNotAllowedTitlesList(any(ClientNotAllowedTitlesDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getClientNotAllowedTitlesList(inputDto));
    }

    @Test
    void getClientNotAllowedTitlesListServiceReturnsNull() throws Exception {
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getClientNotAllowedTitlesList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(null);

        List<ClientNotAllowedTitlesDto> result = controller.getClientNotAllowedTitlesList(inputDto);

        assertNull(result);
    }

    @Test
    void getContractComboListThrowsException() throws Exception {
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getContractComboList(any(ClientNotAllowedTitlesDto.class)))
                .thenThrow(new Exception("Service error"));

        assertThrows(Exception.class, () -> controller.getContractComboList(inputDto));
    }

    @Test
    void getContractComboListReturnsNull() throws Exception {
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getContractComboList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(null);

        List<ContractComboDto> result = controller.getContractComboList(inputDto);

        assertNull(result);
    }

    @Test
    void saveOrUpdateClientNotAllowedTitlesThrowsRuntimeException() throws Exception {
        ClientNotAllowedTitlesDto inputDto = createMockClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.saveOrUpdateClientNotAllowedTitles(any(ClientNotAllowedTitlesDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientNotAllowedTitles(inputDto));
    }

    @Test
    void saveOrUpdateClientNotAllowedTitlesReturnsNull() throws Exception {
        ClientNotAllowedTitlesDto inputDto = createMockClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.saveOrUpdateClientNotAllowedTitles(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(null);

        ClientNotAllowedTitlesDto result = controller.saveOrUpdateClientNotAllowedTitles(inputDto);

        assertNull(result);
    }

    @Test
    void getClientNotAllowedTitlesListThrowsNullPointerException() throws Exception {
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getClientNotAllowedTitlesList(any(ClientNotAllowedTitlesDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getClientNotAllowedTitlesList(inputDto));
    }

    @Test
    void getContractComboListThrowsIllegalArgumentException() throws Exception {
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getContractComboList(any(ClientNotAllowedTitlesDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getContractComboList(inputDto));
    }

    @Test
    void saveOrUpdateClientNotAllowedTitlesThrowsException() throws Exception {
        ClientNotAllowedTitlesDto inputDto = createMockClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.saveOrUpdateClientNotAllowedTitles(any(ClientNotAllowedTitlesDto.class)))
                .thenThrow(new Exception("Generic error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateClientNotAllowedTitles(inputDto));
    }

    @Test
    void getContractComboListEmptyResult() throws Exception {
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getContractComboList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(Collections.emptyList());

        List<ContractComboDto> result = controller.getContractComboList(inputDto);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateClientNotAllowedTitlesWithNewRecord() throws Exception {
        ClientNotAllowedTitlesDto inputDto = createMockClientNotAllowedTitlesDto();
        inputDto.setClientNotAllowedTitleId(null);

        ClientNotAllowedTitlesDto savedDto = createMockClientNotAllowedTitlesDto();
        savedDto.setClientNotAllowedTitleId(100);

        when(clientNotAllowedTitlesService.saveOrUpdateClientNotAllowedTitles(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(savedDto);

        ClientNotAllowedTitlesDto result = controller.saveOrUpdateClientNotAllowedTitles(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getClientNotAllowedTitleId());
    }

    @Test
    void getClientNotAllowedTitlesListMultipleCalls() throws Exception {
        List<ClientNotAllowedTitlesDto> mockList = createMockClientNotAllowedTitlesList();
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getClientNotAllowedTitlesList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(mockList);

        controller.getClientNotAllowedTitlesList(inputDto);
        controller.getClientNotAllowedTitlesList(inputDto);

        verify(clientNotAllowedTitlesService, times(2)).getClientNotAllowedTitlesList(any(ClientNotAllowedTitlesDto.class));
    }

    @Test
    void getContractComboListWithDifferentClientIds() throws Exception {
        List<ContractComboDto> mockList = createMockContractComboList();
        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        inputDto.setClientId(500);
        when(clientNotAllowedTitlesService.getContractComboList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(mockList);

        List<ContractComboDto> result = controller.getContractComboList(inputDto);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void saveOrUpdateClientNotAllowedTitlesWithLargeId() throws Exception {
        ClientNotAllowedTitlesDto inputDto = createMockClientNotAllowedTitlesDto();
        inputDto.setClientNotAllowedTitleId(999999999);

        when(clientNotAllowedTitlesService.saveOrUpdateClientNotAllowedTitles(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(inputDto);

        ClientNotAllowedTitlesDto result = controller.saveOrUpdateClientNotAllowedTitles(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(999999999), result.getClientNotAllowedTitleId());
    }

    @Test
    void getClientNotAllowedTitlesListWithLargeResultSet() throws Exception {
        List<ClientNotAllowedTitlesDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            ClientNotAllowedTitlesDto dto = new ClientNotAllowedTitlesDto();
            dto.setClientNotAllowedTitleId(i);
            dto.setContractId(1);
            largeList.add(dto);
        }

        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getClientNotAllowedTitlesList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(largeList);

        List<ClientNotAllowedTitlesDto> result = controller.getClientNotAllowedTitlesList(inputDto);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void getContractComboListWithSingleResult() throws Exception {
        List<ContractComboDto> singleList = new ArrayList<>();
        ContractComboDto dto = new ContractComboDto();
        dto.setContractId(1);
        dto.setContractName("Single Contract");
        singleList.add(dto);

        ClientNotAllowedTitlesDto inputDto = new ClientNotAllowedTitlesDto();
        when(clientNotAllowedTitlesService.getContractComboList(any(ClientNotAllowedTitlesDto.class)))
                .thenReturn(singleList);

        List<ContractComboDto> result = controller.getContractComboList(inputDto);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    private List<ClientNotAllowedTitlesDto> createMockClientNotAllowedTitlesList() {
        List<ClientNotAllowedTitlesDto> list = new ArrayList<>();
        list.add(createMockClientNotAllowedTitlesDto());
        list.add(createMockClientNotAllowedTitlesDto());
        return list;
    }

    private ClientNotAllowedTitlesDto createMockClientNotAllowedTitlesDto() {
        ClientNotAllowedTitlesDto dto = new ClientNotAllowedTitlesDto();
        dto.setClientNotAllowedTitleId(1);
        dto.setContractId(1);
        return dto;
    }

    private List<ContractComboDto> createMockContractComboList() {
        List<ContractComboDto> list = new ArrayList<>();
        ContractComboDto dto1 = new ContractComboDto();
        dto1.setContractId(1);
        dto1.setContractName("Contract One");
        list.add(dto1);

        ContractComboDto dto2 = new ContractComboDto();
        dto2.setContractId(2);
        dto2.setContractName("Contract Two");
        list.add(dto2);

        return list;
    }
}
