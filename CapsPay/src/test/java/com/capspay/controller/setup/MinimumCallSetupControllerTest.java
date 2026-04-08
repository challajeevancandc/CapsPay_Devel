package com.capspay.controller.setup;

import com.capspay.dto.setup.MinimumCallSetupDto;
import com.capspay.service.setup.MinimumCallSetupService;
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
class MinimumCallSetupControllerTest {

    @Mock
    private MinimumCallSetupService minimumCallSetupService;

    @InjectMocks
    private MinimumCallSetupController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getMinimumCallSetupListSuccess() throws Exception {
        List<MinimumCallSetupDto> mockList = createMockMinimumCallSetupList();
        when(minimumCallSetupService.getMinimumCallSetupList(anyInt()))
                .thenReturn(mockList);

        List<MinimumCallSetupDto> result = controller.getMinimumCallSetupList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(minimumCallSetupService, times(1)).getMinimumCallSetupList(anyInt());
    }

    @Test
    void getMinimumCallSetupListEmptyResult() throws Exception {
        when(minimumCallSetupService.getMinimumCallSetupList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<MinimumCallSetupDto> result = controller.getMinimumCallSetupList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMinimumCallSetupListThrowsException() throws Exception {
        when(minimumCallSetupService.getMinimumCallSetupList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getMinimumCallSetupList(1));
    }

    @Test
    void saveOrUpdateMinimumCallSetupSuccess() throws Exception {
        MinimumCallSetupDto dto = createMockMinimumCallSetupDto();
        when(minimumCallSetupService.saveOrUpdateMinimumCallSetup(any(MinimumCallSetupDto.class)))
                .thenReturn(dto);

        MinimumCallSetupDto result = controller.saveOrUpdateMinimumCallSetup(dto);

        assertNotNull(result);
        verify(minimumCallSetupService, times(1)).saveOrUpdateMinimumCallSetup(any(MinimumCallSetupDto.class));
    }

    @Test
    void saveOrUpdateMinimumCallSetupThrowsException() throws Exception {
        MinimumCallSetupDto dto = createMockMinimumCallSetupDto();
        when(minimumCallSetupService.saveOrUpdateMinimumCallSetup(any(MinimumCallSetupDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateMinimumCallSetup(dto));
    }

    @Test
    void deleteMinCallSetupSuccess() throws Exception {
        List<MinimumCallSetupDto> mockList = createMockMinimumCallSetupList();
        when(minimumCallSetupService.deleteMinCallSetup(anyList()))
                .thenReturn("Success");

        String result = controller.deleteMinCallSetup(mockList);

        assertNotNull(result);
        verify(minimumCallSetupService, times(1)).deleteMinCallSetup(anyList());
    }

    @Test
    void deleteMinCallSetupThrowsException() throws Exception {
        List<MinimumCallSetupDto> mockList = createMockMinimumCallSetupList();
        when(minimumCallSetupService.deleteMinCallSetup(anyList()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.deleteMinCallSetup(mockList));
    }

    @Test
    void getMinimumCallSetupListReturnsNull() throws Exception {
        when(minimumCallSetupService.getMinimumCallSetupList(anyInt()))
                .thenReturn(null);

        List<MinimumCallSetupDto> result = controller.getMinimumCallSetupList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateMinimumCallSetupWithNullDto() throws Exception {
        when(minimumCallSetupService.saveOrUpdateMinimumCallSetup(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateMinimumCallSetup(null));
    }

    @Test
    void deleteMinCallSetupWithEmptyList() throws Exception {
        when(minimumCallSetupService.deleteMinCallSetup(anyList()))
                .thenReturn("No items to delete");

        String result = controller.deleteMinCallSetup(Collections.emptyList());

        assertNotNull(result);
    }

    @Test
    void deleteMinCallSetupWithNullList() throws Exception {
        when(minimumCallSetupService.deleteMinCallSetup(null))
                .thenThrow(new IllegalArgumentException("List cannot be null"));

        assertThrows(Exception.class, () -> controller.deleteMinCallSetup(null));
    }

    private List<MinimumCallSetupDto> createMockMinimumCallSetupList() {
        List<MinimumCallSetupDto> list = new ArrayList<>();
        MinimumCallSetupDto dto1 = new MinimumCallSetupDto();
        list.add(dto1);

        MinimumCallSetupDto dto2 = new MinimumCallSetupDto();
        list.add(dto2);

        return list;
    }

    private MinimumCallSetupDto createMockMinimumCallSetupDto() {
        MinimumCallSetupDto dto = new MinimumCallSetupDto();
        return dto;
    }
}
