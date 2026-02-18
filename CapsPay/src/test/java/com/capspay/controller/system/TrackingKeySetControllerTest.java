package com.capspay.controller.system;

import com.capspay.dto.combo.TrackingKeySetComboDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.service.system.TrackingKeySetService;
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
class TrackingKeySetControllerTest {

    @Mock
    private TrackingKeySetService trackingKeySetService;

    @InjectMocks
    private TrackingKeySetController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getTrackingKeySetListSuccess() throws Exception {
        List<TrackingKeySetDto> mockList = createMockTrackingKeySetList();
        when(trackingKeySetService.getTrackingKeySetList())
                .thenReturn(mockList);

        List<TrackingKeySetDto> result = controller.getTrackingKeySetList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(trackingKeySetService, times(1)).getTrackingKeySetList();
    }

    @Test
    void getTrackingKeySetListEmptyResult() throws Exception {
        when(trackingKeySetService.getTrackingKeySetList())
                .thenReturn(Collections.emptyList());

        List<TrackingKeySetDto> result = controller.getTrackingKeySetList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTrackingKeySetListThrowsException() throws Exception {
        when(trackingKeySetService.getTrackingKeySetList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTrackingKeySetList());
    }

    @Test
    void saveOrUpdateTrackingKeySetSuccess() throws Exception {
        TrackingKeySetDto dto = createMockTrackingKeySetDto();
        when(trackingKeySetService.saveOrUpdateTrackingKeySet(any(TrackingKeySetDto.class)))
                .thenReturn(dto);

        TrackingKeySetDto result = controller.saveOrUpdateTrackingKeySet(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(trackingKeySetService, times(1)).saveOrUpdateTrackingKeySet(any(TrackingKeySetDto.class));
    }

    @Test
    void saveOrUpdateTrackingKeySetThrowsException() throws Exception {
        TrackingKeySetDto dto = createMockTrackingKeySetDto();
        when(trackingKeySetService.saveOrUpdateTrackingKeySet(any(TrackingKeySetDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateTrackingKeySet(dto));
    }

    @Test
    void getCurrentTrackingKeySetDetailByTrackingKeySetIdSuccess() throws Exception {
        List<TrackingKeySetDto> mockList = createMockTrackingKeySetList();
        when(trackingKeySetService.getCurrentTrackingKeySetDetailByTrackingKeySetId(anyInt()))
                .thenReturn(mockList);

        List<TrackingKeySetDto> result = controller.getCurrentTrackingKeySetDetailByTrackingKeySetId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(trackingKeySetService, times(1)).getCurrentTrackingKeySetDetailByTrackingKeySetId(anyInt());
    }

    @Test
    void getCurrentTrackingKeySetDetailByTrackingKeySetIdEmptyResult() throws Exception {
        when(trackingKeySetService.getCurrentTrackingKeySetDetailByTrackingKeySetId(anyInt()))
                .thenReturn(Collections.emptyList());

        List<TrackingKeySetDto> result = controller.getCurrentTrackingKeySetDetailByTrackingKeySetId(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCurrentTrackingKeySetDetailByTrackingKeySetIdThrowsException() throws Exception {
        when(trackingKeySetService.getCurrentTrackingKeySetDetailByTrackingKeySetId(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getCurrentTrackingKeySetDetailByTrackingKeySetId(1));
    }

    @Test
    void getTrackingKeySetComboListSuccess() throws Exception {
        List<TrackingKeySetComboDto> mockList = createMockTrackingKeySetComboList();
        when(trackingKeySetService.getTrackingKeySetComboList())
                .thenReturn(mockList);

        List<TrackingKeySetComboDto> result = controller.getTrackingKeySetComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(trackingKeySetService, times(1)).getTrackingKeySetComboList();
    }

    @Test
    void getTrackingKeySetComboListEmptyResult() throws Exception {
        when(trackingKeySetService.getTrackingKeySetComboList())
                .thenReturn(Collections.emptyList());

        List<TrackingKeySetComboDto> result = controller.getTrackingKeySetComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTrackingKeySetComboListThrowsException() throws Exception {
        when(trackingKeySetService.getTrackingKeySetComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTrackingKeySetComboList());
    }

    @Test
    void setTrackingKeySetServiceTest() {
        TrackingKeySetService newService = mock(TrackingKeySetService.class);
        controller.setTrackingKeySetService(newService);
        assertDoesNotThrow(() -> controller.setTrackingKeySetService(newService));
    }

    @Test
    void getTrackingKeySetListReturnsNull() throws Exception {
        when(trackingKeySetService.getTrackingKeySetList())
                .thenReturn(null);

        List<TrackingKeySetDto> result = controller.getTrackingKeySetList();

        assertNull(result);
    }

    @Test
    void saveOrUpdateTrackingKeySetWithNullDto() throws Exception {
        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateTrackingKeySet(null));
    }

    @Test
    void getCurrentTrackingKeySetDetailByTrackingKeySetIdReturnsNull() throws Exception {
        when(trackingKeySetService.getCurrentTrackingKeySetDetailByTrackingKeySetId(anyInt()))
                .thenReturn(null);

        List<TrackingKeySetDto> result = controller.getCurrentTrackingKeySetDetailByTrackingKeySetId(1);

        assertNull(result);
    }

    @Test
    void getTrackingKeySetComboListReturnsNull() throws Exception {
        when(trackingKeySetService.getTrackingKeySetComboList())
                .thenReturn(null);

        List<TrackingKeySetComboDto> result = controller.getTrackingKeySetComboList();

        assertNull(result);
    }

    private List<TrackingKeySetDto> createMockTrackingKeySetList() {
        List<TrackingKeySetDto> list = new ArrayList<>();
        TrackingKeySetDto dto1 = new TrackingKeySetDto();
        list.add(dto1);

        TrackingKeySetDto dto2 = new TrackingKeySetDto();
        list.add(dto2);

        return list;
    }

    private List<TrackingKeySetComboDto> createMockTrackingKeySetComboList() {
        List<TrackingKeySetComboDto> list = new ArrayList<>();
        TrackingKeySetComboDto dto1 = new TrackingKeySetComboDto();
        list.add(dto1);

        TrackingKeySetComboDto dto2 = new TrackingKeySetComboDto();
        list.add(dto2);

        return list;
    }

    private TrackingKeySetDto createMockTrackingKeySetDto() {
        TrackingKeySetDto dto = new TrackingKeySetDto();
        return dto;
    }
}
