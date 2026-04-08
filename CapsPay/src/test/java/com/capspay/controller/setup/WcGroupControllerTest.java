package com.capspay.controller.setup;

import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.dto.setup.WcGroupDto;
import com.capspay.service.setup.WcGroupService;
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
class WcGroupControllerTest {

    @Mock
    private WcGroupService wcGroupService;

    @InjectMocks
    private WcGroupController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getWcGroupListSuccess() throws Exception {
        List<WcGroupDto> mockList = createMockWcGroupList();
        when(wcGroupService.getWcGroupList())
                .thenReturn(mockList);

        List<WcGroupDto> result = controller.getWcGroupList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(wcGroupService, times(1)).getWcGroupList();
    }

    @Test
    void getWcGroupListEmptyResult() throws Exception {
        when(wcGroupService.getWcGroupList())
                .thenReturn(Collections.emptyList());

        List<WcGroupDto> result = controller.getWcGroupList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getWcGroupListThrowsException() throws Exception {
        when(wcGroupService.getWcGroupList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWcGroupList());
    }

    @Test
    void saveOrUpdateWcGroupSuccess() throws Exception {
        WcGroupDto mockDto = new WcGroupDto();
        mockDto.setWcGroupId(1);
        mockDto.setUpdateCount(1);
        when(wcGroupService.saveOrUpdateWcGroup(any(WcGroupDto.class)))
                .thenReturn(mockDto);

        WcGroupDto result = controller.saveOrUpdateWcGroup(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getWcGroupId());
        verify(wcGroupService, times(1)).saveOrUpdateWcGroup(any(WcGroupDto.class));
    }

    @Test
    void saveOrUpdateWcGroupAlreadyExists() throws Exception {
        WcGroupDto mockDto = new WcGroupDto();
        mockDto.setUpdateCount(-1);
        when(wcGroupService.saveOrUpdateWcGroup(any(WcGroupDto.class)))
                .thenReturn(mockDto);

        WcGroupDto result = controller.saveOrUpdateWcGroup(mockDto);

        assertNotNull(result);
        assertEquals("Wc Group already exists.", result.getMessage());
    }

    @Test
    void saveOrUpdateWcGroupCannotDelete() throws Exception {
        WcGroupDto mockDto = new WcGroupDto();
        mockDto.setUpdateCount(-2);
        when(wcGroupService.saveOrUpdateWcGroup(any(WcGroupDto.class)))
                .thenReturn(mockDto);

        WcGroupDto result = controller.saveOrUpdateWcGroup(mockDto);

        assertNotNull(result);
        assertEquals("Can not delete-Wc Group.", result.getMessage());
    }

    @Test
    void saveOrUpdateWcGroupConcurrencyIssue() throws Exception {
        WcGroupDto mockDto = new WcGroupDto();
        mockDto.setUpdateCount(-3);
        when(wcGroupService.saveOrUpdateWcGroup(any(WcGroupDto.class)))
                .thenReturn(mockDto);

        WcGroupDto result = controller.saveOrUpdateWcGroup(mockDto);

        assertNotNull(result);
        assertEquals("Someone updated the record, Please refresh before doing anything.", result.getMessage());
    }

    @Test
    void saveOrUpdateWcGroupThrowsException() throws Exception {
        WcGroupDto mockDto = new WcGroupDto();
        when(wcGroupService.saveOrUpdateWcGroup(any(WcGroupDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateWcGroup(mockDto));
    }

    @Test
    void getWcGroupComboListSuccess() throws Exception {
        List<WcGroupComboDto> mockList = createMockWcGroupComboList();
        when(wcGroupService.getWcGroupComboList())
                .thenReturn(mockList);

        List<WcGroupComboDto> result = controller.getWcGroupComboList("ALL");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(wcGroupService, times(1)).getWcGroupComboList();
    }

    @Test
    void getWcGroupComboListEmptyResult() throws Exception {
        when(wcGroupService.getWcGroupComboList())
                .thenReturn(Collections.emptyList());

        List<WcGroupComboDto> result = controller.getWcGroupComboList("NONE");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void setWcGroupServiceTest() {
        WcGroupService newService = mock(WcGroupService.class);
        assertDoesNotThrow(() -> controller.setWcGroupService(newService));
    }

    private List<WcGroupDto> createMockWcGroupList() {
        List<WcGroupDto> list = new ArrayList<>();
        WcGroupDto dto1 = new WcGroupDto();
        dto1.setWcGroupId(1);
        list.add(dto1);

        WcGroupDto dto2 = new WcGroupDto();
        dto2.setWcGroupId(2);
        list.add(dto2);

        return list;
    }

    private List<WcGroupComboDto> createMockWcGroupComboList() {
        List<WcGroupComboDto> list = new ArrayList<>();
        list.add(new WcGroupComboDto());
        list.add(new WcGroupComboDto());
        return list;
    }
}
