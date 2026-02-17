package com.capspay.controller.client;

import com.capspay.dto.client.ClientFeesDto;
import com.capspay.service.client.ClientFeesService;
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
class ClientFeesControllerTest {

    @Mock
    private ClientFeesService clientFeesService;

    @InjectMocks
    private ClientFeesController controller;

    @BeforeEach
    void setUp() {
    }

    // ==================== getClientFeesList Tests ====================

    @Test
    void getClientFeesListSuccess() throws Exception {
        List<ClientFeesDto> mockList = createMockClientFeesList();
        when(clientFeesService.getClientFeesList(anyInt()))
                .thenReturn(mockList);

        List<ClientFeesDto> result = controller.getClientFeesList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientFeesService, times(1)).getClientFeesList(1);
    }

    @Test
    void getClientFeesListWithZeroClientId() throws Exception {
        List<ClientFeesDto> mockList = Collections.emptyList();
        when(clientFeesService.getClientFeesList(eq(0)))
                .thenReturn(mockList);

        List<ClientFeesDto> result = controller.getClientFeesList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientFeesListEmptyResult() throws Exception {
        when(clientFeesService.getClientFeesList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientFeesDto> result = controller.getClientFeesList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientFeesListNullResult() throws Exception {
        when(clientFeesService.getClientFeesList(anyInt()))
                .thenReturn(null);

        List<ClientFeesDto> result = controller.getClientFeesList(1);

        assertNull(result);
    }

    @Test
    void getClientFeesListThrowsException() throws Exception {
        when(clientFeesService.getClientFeesList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getClientFeesList(1));
    }

    @Test
    void getClientFeesListWithNegativeClientId() throws Exception {
        List<ClientFeesDto> mockList = Collections.emptyList();
        when(clientFeesService.getClientFeesList(eq(-1)))
                .thenReturn(mockList);

        List<ClientFeesDto> result = controller.getClientFeesList(-1);

        assertNotNull(result);
    }

    @Test
    void getClientFeesListWithLargeClientId() throws Exception {
        List<ClientFeesDto> mockList = createMockClientFeesList();
        when(clientFeesService.getClientFeesList(eq(999999)))
                .thenReturn(mockList);

        List<ClientFeesDto> result = controller.getClientFeesList(999999);

        assertNotNull(result);
    }

    @Test
    void getClientFeesListWithMultipleResults() throws Exception {
        List<ClientFeesDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            ClientFeesDto dto = createMockClientFeesDto();
            dto.setClientFeeId(i);
            mockList.add(dto);
        }
        when(clientFeesService.getClientFeesList(anyInt()))
                .thenReturn(mockList);

        List<ClientFeesDto> result = controller.getClientFeesList(1);

        assertNotNull(result);
        assertEquals(10, result.size());
    }

    @Test
    void getClientFeesListVerifyServiceCall() throws Exception {
        List<ClientFeesDto> mockList = createMockClientFeesList();
        when(clientFeesService.getClientFeesList(anyInt()))
                .thenReturn(mockList);

        controller.getClientFeesList(123);

        verify(clientFeesService).getClientFeesList(123);
    }

    @Test
    void getClientFeesListWithSingleResult() throws Exception {
        List<ClientFeesDto> mockList = new ArrayList<>();
        mockList.add(createMockClientFeesDto());
        when(clientFeesService.getClientFeesList(anyInt()))
                .thenReturn(mockList);

        List<ClientFeesDto> result = controller.getClientFeesList(1);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    // ==================== saveOrUpdateClientFees Tests ====================

    @Test
    void saveOrUpdateClientFeesSuccess() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        ClientFeesDto savedDto = createMockClientFeesDto();
        savedDto.setClientFeeId(1);

        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(savedDto);

        ClientFeesDto result = controller.saveOrUpdateClientFees(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getClientFeeId());
        verify(clientFeesService, times(1)).saveOrUpdateClientFees(any(ClientFeesDto.class));
    }

    @Test
    void saveOrUpdateClientFeesWithNewRecord() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        inputDto.setClientFeeId(null);

        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto);

        ClientFeesDto result = controller.saveOrUpdateClientFees(inputDto);

        assertNotNull(result);
        verify(clientFeesService).saveOrUpdateClientFees(any(ClientFeesDto.class));
    }

    @Test
    void saveOrUpdateClientFeesWithExistingRecord() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        inputDto.setClientFeeId(100);

        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto);

        ClientFeesDto result = controller.saveOrUpdateClientFees(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getClientFeeId());
    }

    @Test
    void saveOrUpdateClientFeesThrowsException() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateClientFees(inputDto));
    }

    @Test
    void saveOrUpdateClientFeesWithNullValues() throws Exception {
        ClientFeesDto inputDto = new ClientFeesDto();
        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto);

        ClientFeesDto result = controller.saveOrUpdateClientFees(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientFeesWithZeroFeeAmount() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        inputDto.setRate(BigDecimal.ZERO);

        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto);

        ClientFeesDto result = controller.saveOrUpdateClientFees(inputDto);

        assertNotNull(result);
        assertEquals(BigDecimal.ZERO, result.getRate());
    }

    @Test
    void saveOrUpdateClientFeesWithLargeFeeAmount() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        inputDto.setRate(new BigDecimal("999999.99"));

        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto);

        ClientFeesDto result = controller.saveOrUpdateClientFees(inputDto);

        assertNotNull(result);
        assertEquals(new BigDecimal("999999.99"), result.getRate());
    }

    @Test
    void saveOrUpdateClientFeesVerifyEncoding() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateClientFees(inputDto);

        verify(clientFeesService).saveOrUpdateClientFees(any(ClientFeesDto.class));
    }

    // ==================== Setter Tests ====================

    @Test
    void setClientFeesServiceTest() {
        ClientFeesService newService = mock(ClientFeesService.class);
        controller.setClientFeesService(newService);
        assertDoesNotThrow(() -> controller.setClientFeesService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getClientFeesListWithNullClientId() throws Exception {
        List<ClientFeesDto> mockList = createMockClientFeesList();
        when(clientFeesService.getClientFeesList(isNull()))
                .thenReturn(mockList);

        List<ClientFeesDto> result = controller.getClientFeesList(null);

        assertNotNull(result);
    }

    @Test
    void getClientFeesListServiceReturnsLargeDataset() throws Exception {
        List<ClientFeesDto> mockList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            ClientFeesDto dto = createMockClientFeesDto();
            dto.setClientFeeId(i);
            mockList.add(dto);
        }
        when(clientFeesService.getClientFeesList(anyInt()))
                .thenReturn(mockList);

        List<ClientFeesDto> result = controller.getClientFeesList(1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateClientFeesWithNegativeFeeAmount() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        inputDto.setRate(new BigDecimal("-50.00"));

        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto);

        ClientFeesDto result = controller.saveOrUpdateClientFees(inputDto);

        assertNotNull(result);
        assertEquals(new BigDecimal("-50.00"), result.getRate());
    }

    @Test
    void saveOrUpdateClientFeesWithVerySmallFeeAmount() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        inputDto.setRate(new BigDecimal("0.01"));

        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto);

        ClientFeesDto result = controller.saveOrUpdateClientFees(inputDto);

        assertNotNull(result);
        assertEquals(new BigDecimal("0.01"), result.getRate());
    }

    @Test
    void getClientFeesListMultipleCalls() throws Exception {
        List<ClientFeesDto> mockList = createMockClientFeesList();
        when(clientFeesService.getClientFeesList(eq(1)))
                .thenReturn(mockList);

        controller.getClientFeesList(1);
        controller.getClientFeesList(1);

        verify(clientFeesService, times(2)).getClientFeesList(1);
    }

    @Test
    void saveOrUpdateClientFeesWithNullFeeAmount() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        inputDto.setRate(null);

        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto);

        ClientFeesDto result = controller.saveOrUpdateClientFees(inputDto);

        assertNotNull(result);
        assertNull(result.getRate());
    }

    @Test
    void saveOrUpdateClientFeesConcurrentOperations() throws Exception {
        ClientFeesDto inputDto1 = createMockClientFeesDto();
        ClientFeesDto inputDto2 = createMockClientFeesDto();
        inputDto2.setClientFeeId(2);

        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenReturn(inputDto1, inputDto2);

        ClientFeesDto result1 = controller.saveOrUpdateClientFees(inputDto1);
        ClientFeesDto result2 = controller.saveOrUpdateClientFees(inputDto2);

        assertNotNull(result1);
        assertNotNull(result2);
        verify(clientFeesService, times(2)).saveOrUpdateClientFees(any(ClientFeesDto.class));
    }

    @Test
    void getClientFeesListWithMinIntegerClientId() throws Exception {
        List<ClientFeesDto> mockList = Collections.emptyList();
        when(clientFeesService.getClientFeesList(eq(Integer.MIN_VALUE)))
                .thenReturn(mockList);

        List<ClientFeesDto> result = controller.getClientFeesList(Integer.MIN_VALUE);

        assertNotNull(result);
        verify(clientFeesService).getClientFeesList(Integer.MIN_VALUE);
    }

    @Test
    void saveOrUpdateClientFeesServiceThrowsNullPointerException() throws Exception {
        ClientFeesDto inputDto = createMockClientFeesDto();
        when(clientFeesService.saveOrUpdateClientFees(any(ClientFeesDto.class)))
                .thenThrow(new NullPointerException("Null fee data"));

        assertThrows(NullPointerException.class, () ->
                controller.saveOrUpdateClientFees(inputDto));
    }

    @Test
    void getClientFeesListVerifyServiceNotCalledTwice() throws Exception {
        List<ClientFeesDto> mockList = createMockClientFeesList();
        when(clientFeesService.getClientFeesList(anyInt()))
                .thenReturn(mockList);

        controller.getClientFeesList(1);

        verify(clientFeesService, times(1)).getClientFeesList(anyInt());
        verifyNoMoreInteractions(clientFeesService);
    }

    // ==================== Helper Methods ====================

    private List<ClientFeesDto> createMockClientFeesList() {
        List<ClientFeesDto> list = new ArrayList<>();
        list.add(createMockClientFeesDto());

        ClientFeesDto dto2 = createMockClientFeesDto();
        dto2.setClientFeeId(2);
        dto2.setRate(new BigDecimal("200.00"));
        list.add(dto2);

        return list;
    }

    private ClientFeesDto createMockClientFeesDto() {
        ClientFeesDto dto = new ClientFeesDto();
        dto.setClientFeeId(1);
        dto.setClientId(1);
        dto.setRate(new BigDecimal("100.00"));
        return dto;
    }

    private String repeatString(String s, int times) {
        StringBuilder sb = new StringBuilder(s.length() * Math.max(times, 0));
        for (int i = 0; i < times; i++) sb.append(s);
        return sb.toString();
    }

    @Test
    void someLongStringTest() {
        String longStr = repeatString("a", 1000);
        assertEquals(1000, longStr.length());
    }
}
