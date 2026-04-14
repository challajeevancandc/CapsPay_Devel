package com.capspay.controller.rules;

import com.capspay.dto.combo.NightPremiumComboDto;
import com.capspay.dto.rules.NightPremiumDto;
import com.capspay.service.rules.NightPremiumService;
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
class NightPremiumControllerTest {

    @Mock
    private NightPremiumService nightPremiumService;

    @InjectMocks
    private NightPremiumController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getNightPremiumListSuccess() throws Exception {
        List<NightPremiumDto> mockList = createMockNightPremiumList();
        when(nightPremiumService.getNightPremiumList())
                .thenReturn(mockList);

        List<NightPremiumDto> result = controller.getNightPremiumList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(nightPremiumService, times(1)).getNightPremiumList();
    }

    @Test
    void getNightPremiumListEmptyResult() throws Exception {
        when(nightPremiumService.getNightPremiumList())
                .thenReturn(Collections.emptyList());

        List<NightPremiumDto> result = controller.getNightPremiumList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getNightPremiumListThrowsException() throws Exception {
        when(nightPremiumService.getNightPremiumList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getNightPremiumList());
    }

    @Test
    void saveOrUpdateNightPremiumSuccess() throws Exception {
        NightPremiumDto dto = createMockNightPremiumDto();
        when(nightPremiumService.saveOrUpdateNightPremium(any(NightPremiumDto.class)))
                .thenReturn(dto);

        NightPremiumDto result = controller.saveOrUpdateNightPremium(dto);

        assertNotNull(result);
        verify(nightPremiumService, times(1)).saveOrUpdateNightPremium(any(NightPremiumDto.class));
    }

    @Test
    void saveOrUpdateNightPremiumThrowsException() throws Exception {
        NightPremiumDto dto = createMockNightPremiumDto();
        when(nightPremiumService.saveOrUpdateNightPremium(any(NightPremiumDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateNightPremium(dto));
    }

    @Test
    void getNightPremiumComboListSuccess() throws Exception {
        List<NightPremiumComboDto> mockList = createMockNightPremiumComboList();
        when(nightPremiumService.getNightPremiumComboList())
                .thenReturn(mockList);

        List<NightPremiumComboDto> result = controller.getNightPremiumComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(nightPremiumService, times(1)).getNightPremiumComboList();
    }

    @Test
    void getNightPremiumComboListEmptyResult() throws Exception {
        when(nightPremiumService.getNightPremiumComboList())
                .thenReturn(Collections.emptyList());

        List<NightPremiumComboDto> result = controller.getNightPremiumComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getNightPremiumComboListThrowsException() throws Exception {
        when(nightPremiumService.getNightPremiumComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getNightPremiumComboList());
    }

    @Test
    void setNightPremiumServiceTest() {
        NightPremiumService newService = mock(NightPremiumService.class);
        controller.setNightPremiumService(newService);
        assertDoesNotThrow(() -> controller.setNightPremiumService(newService));
    }

    @Test
    void getNightPremiumListReturnsNull() throws Exception {
        when(nightPremiumService.getNightPremiumList())
                .thenReturn(null);

        List<NightPremiumDto> result = controller.getNightPremiumList();

        assertNull(result);
    }

    @Test
    void getNightPremiumComboListReturnsNull() throws Exception {
        when(nightPremiumService.getNightPremiumComboList())
                .thenReturn(null);

        List<NightPremiumComboDto> result = controller.getNightPremiumComboList();

        assertNull(result);
    }

    @Test
    void getNightPremiumListMultipleCalls() throws Exception {
        List<NightPremiumDto> mockList = createMockNightPremiumList();
        when(nightPremiumService.getNightPremiumList())
                .thenReturn(mockList);

        controller.getNightPremiumList();
        controller.getNightPremiumList();

        verify(nightPremiumService, times(2)).getNightPremiumList();
    }

    @Test
    void saveOrUpdateNightPremiumMultipleCalls() throws Exception {
        NightPremiumDto dto = createMockNightPremiumDto();
        when(nightPremiumService.saveOrUpdateNightPremium(any(NightPremiumDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateNightPremium(dto);
        controller.saveOrUpdateNightPremium(dto);

        verify(nightPremiumService, times(2)).saveOrUpdateNightPremium(any(NightPremiumDto.class));
    }

    @Test
    void getNightPremiumComboListMultipleCalls() throws Exception {
        List<NightPremiumComboDto> mockList = createMockNightPremiumComboList();
        when(nightPremiumService.getNightPremiumComboList())
                .thenReturn(mockList);

        controller.getNightPremiumComboList();
        controller.getNightPremiumComboList();

        verify(nightPremiumService, times(2)).getNightPremiumComboList();
    }

    @Test
    void setNightPremiumServiceWithNull() {
        assertDoesNotThrow(() -> controller.setNightPremiumService(null));
    }

    @Test
    void getNightPremiumListThrowsNullPointerException() throws Exception {
        when(nightPremiumService.getNightPremiumList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getNightPremiumList());
    }

    @Test
    void saveOrUpdateNightPremiumThrowsNullPointerException() throws Exception {
        NightPremiumDto dto = createMockNightPremiumDto();
        when(nightPremiumService.saveOrUpdateNightPremium(any(NightPremiumDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateNightPremium(dto));
    }

    @Test
    void getNightPremiumComboListThrowsNullPointerException() throws Exception {
        when(nightPremiumService.getNightPremiumComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getNightPremiumComboList());
    }

    @Test
    void getNightPremiumListWithSingleItem() throws Exception {
        List<NightPremiumDto> singleList = new ArrayList<>();
        NightPremiumDto dto = new NightPremiumDto();
        singleList.add(dto);

        when(nightPremiumService.getNightPremiumList())
                .thenReturn(singleList);

        List<NightPremiumDto> result = controller.getNightPremiumList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getNightPremiumComboListWithSingleItem() throws Exception {
        List<NightPremiumComboDto> singleList = new ArrayList<>();
        NightPremiumComboDto dto = new NightPremiumComboDto();
        singleList.add(dto);

        when(nightPremiumService.getNightPremiumComboList())
                .thenReturn(singleList);

        List<NightPremiumComboDto> result = controller.getNightPremiumComboList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateNightPremiumReturnsNull() throws Exception {
        NightPremiumDto dto = createMockNightPremiumDto();
        when(nightPremiumService.saveOrUpdateNightPremium(any(NightPremiumDto.class)))
                .thenReturn(null);

        NightPremiumDto result = controller.saveOrUpdateNightPremium(dto);

        assertNull(result);
    }

    @Test
    void getNightPremiumListServiceFailureOnSecondCall() throws Exception {
        List<NightPremiumDto> mockList = createMockNightPremiumList();
        when(nightPremiumService.getNightPremiumList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<NightPremiumDto> result = controller.getNightPremiumList();
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getNightPremiumList());
    }

    @Test
    void getNightPremiumComboListServiceFailureOnSecondCall() throws Exception {
        List<NightPremiumComboDto> mockList = createMockNightPremiumComboList();
        when(nightPremiumService.getNightPremiumComboList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<NightPremiumComboDto> result = controller.getNightPremiumComboList();
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getNightPremiumComboList());
    }

    @Test
    void getNightPremiumListThrowsIllegalArgumentException() throws Exception {
        when(nightPremiumService.getNightPremiumList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getNightPremiumList());
    }

    @Test
    void getNightPremiumComboListThrowsIllegalArgumentException() throws Exception {
        when(nightPremiumService.getNightPremiumComboList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getNightPremiumComboList());
    }

    @Test
    void saveOrUpdateNightPremiumWithNullDto() throws Exception {
        when(nightPremiumService.saveOrUpdateNightPremium(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateNightPremium(null));
    }

    @Test
    void getNightPremiumListVerifyServiceCalled() throws Exception {
        List<NightPremiumDto> mockList = createMockNightPremiumList();
        when(nightPremiumService.getNightPremiumList())
                .thenReturn(mockList);

        controller.getNightPremiumList();

        verify(nightPremiumService, atLeastOnce()).getNightPremiumList();
    }

    private List<NightPremiumDto> createMockNightPremiumList() {
        List<NightPremiumDto> list = new ArrayList<>();
        NightPremiumDto dto1 = new NightPremiumDto();
        list.add(dto1);

        NightPremiumDto dto2 = new NightPremiumDto();
        list.add(dto2);

        return list;
    }

    private List<NightPremiumComboDto> createMockNightPremiumComboList() {
        List<NightPremiumComboDto> list = new ArrayList<>();
        NightPremiumComboDto dto1 = new NightPremiumComboDto();
        list.add(dto1);

        NightPremiumComboDto dto2 = new NightPremiumComboDto();
        list.add(dto2);

        return list;
    }

    private NightPremiumDto createMockNightPremiumDto() {
        NightPremiumDto dto = new NightPremiumDto();
        return dto;
    }
}
