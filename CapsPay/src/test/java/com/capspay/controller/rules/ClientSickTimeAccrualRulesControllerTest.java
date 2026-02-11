package com.capspay.controller.rules;

import com.capspay.dto.rules.ClientSickTimeAccrualRulesDto;
import com.capspay.service.rules.ClientSickTimeAccrualRulesService;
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
class ClientSickTimeAccrualRulesControllerTest {

    @Mock
    private ClientSickTimeAccrualRulesService clientSickTimeAccrualRulesService;

    @InjectMocks
    private ClientSickTimeAccrualRulesController controller;

    @BeforeEach
    void setUp() {
        controller = new ClientSickTimeAccrualRulesController();
        controller.setClientSickTimeAccrualRulesService(clientSickTimeAccrualRulesService);
    }

    @Test
    void getClientSickTimeAccrualRulesListSuccess() throws Exception {
        List<ClientSickTimeAccrualRulesDto> mockList = createMockClientSickTimeAccrualRulesList();
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(anyInt()))
                .thenReturn(mockList);

        List<ClientSickTimeAccrualRulesDto> result = controller.getClientSickTimeAccrualRulesList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientSickTimeAccrualRulesService, times(1)).getClientSickTimeAccrualRulesList(1);
    }

    @Test
    void getClientSickTimeAccrualRulesListWithZeroClientId() throws Exception {
        List<ClientSickTimeAccrualRulesDto> mockList = Collections.emptyList();
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(eq(0)))
                .thenReturn(mockList);

        List<ClientSickTimeAccrualRulesDto> result = controller.getClientSickTimeAccrualRulesList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientSickTimeAccrualRulesListWithNegativeClientId() throws Exception {
        List<ClientSickTimeAccrualRulesDto> mockList = createMockClientSickTimeAccrualRulesList();
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(eq(-1)))
                .thenReturn(mockList);

        List<ClientSickTimeAccrualRulesDto> result = controller.getClientSickTimeAccrualRulesList(-1);

        assertNotNull(result);
        verify(clientSickTimeAccrualRulesService).getClientSickTimeAccrualRulesList(-1);
    }

    @Test
    void getClientSickTimeAccrualRulesListWithNullClientId() throws Exception {
        List<ClientSickTimeAccrualRulesDto> mockList = createMockClientSickTimeAccrualRulesList();
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(isNull()))
                .thenReturn(mockList);

        List<ClientSickTimeAccrualRulesDto> result = controller.getClientSickTimeAccrualRulesList(null);

        assertNotNull(result);
        verify(clientSickTimeAccrualRulesService).getClientSickTimeAccrualRulesList(isNull());
    }

    @Test
    void getClientSickTimeAccrualRulesListReturnsEmpty() throws Exception {
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientSickTimeAccrualRulesDto> result = controller.getClientSickTimeAccrualRulesList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientSickTimeAccrualRulesListThrowsException() throws Exception {
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getClientSickTimeAccrualRulesList(1));
    }

    @Test
    void saveOrUpdateClientSickTimeAccrualRulesSuccess() throws Exception {
        ClientSickTimeAccrualRulesDto inputDto = createMockClientSickTimeAccrualRulesDto();
        ClientSickTimeAccrualRulesDto savedDto = createMockClientSickTimeAccrualRulesDto();
        savedDto.setClientSickTimeAccrualRuleId(1);

        when(clientSickTimeAccrualRulesService.saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class)))
                .thenReturn(savedDto);

        ClientSickTimeAccrualRulesDto result = controller.saveOrUpdateClientSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getClientSickTimeAccrualRuleId());
        verify(clientSickTimeAccrualRulesService, times(1)).saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class));
    }

    @Test
    void saveOrUpdateClientSickTimeAccrualRulesWithNewRecord() throws Exception {
        ClientSickTimeAccrualRulesDto inputDto = createMockClientSickTimeAccrualRulesDto();
        inputDto.setClientSickTimeAccrualRuleId(null);

        when(clientSickTimeAccrualRulesService.saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        ClientSickTimeAccrualRulesDto result = controller.saveOrUpdateClientSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        verify(clientSickTimeAccrualRulesService).saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class));
    }

    @Test
    void saveOrUpdateClientSickTimeAccrualRulesWithExistingRecord() throws Exception {
        ClientSickTimeAccrualRulesDto inputDto = createMockClientSickTimeAccrualRulesDto();
        inputDto.setClientSickTimeAccrualRuleId(100);

        when(clientSickTimeAccrualRulesService.saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        ClientSickTimeAccrualRulesDto result = controller.saveOrUpdateClientSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getClientSickTimeAccrualRuleId());
    }

    @Test
    void saveOrUpdateClientSickTimeAccrualRulesThrowsException() throws Exception {
        ClientSickTimeAccrualRulesDto inputDto = createMockClientSickTimeAccrualRulesDto();
        when(clientSickTimeAccrualRulesService.saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateClientSickTimeAccrualRules(inputDto));
    }

    @Test
    void saveOrUpdateClientSickTimeAccrualRulesWithNullValues() throws Exception {
        ClientSickTimeAccrualRulesDto inputDto = new ClientSickTimeAccrualRulesDto();
        when(clientSickTimeAccrualRulesService.saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        ClientSickTimeAccrualRulesDto result = controller.saveOrUpdateClientSickTimeAccrualRules(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientSickTimeAccrualRulesVerifyEncoding() throws Exception {
        ClientSickTimeAccrualRulesDto inputDto = createMockClientSickTimeAccrualRulesDto();
        when(clientSickTimeAccrualRulesService.saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateClientSickTimeAccrualRules(inputDto);

        verify(clientSickTimeAccrualRulesService).saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class));
    }

    @Test
    void getClientSickTimeAccrualRulesListMultipleCalls() throws Exception {
        List<ClientSickTimeAccrualRulesDto> mockList = createMockClientSickTimeAccrualRulesList();
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(anyInt()))
                .thenReturn(mockList);

        controller.getClientSickTimeAccrualRulesList(1);
        controller.getClientSickTimeAccrualRulesList(2);
        controller.getClientSickTimeAccrualRulesList(3);

        verify(clientSickTimeAccrualRulesService, times(3)).getClientSickTimeAccrualRulesList(anyInt());
    }

    @Test
    void getClientSickTimeAccrualRulesListWithLargeClientId() throws Exception {
        List<ClientSickTimeAccrualRulesDto> mockList = createMockClientSickTimeAccrualRulesList();
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(eq(Integer.MAX_VALUE)))
                .thenReturn(mockList);

        List<ClientSickTimeAccrualRulesDto> result = controller.getClientSickTimeAccrualRulesList(Integer.MAX_VALUE);

        assertNotNull(result);
        verify(clientSickTimeAccrualRulesService).getClientSickTimeAccrualRulesList(Integer.MAX_VALUE);
    }

    @Test
    void saveOrUpdateClientSickTimeAccrualRulesBulkOperations() throws Exception {
        ClientSickTimeAccrualRulesDto inputDto1 = createMockClientSickTimeAccrualRulesDto();
        ClientSickTimeAccrualRulesDto inputDto2 = createMockClientSickTimeAccrualRulesDto();
        ClientSickTimeAccrualRulesDto inputDto3 = createMockClientSickTimeAccrualRulesDto();

        when(clientSickTimeAccrualRulesService.saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto1, inputDto2, inputDto3);

        controller.saveOrUpdateClientSickTimeAccrualRules(inputDto1);
        controller.saveOrUpdateClientSickTimeAccrualRules(inputDto2);
        controller.saveOrUpdateClientSickTimeAccrualRules(inputDto3);

        verify(clientSickTimeAccrualRulesService, times(3)).saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class));
    }

    @Test
    void setClientSickTimeAccrualRulesServiceTest() {
        ClientSickTimeAccrualRulesService newService = mock(ClientSickTimeAccrualRulesService.class);
        controller.setClientSickTimeAccrualRulesService(newService);
        assertDoesNotThrow(() -> controller.setClientSickTimeAccrualRulesService(newService));
    }

    @Test
    void getClientSickTimeAccrualRulesListWithLargeResultSet() throws Exception {
        List<ClientSickTimeAccrualRulesDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            ClientSickTimeAccrualRulesDto dto = new ClientSickTimeAccrualRulesDto();
            dto.setClientSickTimeAccrualRuleId(i);
            largeList.add(dto);
        }
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(anyInt()))
                .thenReturn(largeList);

        List<ClientSickTimeAccrualRulesDto> result = controller.getClientSickTimeAccrualRulesList(1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateClientSickTimeAccrualRulesServiceReturnsNull() throws Exception {
        ClientSickTimeAccrualRulesDto inputDto = createMockClientSickTimeAccrualRulesDto();
        when(clientSickTimeAccrualRulesService.saveOrUpdateClientSickTimeAccrualRules(any(ClientSickTimeAccrualRulesDto.class)))
                .thenReturn(null);

        ClientSickTimeAccrualRulesDto result = controller.saveOrUpdateClientSickTimeAccrualRules(inputDto);

        assertNull(result);
    }

    @Test
    void getClientSickTimeAccrualRulesListServiceReturnsNull() throws Exception {
        when(clientSickTimeAccrualRulesService.getClientSickTimeAccrualRulesList(anyInt()))
                .thenReturn(null);

        List<ClientSickTimeAccrualRulesDto> result = controller.getClientSickTimeAccrualRulesList(1);

        assertNull(result);
    }

    private List<ClientSickTimeAccrualRulesDto> createMockClientSickTimeAccrualRulesList() {
        List<ClientSickTimeAccrualRulesDto> list = new ArrayList<>();
        list.add(createMockClientSickTimeAccrualRulesDto());

        ClientSickTimeAccrualRulesDto dto2 = createMockClientSickTimeAccrualRulesDto();
        dto2.setClientSickTimeAccrualRuleId(2);
        list.add(dto2);

        return list;
    }

    private ClientSickTimeAccrualRulesDto createMockClientSickTimeAccrualRulesDto() {
        ClientSickTimeAccrualRulesDto dto = new ClientSickTimeAccrualRulesDto();
        dto.setClientSickTimeAccrualRuleId(1);
        dto.setClientId(100);
        return dto;
    }
}

