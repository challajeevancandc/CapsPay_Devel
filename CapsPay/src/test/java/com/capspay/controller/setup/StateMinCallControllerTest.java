package com.capspay.controller.setup;

import com.capspay.dto.setup.StateMinCallDto;
import com.capspay.service.setup.StateMinCallService;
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
class StateMinCallControllerTest {

    @Mock
    private StateMinCallService stateMinCallService;

    @InjectMocks
    private StateMinCallController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getStateMinCallListSuccess() throws Exception {
        List<StateMinCallDto> mockList = createMockStateMinCallList();
        when(stateMinCallService.getStateMinCallList(anyInt()))
                .thenReturn(mockList);

        List<StateMinCallDto> result = controller.getStateMinCallList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(stateMinCallService, times(1)).getStateMinCallList(anyInt());
    }

    @Test
    void getStateMinCallListWithNullUnionLocalId() throws Exception {
        List<StateMinCallDto> result = controller.getStateMinCallList(null);

        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(stateMinCallService, never()).getStateMinCallList(anyInt());
    }

    @Test
    void getStateMinCallListWithZeroUnionLocalId() throws Exception {
        List<StateMinCallDto> result = controller.getStateMinCallList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(stateMinCallService, never()).getStateMinCallList(anyInt());
    }

    @Test
    void getStateMinCallListEmptyResult() throws Exception {
        when(stateMinCallService.getStateMinCallList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<StateMinCallDto> result = controller.getStateMinCallList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getStateMinCallListThrowsException() throws Exception {
        when(stateMinCallService.getStateMinCallList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getStateMinCallList(1));
    }

    @Test
    void saveOrUpdateStateMinCallSuccess() throws Exception {
        StateMinCallDto dto = createMockStateMinCallDto();
        dto.setUpdateCount(1);
        when(stateMinCallService.saveOrUpdateStateMinCall(any(StateMinCallDto.class)))
                .thenReturn(dto);

        StateMinCallDto result = controller.saveOrUpdateStateMinCall(dto);

        assertNotNull(result);
        assertEquals("", result.getMessage());
        verify(stateMinCallService, times(1)).saveOrUpdateStateMinCall(any(StateMinCallDto.class));
    }

    @Test
    void saveOrUpdateStateMinCallWithDuplicateRecord() throws Exception {
        StateMinCallDto dto = createMockStateMinCallDto();
        dto.setUpdateCount(-1);
        when(stateMinCallService.saveOrUpdateStateMinCall(any(StateMinCallDto.class)))
                .thenReturn(dto);

        StateMinCallDto result = controller.saveOrUpdateStateMinCall(dto);

        assertNotNull(result);
        assertEquals("The minimum call hours already exists for the selected State/Locality and Effective Date - can not add.", result.getMessage());
    }

    @Test
    void saveOrUpdateStateMinCallThrowsException() throws Exception {
        StateMinCallDto dto = createMockStateMinCallDto();
        when(stateMinCallService.saveOrUpdateStateMinCall(any(StateMinCallDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateStateMinCall(dto));
    }

    @Test
    void saveOrUpdateStateMinCallWithNullDto() throws Exception {
        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateStateMinCall(null));
    }

    @Test
    void getStateMinCallListReturnsNull() throws Exception {
        when(stateMinCallService.getStateMinCallList(anyInt()))
                .thenReturn(null);

        List<StateMinCallDto> result = controller.getStateMinCallList(1);

        assertNull(result);
    }

    private List<StateMinCallDto> createMockStateMinCallList() {
        List<StateMinCallDto> list = new ArrayList<>();
        StateMinCallDto dto1 = new StateMinCallDto();
        list.add(dto1);

        StateMinCallDto dto2 = new StateMinCallDto();
        list.add(dto2);

        return list;
    }

    private StateMinCallDto createMockStateMinCallDto() {
        StateMinCallDto dto = new StateMinCallDto();
        return dto;
    }
}
