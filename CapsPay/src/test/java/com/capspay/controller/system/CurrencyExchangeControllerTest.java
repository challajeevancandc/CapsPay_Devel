package com.capspay.controller.system;

import com.capspay.dto.system.CurrencyExchangeDto;
import com.capspay.dto.system.IsoCountry;
import com.capspay.service.system.CurrencyExchangeService;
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
class CurrencyExchangeControllerTest {

    @Mock
    private CurrencyExchangeService currencyExchangeService;

    @InjectMocks
    private CurrencyExchangeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getCurrencyExchangRateComboListSuccess() throws Exception {
        List<CurrencyExchangeDto> mockList = createMockCurrencyExchangeList();
        when(currencyExchangeService.getCurrencyExchangRateComboList())
                .thenReturn(mockList);

        List<CurrencyExchangeDto> result = controller.getCurrencyExchangRateComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(currencyExchangeService, times(1)).getCurrencyExchangRateComboList();
    }

    @Test
    void getCurrencyExchangRateComboListEmptyResult() throws Exception {
        when(currencyExchangeService.getCurrencyExchangRateComboList())
                .thenReturn(Collections.emptyList());

        List<CurrencyExchangeDto> result = controller.getCurrencyExchangRateComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCurrencyExchangRateComboListThrowsException() throws Exception {
        when(currencyExchangeService.getCurrencyExchangRateComboList())
                .thenThrow(new RuntimeException("Service error"));

        List<CurrencyExchangeDto> result = controller.getCurrencyExchangRateComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCountryComboListSuccess() throws Exception {
        List<IsoCountry> mockList = createMockIsoCountryList();
        when(currencyExchangeService.getCountryComboList())
                .thenReturn(mockList);

        List<IsoCountry> result = controller.getCountryComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(currencyExchangeService, times(1)).getCountryComboList();
    }

    @Test
    void getCountryComboListEmptyResult() throws Exception {
        when(currencyExchangeService.getCountryComboList())
                .thenReturn(Collections.emptyList());

        List<IsoCountry> result = controller.getCountryComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCountryComboListThrowsException() throws Exception {
        when(currencyExchangeService.getCountryComboList())
                .thenThrow(new RuntimeException("Service error"));

        List<IsoCountry> result = controller.getCountryComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateCurrencyExchangeSuccess() throws Exception {
        CurrencyExchangeDto dto = createMockCurrencyExchangeDto();
        when(currencyExchangeService.saveOrUpdateCurrencyExchange(any(CurrencyExchangeDto.class)))
                .thenReturn(dto);

        CurrencyExchangeDto result = controller.saveOrUpdateCurrencyExchange(dto);

        assertNotNull(result);
        verify(currencyExchangeService, times(1)).saveOrUpdateCurrencyExchange(any(CurrencyExchangeDto.class));
    }

    @Test
    void saveOrUpdateCurrencyExchangeThrowsException() throws Exception {
        CurrencyExchangeDto dto = createMockCurrencyExchangeDto();
        when(currencyExchangeService.saveOrUpdateCurrencyExchange(any(CurrencyExchangeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateCurrencyExchange(dto));
    }

    @Test
    void setCurrencyExchangeServiceTest() {
        CurrencyExchangeService newService = mock(CurrencyExchangeService.class);
        controller.setCurrencyExchangeService(newService);
        assertDoesNotThrow(() -> controller.setCurrencyExchangeService(newService));
    }

    @Test
    void getCurrencyExchangRateComboListReturnsNull() throws Exception {
        when(currencyExchangeService.getCurrencyExchangRateComboList())
                .thenReturn(null);

        List<CurrencyExchangeDto> result = controller.getCurrencyExchangRateComboList();

        assertNull(result);
    }

    @Test
    void getCountryComboListReturnsNull() throws Exception {
        when(currencyExchangeService.getCountryComboList())
                .thenReturn(null);

        List<IsoCountry> result = controller.getCountryComboList();

        assertNull(result);
    }

    @Test
    void getCurrencyExchangRateComboListMultipleCalls() throws Exception {
        List<CurrencyExchangeDto> mockList = createMockCurrencyExchangeList();
        when(currencyExchangeService.getCurrencyExchangRateComboList())
                .thenReturn(mockList);

        controller.getCurrencyExchangRateComboList();
        controller.getCurrencyExchangRateComboList();

        verify(currencyExchangeService, times(2)).getCurrencyExchangRateComboList();
    }

    @Test
    void getCountryComboListMultipleCalls() throws Exception {
        List<IsoCountry> mockList = createMockIsoCountryList();
        when(currencyExchangeService.getCountryComboList())
                .thenReturn(mockList);

        controller.getCountryComboList();
        controller.getCountryComboList();

        verify(currencyExchangeService, times(2)).getCountryComboList();
    }

    @Test
    void saveOrUpdateCurrencyExchangeMultipleCalls() throws Exception {
        CurrencyExchangeDto dto = createMockCurrencyExchangeDto();
        when(currencyExchangeService.saveOrUpdateCurrencyExchange(any(CurrencyExchangeDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateCurrencyExchange(dto);
        controller.saveOrUpdateCurrencyExchange(dto);

        verify(currencyExchangeService, times(2)).saveOrUpdateCurrencyExchange(any(CurrencyExchangeDto.class));
    }

    @Test
    void setCurrencyExchangeServiceWithNull() {
        assertDoesNotThrow(() -> controller.setCurrencyExchangeService(null));
    }

    @Test
    void getCurrencyExchangRateComboListThrowsNullPointerException() throws Exception {
        when(currencyExchangeService.getCurrencyExchangRateComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        List<CurrencyExchangeDto> result = controller.getCurrencyExchangRateComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCountryComboListThrowsNullPointerException() throws Exception {
        when(currencyExchangeService.getCountryComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        List<IsoCountry> result = controller.getCountryComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateCurrencyExchangeWithNullDto() throws Exception {
        when(currencyExchangeService.saveOrUpdateCurrencyExchange(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateCurrencyExchange(null));
    }

    @Test
    void getCurrencyExchangRateComboListWithSingleItem() throws Exception {
        List<CurrencyExchangeDto> singleList = new ArrayList<>();
        CurrencyExchangeDto dto = new CurrencyExchangeDto();
        singleList.add(dto);

        when(currencyExchangeService.getCurrencyExchangRateComboList())
                .thenReturn(singleList);

        List<CurrencyExchangeDto> result = controller.getCurrencyExchangRateComboList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getCountryComboListWithSingleItem() throws Exception {
        List<IsoCountry> singleList = new ArrayList<>();
        IsoCountry country = new IsoCountry();
        singleList.add(country);

        when(currencyExchangeService.getCountryComboList())
                .thenReturn(singleList);

        List<IsoCountry> result = controller.getCountryComboList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateCurrencyExchangeReturnsNull() throws Exception {
        CurrencyExchangeDto dto = createMockCurrencyExchangeDto();
        when(currencyExchangeService.saveOrUpdateCurrencyExchange(any(CurrencyExchangeDto.class)))
                .thenReturn(null);

        CurrencyExchangeDto result = controller.saveOrUpdateCurrencyExchange(dto);

        assertNull(result);
    }

    @Test
    void getCurrencyExchangRateComboListServiceFailureOnSecondCall() throws Exception {
        List<CurrencyExchangeDto> mockList = createMockCurrencyExchangeList();
        when(currencyExchangeService.getCurrencyExchangRateComboList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<CurrencyExchangeDto> result = controller.getCurrencyExchangRateComboList();
        assertNotNull(result);

        List<CurrencyExchangeDto> result2 = controller.getCurrencyExchangRateComboList();
        assertNotNull(result2);
        assertTrue(result2.isEmpty());
    }

    @Test
    void getCountryComboListServiceFailureOnSecondCall() throws Exception {
        List<IsoCountry> mockList = createMockIsoCountryList();
        when(currencyExchangeService.getCountryComboList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<IsoCountry> result = controller.getCountryComboList();
        assertNotNull(result);

        List<IsoCountry> result2 = controller.getCountryComboList();
        assertNotNull(result2);
        assertTrue(result2.isEmpty());
    }

    private List<CurrencyExchangeDto> createMockCurrencyExchangeList() {
        List<CurrencyExchangeDto> list = new ArrayList<>();
        CurrencyExchangeDto dto1 = new CurrencyExchangeDto();
        list.add(dto1);

        CurrencyExchangeDto dto2 = new CurrencyExchangeDto();
        list.add(dto2);

        return list;
    }

    private List<IsoCountry> createMockIsoCountryList() {
        List<IsoCountry> list = new ArrayList<>();
        IsoCountry country1 = new IsoCountry();
        list.add(country1);

        IsoCountry country2 = new IsoCountry();
        list.add(country2);

        return list;
    }

    private CurrencyExchangeDto createMockCurrencyExchangeDto() {
        CurrencyExchangeDto dto = new CurrencyExchangeDto();
        return dto;
    }
}
