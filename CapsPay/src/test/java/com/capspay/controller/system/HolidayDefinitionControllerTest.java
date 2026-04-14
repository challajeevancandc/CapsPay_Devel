package com.capspay.controller.system;

import com.capspay.dto.combo.HolidayDefinitionComboDto;
import com.capspay.dto.system.HolidayDefinitionDto;
import com.capspay.service.system.HolidayDefinitionService;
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
class HolidayDefinitionControllerTest {

    @Mock
    private HolidayDefinitionService holidayDefinitionService;

    @InjectMocks
    private HolidayDefinitionController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAllHolidayListSuccess() throws Exception {
        List<HolidayDefinitionDto> mockList = createMockHolidayDefinitionList();
        when(holidayDefinitionService.getAllHolidayDetails())
                .thenReturn(mockList);

        List<HolidayDefinitionDto> result = controller.getAllHolidayList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(holidayDefinitionService, times(1)).getAllHolidayDetails();
    }

    @Test
    void getAllHolidayListEmptyResult() throws Exception {
        when(holidayDefinitionService.getAllHolidayDetails())
                .thenReturn(Collections.emptyList());

        List<HolidayDefinitionDto> result = controller.getAllHolidayList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAllHolidayListThrowsException() throws Exception {
        when(holidayDefinitionService.getAllHolidayDetails())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getAllHolidayList());
    }

    @Test
    void saveOrUpdateHolidayDefinitionSuccess() throws Exception {
        HolidayDefinitionDto dto = createMockHolidayDefinitionDto();
        when(holidayDefinitionService.saveOrUpdateHolidayDefinition(any(HolidayDefinitionDto.class)))
                .thenReturn(dto);

        HolidayDefinitionDto result = controller.saveOrUpdateHolidayDefinition(dto);

        assertNotNull(result);
        verify(holidayDefinitionService, times(1)).saveOrUpdateHolidayDefinition(any(HolidayDefinitionDto.class));
    }

    @Test
    void saveOrUpdateHolidayDefinitionThrowsException() throws Exception {
        HolidayDefinitionDto dto = createMockHolidayDefinitionDto();
        when(holidayDefinitionService.saveOrUpdateHolidayDefinition(any(HolidayDefinitionDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateHolidayDefinition(dto));
    }

    @Test
    void getHolidayDefinitionComboListSuccess() throws Exception {
        List<HolidayDefinitionComboDto> mockList = createMockHolidayDefinitionComboList();
        when(holidayDefinitionService.getHolidayDefinitionComboList(anyString()))
                .thenReturn(mockList);

        List<HolidayDefinitionComboDto> result = controller.getHolidayDefinitionComboList("filter");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(holidayDefinitionService, times(1)).getHolidayDefinitionComboList(anyString());
    }

    @Test
    void getHolidayDefinitionComboListEmptyResult() throws Exception {
        when(holidayDefinitionService.getHolidayDefinitionComboList(anyString()))
                .thenReturn(Collections.emptyList());

        List<HolidayDefinitionComboDto> result = controller.getHolidayDefinitionComboList("filter");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getHolidayDefinitionComboListThrowsException() throws Exception {
        when(holidayDefinitionService.getHolidayDefinitionComboList(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getHolidayDefinitionComboList("filter"));
    }

    @Test
    void setHolidayDefinitionServiceTest() {
        HolidayDefinitionService newService = mock(HolidayDefinitionService.class);
        controller.setHolidayDefinitionService(newService);
        assertDoesNotThrow(() -> controller.setHolidayDefinitionService(newService));
    }

    @Test
    void getAllHolidayListReturnsNull() throws Exception {
        when(holidayDefinitionService.getAllHolidayDetails())
                .thenReturn(null);

        List<HolidayDefinitionDto> result = controller.getAllHolidayList();

        assertNull(result);
    }

    @Test
    void getHolidayDefinitionComboListReturnsNull() throws Exception {
        when(holidayDefinitionService.getHolidayDefinitionComboList(anyString()))
                .thenReturn(null);

        List<HolidayDefinitionComboDto> result = controller.getHolidayDefinitionComboList("filter");

        assertNull(result);
    }

    @Test
    void saveOrUpdateHolidayDefinitionWithNullDto() throws Exception {
        when(holidayDefinitionService.saveOrUpdateHolidayDefinition(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateHolidayDefinition(null));
    }

    @Test
    void getHolidayDefinitionComboListWithNullFilter() throws Exception {
        List<HolidayDefinitionComboDto> mockList = createMockHolidayDefinitionComboList();
        when(holidayDefinitionService.getHolidayDefinitionComboList(null))
                .thenReturn(mockList);

        List<HolidayDefinitionComboDto> result = controller.getHolidayDefinitionComboList(null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    private List<HolidayDefinitionDto> createMockHolidayDefinitionList() {
        List<HolidayDefinitionDto> list = new ArrayList<>();
        HolidayDefinitionDto dto1 = new HolidayDefinitionDto();
        list.add(dto1);

        HolidayDefinitionDto dto2 = new HolidayDefinitionDto();
        list.add(dto2);

        return list;
    }

    private List<HolidayDefinitionComboDto> createMockHolidayDefinitionComboList() {
        List<HolidayDefinitionComboDto> list = new ArrayList<>();
        HolidayDefinitionComboDto dto1 = new HolidayDefinitionComboDto();
        list.add(dto1);

        HolidayDefinitionComboDto dto2 = new HolidayDefinitionComboDto();
        list.add(dto2);

        return list;
    }

    private HolidayDefinitionDto createMockHolidayDefinitionDto() {
        HolidayDefinitionDto dto = new HolidayDefinitionDto();
        return dto;
    }
}
