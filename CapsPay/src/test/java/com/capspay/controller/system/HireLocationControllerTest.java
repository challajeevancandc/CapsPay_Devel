package com.capspay.controller.system;

import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.system.HireLocationDto;
import com.capspay.service.system.HireLocationService;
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
class HireLocationControllerTest {

    @Mock
    private HireLocationService hireLocationService;

    @InjectMocks
    private HireLocationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getHireLocationsListSuccess() throws Exception {
        List<HireLocationDto> mockList = createMockHireLocationList();
        when(hireLocationService.getAllHireLocationsDetails())
                .thenReturn(mockList);

        List<HireLocationDto> result = controller.getHireLocationsList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(hireLocationService, times(1)).getAllHireLocationsDetails();
    }

    @Test
    void getHireLocationsListEmptyResult() throws Exception {
        when(hireLocationService.getAllHireLocationsDetails())
                .thenReturn(Collections.emptyList());

        List<HireLocationDto> result = controller.getHireLocationsList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getHireLocationsListThrowsException() throws Exception {
        when(hireLocationService.getAllHireLocationsDetails())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getHireLocationsList());
    }

    @Test
    void saveOrUpdateHireLocationSuccess() throws Exception {
        HireLocationDto mockDto = new HireLocationDto();
        mockDto.setHireLocationId(1);
        when(hireLocationService.saveOrUpdateHireLocation(any(HireLocationDto.class)))
                .thenReturn(mockDto);

        HireLocationDto result = controller.saveOrUpdateHireLocation(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getHireLocationId());
        verify(hireLocationService, times(1)).saveOrUpdateHireLocation(any(HireLocationDto.class));
    }

    @Test
    void saveOrUpdateHireLocationThrowsException() throws Exception {
        HireLocationDto mockDto = new HireLocationDto();
        when(hireLocationService.saveOrUpdateHireLocation(any(HireLocationDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateHireLocation(mockDto));
    }

    @Test
    void getHireLocationComboListSuccess() throws Exception {
        List<HireLocationComboDto> mockList = createMockHireLocationComboList();
        when(hireLocationService.getHireLocationComboList(anyString()))
                .thenReturn(mockList);

        List<HireLocationComboDto> result = controller.getHireLocationComboList("ALL");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(hireLocationService, times(1)).getHireLocationComboList(anyString());
    }

    @Test
    void getHireLocationComboListEmptyResult() throws Exception {
        when(hireLocationService.getHireLocationComboList(anyString()))
                .thenReturn(Collections.emptyList());

        List<HireLocationComboDto> result = controller.getHireLocationComboList("NONE");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getHireLocationComboListForTimecardSuccess() throws Exception {
        List<HireLocationComboDto> mockList = createMockHireLocationComboList();
        when(hireLocationService.getHireLocationComboListForTimecard(anyInt(), anyInt(), anyInt(), anyString()))
                .thenReturn(mockList);

        List<HireLocationComboDto> result = controller.getHireLocationComboListForTimecard(1, 1, 1, "1");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(hireLocationService, times(1)).getHireLocationComboListForTimecard(anyInt(), anyInt(), anyInt(), anyString());
    }

    @Test
    void getHireLocationComboListForTimecardThrowsException() throws Exception {
        when(hireLocationService.getHireLocationComboListForTimecard(anyInt(), anyInt(), anyInt(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getHireLocationComboListForTimecard(1, 1, 1, "1"));
    }

    @Test
    void setHireLocationServiceTest() {
        HireLocationService newService = mock(HireLocationService.class);
        assertDoesNotThrow(() -> controller.setHireLocationService(newService));
    }

    private List<HireLocationDto> createMockHireLocationList() {
        List<HireLocationDto> list = new ArrayList<>();
        HireLocationDto dto1 = new HireLocationDto();
        dto1.setHireLocationId(1);
        list.add(dto1);

        HireLocationDto dto2 = new HireLocationDto();
        dto2.setHireLocationId(2);
        list.add(dto2);

        return list;
    }

    private List<HireLocationComboDto> createMockHireLocationComboList() {
        List<HireLocationComboDto> list = new ArrayList<>();
        list.add(new HireLocationComboDto());
        list.add(new HireLocationComboDto());
        return list;
    }
}
