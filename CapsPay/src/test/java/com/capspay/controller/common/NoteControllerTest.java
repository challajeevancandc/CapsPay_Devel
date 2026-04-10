package com.capspay.controller.common;

import com.capspay.dto.common.NoteDto;
import com.capspay.service.common.NoteService;
import com.capspay.service.eor.EorEmployeeService;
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
class NoteControllerTest {

    @Mock
    private NoteService noteService;

    @Mock
    private EorEmployeeService eorEmployeeService;

    @InjectMocks
    private NoteController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getNoteListSuccess() throws Exception {
        List<NoteDto> mockList = createMockNoteList();
        when(noteService.getNoteList(anyString(), anyInt()))
                .thenReturn(mockList);

        List<NoteDto> result = controller.getNoteList("parentTable", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(noteService, times(1)).getNoteList(anyString(), anyInt());
    }

    @Test
    void getNoteListEmptyResult() throws Exception {
        when(noteService.getNoteList(anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<NoteDto> result = controller.getNoteList("parentTable", 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getNoteListThrowsException() throws Exception {
        when(noteService.getNoteList(anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getNoteList("parentTable", 1));
    }

    @Test
    void saveOrUpdateNoteSuccessWithValidUser() throws Exception {
        NoteDto dto = createMockNoteDto();
        dto.setUpdateUser(1);
        when(eorEmployeeService.getValidUserAccess(anyString(), anyString()))
                .thenReturn(1);
        when(noteService.saveOrUpdateNote(any(NoteDto.class)))
                .thenReturn(dto);

        NoteDto result = controller.saveOrUpdateNote(dto);

        assertNotNull(result);
        verify(noteService, times(1)).saveOrUpdateNote(any(NoteDto.class));
    }

    @Test
    void saveOrUpdateNoteThrowsExceptionWithInvalidUser() throws Exception {
        NoteDto dto = createMockNoteDto();
        dto.setUpdateUser(1);
        when(eorEmployeeService.getValidUserAccess(anyString(), anyString()))
                .thenReturn(0);

        assertThrows(Exception.class, () -> controller.saveOrUpdateNote(dto));
        verify(noteService, never()).saveOrUpdateNote(any(NoteDto.class));
    }

    @Test
    void saveOrUpdateNoteSuccessWithNullUpdateUser() throws Exception {
        NoteDto dto = createMockNoteDto();
        dto.setUpdateUser(null);
        when(noteService.saveOrUpdateNote(any(NoteDto.class)))
                .thenReturn(dto);

        NoteDto result = controller.saveOrUpdateNote(dto);

        assertNotNull(result);
        verify(noteService, times(1)).saveOrUpdateNote(any(NoteDto.class));
        verify(eorEmployeeService, never()).getValidUserAccess(anyString(), anyString());
    }

    @Test
    void saveOrUpdateNoteSuccessWithZeroUpdateUser() throws Exception {
        NoteDto dto = createMockNoteDto();
        dto.setUpdateUser(0);
        when(noteService.saveOrUpdateNote(any(NoteDto.class)))
                .thenReturn(dto);

        NoteDto result = controller.saveOrUpdateNote(dto);

        assertNotNull(result);
        verify(noteService, times(1)).saveOrUpdateNote(any(NoteDto.class));
        verify(eorEmployeeService, never()).getValidUserAccess(anyString(), anyString());
    }

    @Test
    void saveOrUpdateNoteThrowsException() throws Exception {
        NoteDto dto = createMockNoteDto();
        dto.setUpdateUser(1);
        when(eorEmployeeService.getValidUserAccess(anyString(), anyString()))
                .thenReturn(1);
        when(noteService.saveOrUpdateNote(any(NoteDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateNote(dto));
    }

    @Test
    void setNoteServiceTest() {
        NoteService newService = mock(NoteService.class);
        controller.setNoteService(newService);
        assertDoesNotThrow(() -> controller.setNoteService(newService));
    }

    @Test
    void getNoteListReturnsNull() throws Exception {
        when(noteService.getNoteList(anyString(), anyInt()))
                .thenReturn(null);

        List<NoteDto> result = controller.getNoteList("parentTable", 1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateNoteWithNullDto() throws Exception {
        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateNote(null));
    }

    @Test
    void getNoteListWithNullParentTable() throws Exception {
        List<NoteDto> mockList = createMockNoteList();
        when(noteService.getNoteList(isNull(), anyInt()))
                .thenReturn(mockList);

        List<NoteDto> result = controller.getNoteList(null, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    private List<NoteDto> createMockNoteList() {
        List<NoteDto> list = new ArrayList<>();
        NoteDto dto1 = new NoteDto();
        list.add(dto1);

        NoteDto dto2 = new NoteDto();
        list.add(dto2);

        return list;
    }

    private NoteDto createMockNoteDto() {
        NoteDto dto = new NoteDto();
        return dto;
    }
}
