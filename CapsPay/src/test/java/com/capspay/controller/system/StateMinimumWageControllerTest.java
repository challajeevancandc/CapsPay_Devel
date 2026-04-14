package com.capspay.controller.system;

import com.capspay.dto.system.StateMinimumWageDto;
import com.capspay.service.system.StateMinimumWageService;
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
class StateMinimumWageControllerTest {

    @Mock
    private StateMinimumWageService stateMinimumWageService;

    @InjectMocks
    private StateMinimumWageController controller;

    @Test
    void getStateMinimumWageListSuccess() throws Exception {
        List<StateMinimumWageDto> mockList = createMockStateMinimumWageList();
        when(stateMinimumWageService.getStateMinimumWageList(anyInt()))
                .thenReturn(mockList);

        List<StateMinimumWageDto> result = controller.getStateMinimumWageList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(stateMinimumWageService, times(1)).getStateMinimumWageList(1);
    }

    @Test
    void getStateMinimumWageListWithNullFlag() throws Exception {
        List<StateMinimumWageDto> mockList = createMockStateMinimumWageList();
        when(stateMinimumWageService.getStateMinimumWageList(isNull()))
                .thenReturn(mockList);

        List<StateMinimumWageDto> result = controller.getStateMinimumWageList(null);

        assertNotNull(result);
        verify(stateMinimumWageService).getStateMinimumWageList(isNull());
    }

    @Test
    void getStateMinimumWageListReturnsEmpty() throws Exception {
        when(stateMinimumWageService.getStateMinimumWageList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<StateMinimumWageDto> result = controller.getStateMinimumWageList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getStateMinimumWageListThrowsException() throws Exception {
        when(stateMinimumWageService.getStateMinimumWageList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getStateMinimumWageList(1));
    }

    @Test
    void saveOrUpdateStateMinimumWageSuccess() throws Exception {
        StateMinimumWageDto inputDto = createMockStateMinimumWageDto();
        StateMinimumWageDto savedDto = createMockStateMinimumWageDto();
        savedDto.setStateMinimumWageId(1);

        when(stateMinimumWageService.saveOrUpdateStateMinimumWage(any(StateMinimumWageDto.class)))
                .thenReturn(savedDto);

        StateMinimumWageDto result = controller.saveOrUpdateStateMinimumWage(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getStateMinimumWageId());
        verify(stateMinimumWageService, times(1)).saveOrUpdateStateMinimumWage(any(StateMinimumWageDto.class));
    }

    @Test
    void saveOrUpdateStateMinimumWageWithNewRecord() throws Exception {
        StateMinimumWageDto inputDto = createMockStateMinimumWageDto();
        inputDto.setStateMinimumWageId(null);

        when(stateMinimumWageService.saveOrUpdateStateMinimumWage(any(StateMinimumWageDto.class)))
                .thenReturn(inputDto);

        StateMinimumWageDto result = controller.saveOrUpdateStateMinimumWage(inputDto);

        assertNotNull(result);
        verify(stateMinimumWageService).saveOrUpdateStateMinimumWage(any(StateMinimumWageDto.class));
    }

    @Test
    void saveOrUpdateStateMinimumWageThrowsException() throws Exception {
        StateMinimumWageDto inputDto = createMockStateMinimumWageDto();
        when(stateMinimumWageService.saveOrUpdateStateMinimumWage(any(StateMinimumWageDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(Exception.class, () ->
                controller.saveOrUpdateStateMinimumWage(inputDto));
    }

    @Test
    void getStateMinimumWageListWithShowAll() throws Exception {
        List<StateMinimumWageDto> mockList = createMockStateMinimumWageList();
        when(stateMinimumWageService.getStateMinimumWageList(eq(1)))
                .thenReturn(mockList);

        List<StateMinimumWageDto> result = controller.getStateMinimumWageList(1);

        assertNotNull(result);
        verify(stateMinimumWageService).getStateMinimumWageList(1);
    }

    @Test
    void saveOrUpdateStateMinimumWageWithNullValues() throws Exception {
        StateMinimumWageDto inputDto = new StateMinimumWageDto();
        when(stateMinimumWageService.saveOrUpdateStateMinimumWage(any(StateMinimumWageDto.class)))
                .thenReturn(inputDto);

        StateMinimumWageDto result = controller.saveOrUpdateStateMinimumWage(inputDto);

        assertNotNull(result);
    }

    @Test
    void getStateMinimumWageListMultipleCalls() throws Exception {
        List<StateMinimumWageDto> mockList = createMockStateMinimumWageList();
        when(stateMinimumWageService.getStateMinimumWageList(anyInt()))
                .thenReturn(mockList);

        controller.getStateMinimumWageList(0);
        controller.getStateMinimumWageList(1);
        controller.getStateMinimumWageList(null);

        verify(stateMinimumWageService, times(3)).getStateMinimumWageList(any());
    }

    @Test
    void saveOrUpdateStateMinimumWageServiceReturnsNull() throws Exception {
        StateMinimumWageDto inputDto = createMockStateMinimumWageDto();
        when(stateMinimumWageService.saveOrUpdateStateMinimumWage(any(StateMinimumWageDto.class)))
                .thenReturn(null);

        StateMinimumWageDto result = controller.saveOrUpdateStateMinimumWage(inputDto);

        assertNull(result);
    }

    @Test
    void getStateMinimumWageListServiceReturnsNull() throws Exception {
        when(stateMinimumWageService.getStateMinimumWageList(anyInt()))
                .thenReturn(null);

        List<StateMinimumWageDto> result = controller.getStateMinimumWageList(1);

        assertNull(result);
    }

    @Test
    void getStateMinimumWageListLargeResultSet() throws Exception {
        List<StateMinimumWageDto> largeList = new ArrayList<>();
        for (int i = 0; i < 50; i++) {
            StateMinimumWageDto dto = new StateMinimumWageDto();
            dto.setStateMinimumWageId(i);
            largeList.add(dto);
        }
        when(stateMinimumWageService.getStateMinimumWageList(anyInt()))
                .thenReturn(largeList);

        List<StateMinimumWageDto> result = controller.getStateMinimumWageList(1);

        assertNotNull(result);
        assertEquals(50, result.size());
    }

    @Test
    void saveOrUpdateStateMinimumWageSequential() throws Exception {
        for (int i = 0; i < 5; i++) {
            StateMinimumWageDto inputDto = createMockStateMinimumWageDto();
            inputDto.setStateMinimumWageId(i);
            when(stateMinimumWageService.saveOrUpdateStateMinimumWage(any(StateMinimumWageDto.class)))
                    .thenReturn(inputDto);

            StateMinimumWageDto result = controller.saveOrUpdateStateMinimumWage(inputDto);
            assertEquals(Integer.valueOf(i), result.getStateMinimumWageId());
        }
    }

    private List<StateMinimumWageDto> createMockStateMinimumWageList() {
        List<StateMinimumWageDto> list = new ArrayList<>();
        list.add(createMockStateMinimumWageDto());

        StateMinimumWageDto dto2 = createMockStateMinimumWageDto();
        dto2.setStateMinimumWageId(2);
        list.add(dto2);

        return list;
    }

    private StateMinimumWageDto createMockStateMinimumWageDto() {
        StateMinimumWageDto dto = new StateMinimumWageDto();
        dto.setStateMinimumWageId(1);
        return dto;
    }
}

