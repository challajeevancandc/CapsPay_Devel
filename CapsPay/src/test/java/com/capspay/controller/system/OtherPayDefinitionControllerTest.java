package com.capspay.controller.system;

import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.dto.system.OtherPayDefinitionDto;
import com.capspay.service.system.OtherPayDefinitionService;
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
class OtherPayDefinitionControllerTest {

    @Mock
    private OtherPayDefinitionService otherPayDefinitionService;

    @InjectMocks
    private OtherPayDefinitionController controller;

    @BeforeEach
    void setUp() {
        controller = new OtherPayDefinitionController();
        controller.setOtherPayDefinitionService(otherPayDefinitionService);
    }

    @Test
    void getOtherPayDefinitionListSuccess() throws Exception {
        List<OtherPayDefinitionDto> mockList = createMockOtherPayDefinitionList();
        when(otherPayDefinitionService.getOtherPayDefinitionList())
                .thenReturn(mockList);

        List<OtherPayDefinitionDto> result = controller.getOtherPayDefinitionList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otherPayDefinitionService, times(1)).getOtherPayDefinitionList();
    }

    @Test
    void getOtherPayDefinitionListReturnsEmpty() throws Exception {
        when(otherPayDefinitionService.getOtherPayDefinitionList())
                .thenReturn(Collections.emptyList());

        List<OtherPayDefinitionDto> result = controller.getOtherPayDefinitionList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOtherPayDefinitionListThrowsException() throws Exception {
        when(otherPayDefinitionService.getOtherPayDefinitionList())
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getOtherPayDefinitionList());
    }

    @Test
    void saveOrUpdateOtherPayDefinitionSuccess() throws Exception {
        OtherPayDefinitionDto inputDto = createMockOtherPayDefinitionDto();
        OtherPayDefinitionDto savedDto = createMockOtherPayDefinitionDto();
        savedDto.setOtherPayDefinitionId(1);

        when(otherPayDefinitionService.saveOrUpdateOtherPayDefinition(any(OtherPayDefinitionDto.class)))
                .thenReturn(savedDto);

        OtherPayDefinitionDto result = controller.saveOrUpdateOtherPayDefinition(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getOtherPayDefinitionId());
        verify(otherPayDefinitionService, times(1)).saveOrUpdateOtherPayDefinition(any(OtherPayDefinitionDto.class));
    }

    @Test
    void saveOrUpdateOtherPayDefinitionThrowsException() throws Exception {
        OtherPayDefinitionDto inputDto = createMockOtherPayDefinitionDto();
        when(otherPayDefinitionService.saveOrUpdateOtherPayDefinition(any(OtherPayDefinitionDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(Exception.class, () ->
                controller.saveOrUpdateOtherPayDefinition(inputDto));
    }

    @Test
    void getOtherPayDefinitionComboListSuccess() throws Exception {
        List<OtherPayDefinitionComboDto> mockList = createMockOtherPayDefinitionComboList();
        when(otherPayDefinitionService.getOtherPayDefinitionComboList())
                .thenReturn(mockList);

        List<OtherPayDefinitionComboDto> result = controller.getOtherPayDefinitionComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otherPayDefinitionService, times(1)).getOtherPayDefinitionComboList();
    }

    @Test
    void getOtherPayDefinitionComboListReturnsEmpty() throws Exception {
        when(otherPayDefinitionService.getOtherPayDefinitionComboList())
                .thenReturn(Collections.emptyList());

        List<OtherPayDefinitionComboDto> result = controller.getOtherPayDefinitionComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOtherPayDefinitionComboListThrowsException() throws Exception {
        when(otherPayDefinitionService.getOtherPayDefinitionComboList())
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getOtherPayDefinitionComboList());
    }

    @Test
    void saveOrUpdateOtherPayDefinitionWithNullValues() throws Exception {
        OtherPayDefinitionDto inputDto = new OtherPayDefinitionDto();
        when(otherPayDefinitionService.saveOrUpdateOtherPayDefinition(any(OtherPayDefinitionDto.class)))
                .thenReturn(inputDto);

        OtherPayDefinitionDto result = controller.saveOrUpdateOtherPayDefinition(inputDto);

        assertNotNull(result);
    }

    @Test
    void getOtherPayDefinitionListMultipleCalls() throws Exception {
        List<OtherPayDefinitionDto> mockList = createMockOtherPayDefinitionList();
        when(otherPayDefinitionService.getOtherPayDefinitionList())
                .thenReturn(mockList);

        controller.getOtherPayDefinitionList();
        controller.getOtherPayDefinitionList();
        controller.getOtherPayDefinitionList();

        verify(otherPayDefinitionService, times(3)).getOtherPayDefinitionList();
    }

    @Test
    void getOtherPayDefinitionComboListMultipleCalls() throws Exception {
        List<OtherPayDefinitionComboDto> mockList = createMockOtherPayDefinitionComboList();
        when(otherPayDefinitionService.getOtherPayDefinitionComboList())
                .thenReturn(mockList);

        controller.getOtherPayDefinitionComboList();
        controller.getOtherPayDefinitionComboList();

        verify(otherPayDefinitionService, times(2)).getOtherPayDefinitionComboList();
    }

    @Test
    void saveOrUpdateOtherPayDefinitionServiceReturnsNull() throws Exception {
        OtherPayDefinitionDto inputDto = createMockOtherPayDefinitionDto();
        when(otherPayDefinitionService.saveOrUpdateOtherPayDefinition(any(OtherPayDefinitionDto.class)))
                .thenReturn(null);

        OtherPayDefinitionDto result = controller.saveOrUpdateOtherPayDefinition(inputDto);

        assertNull(result);
    }

    @Test
    void getOtherPayDefinitionListServiceReturnsNull() throws Exception {
        when(otherPayDefinitionService.getOtherPayDefinitionList())
                .thenReturn(null);

        List<OtherPayDefinitionDto> result = controller.getOtherPayDefinitionList();

        assertNull(result);
    }

    @Test
    void getOtherPayDefinitionComboListServiceReturnsNull() throws Exception {
        when(otherPayDefinitionService.getOtherPayDefinitionComboList())
                .thenReturn(null);

        List<OtherPayDefinitionComboDto> result = controller.getOtherPayDefinitionComboList();

        assertNull(result);
    }

    @Test
    void setOtherPayDefinitionServiceTest() {
        OtherPayDefinitionService newService = mock(OtherPayDefinitionService.class);
        controller.setOtherPayDefinitionService(newService);
        assertDoesNotThrow(() -> controller.setOtherPayDefinitionService(newService));
    }

    private List<OtherPayDefinitionDto> createMockOtherPayDefinitionList() {
        List<OtherPayDefinitionDto> list = new ArrayList<>();
        list.add(createMockOtherPayDefinitionDto());

        OtherPayDefinitionDto dto2 = createMockOtherPayDefinitionDto();
        dto2.setOtherPayDefinitionId(2);
        list.add(dto2);

        return list;
    }

    private OtherPayDefinitionDto createMockOtherPayDefinitionDto() {
        OtherPayDefinitionDto dto = new OtherPayDefinitionDto();
        dto.setOtherPayDefinitionId(1);
        return dto;
    }

    private List<OtherPayDefinitionComboDto> createMockOtherPayDefinitionComboList() {
        List<OtherPayDefinitionComboDto> list = new ArrayList<>();

        OtherPayDefinitionComboDto dto1 = new OtherPayDefinitionComboDto();
        dto1.setOtherPayDefinitionId(1);
        list.add(dto1);

        OtherPayDefinitionComboDto dto2 = new OtherPayDefinitionComboDto();
        dto2.setOtherPayDefinitionId(2);
        list.add(dto2);

        return list;
    }
}

