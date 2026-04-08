package com.capspay.controller.system;

import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.service.system.LocationService;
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
class LocationControllerTest {

    @Mock
    private LocationService locationService;

    @InjectMocks
    private LocationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAllLocationValuesSuccess() throws Exception {
        List<LocationDto> mockList = createMockLocationList();
        when(locationService.getAllLocationDetails())
                .thenReturn(mockList);

        List<LocationDto> result = controller.getAllLocationValues();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(locationService, times(1)).getAllLocationDetails();
    }

    @Test
    void getAllLocationValuesEmptyResult() throws Exception {
        when(locationService.getAllLocationDetails())
                .thenReturn(Collections.emptyList());

        List<LocationDto> result = controller.getAllLocationValues();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAllLocationValuesThrowsException() throws Exception {
        when(locationService.getAllLocationDetails())
                .thenThrow(new RuntimeException("Service error"));

        List<LocationDto> result = controller.getAllLocationValues();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateLocationSuccess() throws Exception {
        LocationDto mockDto = new LocationDto();
        mockDto.setLocationId(1);
        when(locationService.saveOrUpdateLocation(any(LocationDto.class)))
                .thenReturn(mockDto);

        LocationDto result = controller.saveOrUpdateLocation(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getLocationId());
        verify(locationService, times(1)).saveOrUpdateLocation(any(LocationDto.class));
    }

    @Test
    void saveOrUpdateLocationThrowsException() throws Exception {
        LocationDto mockDto = new LocationDto();
        when(locationService.saveOrUpdateLocation(any(LocationDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateLocation(mockDto));
    }

    @Test
    void getLocationComboListSuccess() throws Exception {
        List<LocationComboDto> mockList = createMockLocationComboList();
        when(locationService.getLocationComboList(anyString()))
                .thenReturn(mockList);

        List<LocationComboDto> result = controller.getLocationComboList("ALL");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(locationService, times(1)).getLocationComboList(anyString());
    }

    @Test
    void getLocationComboListEmptyResult() throws Exception {
        when(locationService.getLocationComboList(anyString()))
                .thenReturn(Collections.emptyList());

        List<LocationComboDto> result = controller.getLocationComboList("NONE");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getLocationComboListThrowsException() throws Exception {
        when(locationService.getLocationComboList(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getLocationComboList("ALL"));
    }

    @Test
    void setLocationServiceTest() {
        LocationService newService = mock(LocationService.class);
        assertDoesNotThrow(() -> controller.setLocationService(newService));
    }

    private List<LocationDto> createMockLocationList() {
        List<LocationDto> list = new ArrayList<>();
        LocationDto dto1 = new LocationDto();
        dto1.setLocationId(1);
        list.add(dto1);

        LocationDto dto2 = new LocationDto();
        dto2.setLocationId(2);
        list.add(dto2);

        return list;
    }

    private List<LocationComboDto> createMockLocationComboList() {
        List<LocationComboDto> list = new ArrayList<>();
        list.add(new LocationComboDto());
        list.add(new LocationComboDto());
        return list;
    }
}
