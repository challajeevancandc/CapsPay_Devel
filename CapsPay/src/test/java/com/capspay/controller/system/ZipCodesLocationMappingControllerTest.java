package com.capspay.controller.system;

import com.capspay.dto.system.ZipCodesLocationMappingDto;
import com.capspay.service.system.ZipCodesLocationMappingService;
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
class ZipCodesLocationMappingControllerTest {

    @Mock
    private ZipCodesLocationMappingService zipCodesLocationMappingService;

    @InjectMocks
    private ZipCodesLocationMappingController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getZipCodesLocationListSuccess() throws Exception {
        Integer locationId = 1;
        List<ZipCodesLocationMappingDto> mockList = createMockZipCodesLocationList();
        when(zipCodesLocationMappingService.getZipCodesLocationList(locationId))
                .thenReturn(mockList);

        List<ZipCodesLocationMappingDto> result = controller.getZipCodesLocationList(locationId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(zipCodesLocationMappingService, times(1)).getZipCodesLocationList(locationId);
    }

    @Test
    void getZipCodesLocationListEmptyResult() throws Exception {
        Integer locationId = 1;
        when(zipCodesLocationMappingService.getZipCodesLocationList(locationId))
                .thenReturn(Collections.emptyList());

        List<ZipCodesLocationMappingDto> result = controller.getZipCodesLocationList(locationId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getZipCodesLocationListNullLocationId() throws Exception {
        List<ZipCodesLocationMappingDto> mockList = createMockZipCodesLocationList();
        when(zipCodesLocationMappingService.getZipCodesLocationList(null))
                .thenReturn(mockList);

        List<ZipCodesLocationMappingDto> result = controller.getZipCodesLocationList(null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getZipCodesLocationListThrowsException() throws Exception {
        Integer locationId = 1;
        when(zipCodesLocationMappingService.getZipCodesLocationList(locationId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getZipCodesLocationList(locationId));
    }

    @Test
    void saveOrUpdateZipCodesLocationSuccess() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("12345", "US");
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenReturn(dto);

        ZipCodesLocationMappingDto result = controller.saveOrUpdateZipCodesLocation(dto);

        assertNotNull(result);
        assertEquals("12345", result.getZipCode());
        verify(zipCodesLocationMappingService, times(1)).saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class));
    }

    @Test
    void saveOrUpdateZipCodesLocationInvalidUSZipCode() {
        ZipCodesLocationMappingDto dto = createMockDto("123456", "US");

        Exception exception = assertThrows(Exception.class,
            () -> controller.saveOrUpdateZipCodesLocation(dto));

        assertTrue(exception.getMessage().contains("US Zip code should only be digits and not more than 5 digits"));
    }

    @Test
    void saveOrUpdateZipCodesLocationInvalidUSZipCodeWithLetters() {
        ZipCodesLocationMappingDto dto = createMockDto("12A45", "US");

        Exception exception = assertThrows(Exception.class,
            () -> controller.saveOrUpdateZipCodesLocation(dto));

        assertTrue(exception.getMessage().contains("US Zip code should only be digits and not more than 5 digits"));
    }

    @Test
    void saveOrUpdateZipCodesLocationValidUSZipCode1Digit() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("1", "US");
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenReturn(dto);

        ZipCodesLocationMappingDto result = controller.saveOrUpdateZipCodesLocation(dto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateZipCodesLocationValidUSZipCode5Digits() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("99999", "US");
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenReturn(dto);

        ZipCodesLocationMappingDto result = controller.saveOrUpdateZipCodesLocation(dto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateZipCodesLocationNonUSCountry() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("M5H2N2", "CA");
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenReturn(dto);

        ZipCodesLocationMappingDto result = controller.saveOrUpdateZipCodesLocation(dto);

        assertNotNull(result);
        assertEquals("M5H2N2", result.getZipCode());
    }

    @Test
    void saveOrUpdateZipCodesLocationNullCountry() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("12345", null);
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenReturn(dto);

        ZipCodesLocationMappingDto result = controller.saveOrUpdateZipCodesLocation(dto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateZipCodesLocationEmptyCountry() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("12345", "");
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenReturn(dto);

        ZipCodesLocationMappingDto result = controller.saveOrUpdateZipCodesLocation(dto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateZipCodesLocationUSLowerCase() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("12345", "us");
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenReturn(dto);

        ZipCodesLocationMappingDto result = controller.saveOrUpdateZipCodesLocation(dto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateZipCodesLocationServiceThrowsException() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("12345", "US");
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateZipCodesLocation(dto));
    }

    @Test
    void getZipCodesLocationListReturnsNull() throws Exception {
        Integer locationId = 1;
        when(zipCodesLocationMappingService.getZipCodesLocationList(locationId))
                .thenReturn(null);

        List<ZipCodesLocationMappingDto> result = controller.getZipCodesLocationList(locationId);

        assertNull(result);
    }

    @Test
    void getZipCodesLocationListWithZeroLocationId() throws Exception {
        Integer locationId = 0;
        List<ZipCodesLocationMappingDto> mockList = createMockZipCodesLocationList();
        when(zipCodesLocationMappingService.getZipCodesLocationList(locationId))
                .thenReturn(mockList);

        List<ZipCodesLocationMappingDto> result = controller.getZipCodesLocationList(locationId);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateZipCodesLocationUSZipCodeWithSpecialCharacters() {
        ZipCodesLocationMappingDto dto = createMockDto("123-45", "US");

        Exception exception = assertThrows(Exception.class,
            () -> controller.saveOrUpdateZipCodesLocation(dto));

        assertTrue(exception.getMessage().contains("US Zip code should only be digits and not more than 5 digits"));
    }

    @Test
    void saveOrUpdateZipCodesLocationUSZipCodeEmpty() {
        ZipCodesLocationMappingDto dto = createMockDto("", "US");

        Exception exception = assertThrows(Exception.class,
            () -> controller.saveOrUpdateZipCodesLocation(dto));

        assertTrue(exception.getMessage().contains("US Zip code should only be digits and not more than 5 digits"));
    }

    @Test
    void getZipCodesLocationListWithNegativeLocationId() throws Exception {
        Integer locationId = -1;
        when(zipCodesLocationMappingService.getZipCodesLocationList(locationId))
                .thenReturn(Collections.emptyList());

        List<ZipCodesLocationMappingDto> result = controller.getZipCodesLocationList(locationId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getZipCodesLocationListMultipleCalls() throws Exception {
        Integer locationId = 1;
        List<ZipCodesLocationMappingDto> mockList = createMockZipCodesLocationList();
        when(zipCodesLocationMappingService.getZipCodesLocationList(locationId))
                .thenReturn(mockList);

        controller.getZipCodesLocationList(locationId);
        controller.getZipCodesLocationList(locationId);

        verify(zipCodesLocationMappingService, times(2)).getZipCodesLocationList(locationId);
    }

    @Test
    void saveOrUpdateZipCodesLocationMultipleCalls() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("12345", "US");
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateZipCodesLocation(dto);
        controller.saveOrUpdateZipCodesLocation(dto);

        verify(zipCodesLocationMappingService, times(2)).saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class));
    }

    @Test
    void getZipCodesLocationListThrowsNullPointerException() throws Exception {
        Integer locationId = 1;
        when(zipCodesLocationMappingService.getZipCodesLocationList(locationId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getZipCodesLocationList(locationId));
    }

    @Test
    void saveOrUpdateZipCodesLocationUSMixedCase() throws Exception {
        ZipCodesLocationMappingDto dto = createMockDto("12345", "Us");
        when(zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(any(ZipCodesLocationMappingDto.class)))
                .thenReturn(dto);

        ZipCodesLocationMappingDto result = controller.saveOrUpdateZipCodesLocation(dto);

        assertNotNull(result);
    }

    private List<ZipCodesLocationMappingDto> createMockZipCodesLocationList() {
        List<ZipCodesLocationMappingDto> list = new ArrayList<>();
        ZipCodesLocationMappingDto dto1 = new ZipCodesLocationMappingDto();
        dto1.setZipCode("12345");
        dto1.setCountry("US");
        list.add(dto1);

        ZipCodesLocationMappingDto dto2 = new ZipCodesLocationMappingDto();
        dto2.setZipCode("67890");
        dto2.setCountry("US");
        list.add(dto2);

        return list;
    }

    private ZipCodesLocationMappingDto createMockDto(String zipCode, String country) {
        ZipCodesLocationMappingDto dto = new ZipCodesLocationMappingDto();
        dto.setZipCode(zipCode);
        dto.setCountry(country);
        return dto;
    }
}
