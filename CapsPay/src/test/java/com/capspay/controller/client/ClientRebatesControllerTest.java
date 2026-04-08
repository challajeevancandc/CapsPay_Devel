package com.capspay.controller.client;

import com.capspay.dto.client.ClientRebatesDto;
import com.capspay.service.client.ClientRebatesService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ClientRebatesControllerTest {

    @Mock
    private ClientRebatesService clientRebatesService;

    @InjectMocks
    private ClientRebatesController controller;

    @BeforeEach
    void setUp() {
    }

    // ==================== getClientRebatesList Tests ====================

    @Test
    void getClientRebatesListSuccess() throws Exception {
        List<ClientRebatesDto> mockList = createMockClientRebatesList();
        when(clientRebatesService.getClientRebatesList(anyInt()))
                .thenReturn(mockList);

        List<ClientRebatesDto> result = controller.getClientRebatesList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientRebatesService, times(1)).getClientRebatesList(1);
    }

    @Test
    void getClientRebatesListWithZeroClientId() throws Exception {
        List<ClientRebatesDto> mockList = Collections.emptyList();
        when(clientRebatesService.getClientRebatesList(eq(0)))
                .thenReturn(mockList);

        List<ClientRebatesDto> result = controller.getClientRebatesList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientRebatesListEmptyResult() throws Exception {
        when(clientRebatesService.getClientRebatesList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientRebatesDto> result = controller.getClientRebatesList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientRebatesListNullResult() throws Exception {
        when(clientRebatesService.getClientRebatesList(anyInt()))
                .thenReturn(null);

        List<ClientRebatesDto> result = controller.getClientRebatesList(1);

        assertNull(result);
    }

    @Test
    void getClientRebatesListThrowsException() throws Exception {
        when(clientRebatesService.getClientRebatesList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getClientRebatesList(1));
    }

    @Test
    void getClientRebatesListWithNegativeClientId() throws Exception {
        List<ClientRebatesDto> mockList = Collections.emptyList();
        when(clientRebatesService.getClientRebatesList(eq(-1)))
                .thenReturn(mockList);

        List<ClientRebatesDto> result = controller.getClientRebatesList(-1);

        assertNotNull(result);
    }

    @Test
    void getClientRebatesListWithLargeClientId() throws Exception {
        List<ClientRebatesDto> mockList = createMockClientRebatesList();
        when(clientRebatesService.getClientRebatesList(eq(999999)))
                .thenReturn(mockList);

        List<ClientRebatesDto> result = controller.getClientRebatesList(999999);

        assertNotNull(result);
    }

    @Test
    void getClientRebatesListWithMultipleResults() throws Exception {
        List<ClientRebatesDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            ClientRebatesDto dto = createMockClientRebatesDto();
            dto.setClientRebatesId(i);
            mockList.add(dto);
        }
        when(clientRebatesService.getClientRebatesList(anyInt()))
                .thenReturn(mockList);

        List<ClientRebatesDto> result = controller.getClientRebatesList(1);

        assertNotNull(result);
        assertEquals(10, result.size());
    }

    @Test
    void getClientRebatesListVerifyServiceCall() throws Exception {
        List<ClientRebatesDto> mockList = createMockClientRebatesList();
        when(clientRebatesService.getClientRebatesList(anyInt()))
                .thenReturn(mockList);

        controller.getClientRebatesList(123);

        verify(clientRebatesService).getClientRebatesList(123);
    }

    // ==================== saveOrUpdateClientRebates Tests ====================

    @Test
    void saveOrUpdateClientRebatesSuccess() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        ClientRebatesDto savedDto = createMockClientRebatesDto();
        savedDto.setClientRebatesId(1);

        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(savedDto);

        ClientRebatesDto result = controller.saveOrUpdateClientRebates(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getClientRebatesId());
        verify(clientRebatesService, times(1)).saveOrUpdateClientRebates(any(ClientRebatesDto.class));
    }

    @Test
    void saveOrUpdateClientRebatesWithNewRecord() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        inputDto.setClientRebatesId(null);

        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(inputDto);

        ClientRebatesDto result = controller.saveOrUpdateClientRebates(inputDto);

        assertNotNull(result);
        verify(clientRebatesService).saveOrUpdateClientRebates(any(ClientRebatesDto.class));
    }

    @Test
    void saveOrUpdateClientRebatesWithExistingRecord() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        inputDto.setClientRebatesId(100);

        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(inputDto);

        ClientRebatesDto result = controller.saveOrUpdateClientRebates(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getClientRebatesId());
    }

    @Test
    void saveOrUpdateClientRebatesThrowsException() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateClientRebates(inputDto));
    }

    @Test
    void saveOrUpdateClientRebatesWithNullValues() throws Exception {
        ClientRebatesDto inputDto = new ClientRebatesDto();
        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(inputDto);

        ClientRebatesDto result = controller.saveOrUpdateClientRebates(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientRebatesWithZeroRebateAmount() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        inputDto.setRate(BigDecimal.ZERO);

        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(inputDto);

        ClientRebatesDto result = controller.saveOrUpdateClientRebates(inputDto);

        assertNotNull(result);
        assertEquals(BigDecimal.ZERO, result.getRate());
    }

    @Test
    void saveOrUpdateClientRebatesVerifyEncoding() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateClientRebates(inputDto);

        verify(clientRebatesService).saveOrUpdateClientRebates(any(ClientRebatesDto.class));
    }

    // ==================== Setter Tests ====================

    @Test
    void setClientRebatesServiceTest() {
        ClientRebatesService newService = mock(ClientRebatesService.class);
        controller.setClientRebatesService(newService);
        assertDoesNotThrow(() -> controller.setClientRebatesService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getClientRebatesListWithNullClientId() throws Exception {
        List<ClientRebatesDto> mockList = createMockClientRebatesList();
        when(clientRebatesService.getClientRebatesList(isNull()))
                .thenReturn(mockList);

        List<ClientRebatesDto> result = controller.getClientRebatesList(null);

        assertNotNull(result);
    }

    @Test
    void getClientRebatesListWithVeryLargeDataset() throws Exception {
        List<ClientRebatesDto> mockList = new ArrayList<>();
        for (int i = 0; i < 2000; i++) {
            ClientRebatesDto dto = createMockClientRebatesDto();
            dto.setClientRebatesId(i);
            mockList.add(dto);
        }
        when(clientRebatesService.getClientRebatesList(anyInt()))
                .thenReturn(mockList);

        List<ClientRebatesDto> result = controller.getClientRebatesList(1);

        assertNotNull(result);
        assertEquals(2000, result.size());
    }

    @Test
    void saveOrUpdateClientRebatesWithVeryLargeRebateAmount() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        inputDto.setRate(new BigDecimal("99999999.99"));

        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(inputDto);

        ClientRebatesDto result = controller.saveOrUpdateClientRebates(inputDto);

        assertNotNull(result);
        assertEquals(new BigDecimal("99999999.99"), result.getRate());
    }

    @Test
    void saveOrUpdateClientRebatesWithNegativeRebateAmount() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        inputDto.setRate(new BigDecimal("-100.00"));

        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(inputDto);

        ClientRebatesDto result = controller.saveOrUpdateClientRebates(inputDto);

        assertNotNull(result);
        assertEquals(new BigDecimal("-100.00"), result.getRate());
    }

    @Test
    void getClientRebatesListMultipleConsecutiveCalls() throws Exception {
        List<ClientRebatesDto> mockList = createMockClientRebatesList();
        when(clientRebatesService.getClientRebatesList(eq(1)))
                .thenReturn(mockList);

        controller.getClientRebatesList(1);
        controller.getClientRebatesList(1);
        controller.getClientRebatesList(1);

        verify(clientRebatesService, times(3)).getClientRebatesList(1);
    }

    @Test
    void saveOrUpdateClientRebatesWithNullRebateAmount() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        inputDto.setRate(null);

        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(inputDto);

        ClientRebatesDto result = controller.saveOrUpdateClientRebates(inputDto);

        assertNotNull(result);
        assertNull(result.getRate());
    }

    @Test
    void saveOrUpdateClientRebatesSequentialOperations() throws Exception {
        ClientRebatesDto inputDto1 = createMockClientRebatesDto();
        inputDto1.setClientRebatesId(1);
        ClientRebatesDto inputDto2 = createMockClientRebatesDto();
        inputDto2.setClientRebatesId(2);

        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenReturn(inputDto1, inputDto2);

        ClientRebatesDto result1 = controller.saveOrUpdateClientRebates(inputDto1);
        ClientRebatesDto result2 = controller.saveOrUpdateClientRebates(inputDto2);

        assertNotNull(result1);
        assertNotNull(result2);
        assertNotEquals(result1.getClientRebatesId(), result2.getClientRebatesId());
    }

    @Test
    void getClientRebatesListWithMaxIntegerClientId() throws Exception {
        List<ClientRebatesDto> mockList = createMockClientRebatesList();
        when(clientRebatesService.getClientRebatesList(eq(Integer.MAX_VALUE)))
                .thenReturn(mockList);

        List<ClientRebatesDto> result = controller.getClientRebatesList(Integer.MAX_VALUE);

        assertNotNull(result);
        verify(clientRebatesService).getClientRebatesList(Integer.MAX_VALUE);
    }

    @Test
    void saveOrUpdateClientRebatesServiceThrowsSQLException() throws Exception {
        ClientRebatesDto inputDto = createMockClientRebatesDto();
        when(clientRebatesService.saveOrUpdateClientRebates(any(ClientRebatesDto.class)))
                .thenThrow(new RuntimeException("SQL constraint violation"));

        Exception exception = assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateClientRebates(inputDto));

        assertTrue(exception.getMessage().contains("SQL constraint"));
    }

    @Test
    void getClientRebatesListVerifyNoExtraServiceCalls() throws Exception {
        List<ClientRebatesDto> mockList = createMockClientRebatesList();
        when(clientRebatesService.getClientRebatesList(anyInt()))
                .thenReturn(mockList);

        controller.getClientRebatesList(1);

        verify(clientRebatesService, times(1)).getClientRebatesList(anyInt());
        verifyNoMoreInteractions(clientRebatesService);
    }

    // ==================== Helper Methods ====================

    private List<ClientRebatesDto> createMockClientRebatesList() {
        List<ClientRebatesDto> list = new ArrayList<>();
        list.add(createMockClientRebatesDto());

        ClientRebatesDto dto2 = createMockClientRebatesDto();
        dto2.setClientRebatesId(2);
        dto2.setRate(new BigDecimal("500.00"));
        list.add(dto2);

        return list;
    }

    private ClientRebatesDto createMockClientRebatesDto() {
        ClientRebatesDto dto = new ClientRebatesDto();
        dto.setClientRebatesId(1);
        dto.setClientId(100);
        dto.setRate(new BigDecimal("1000.00"));
        return dto;
    }
}

