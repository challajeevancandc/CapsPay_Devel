package com.capspay.controller.setup;

import com.capspay.dto.setup.DiskFormatDto;
import com.capspay.service.setup.DiskFormatService;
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
class DiskFormatControllerTest {

    @Mock
    private DiskFormatService diskFormatService;

    @InjectMocks
    private DiskFormatController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getDiskFormatListSuccess() throws Exception {
        List<DiskFormatDto> mockList = createMockDiskFormatList();
        when(diskFormatService.getDiskFormatList())
                .thenReturn(mockList);

        List<DiskFormatDto> result = controller.getDiskFormatList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(diskFormatService, times(1)).getDiskFormatList();
    }

    @Test
    void getDiskFormatListEmptyResult() throws Exception {
        when(diskFormatService.getDiskFormatList())
                .thenReturn(Collections.emptyList());

        List<DiskFormatDto> result = controller.getDiskFormatList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getDiskFormatListThrowsException() throws Exception {
        when(diskFormatService.getDiskFormatList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getDiskFormatList());
    }

    @Test
    void saveOrUpdateDiskFormatSuccess() throws Exception {
        DiskFormatDto dto = createMockDiskFormatDto();
        when(diskFormatService.saveOrUpdateDiskFormat(any(DiskFormatDto.class)))
                .thenReturn(dto);

        DiskFormatDto result = controller.saveOrUpdateDiskFormat(dto);

        assertNotNull(result);
        verify(diskFormatService, times(1)).saveOrUpdateDiskFormat(any(DiskFormatDto.class));
    }

    @Test
    void saveOrUpdateDiskFormatThrowsException() throws Exception {
        DiskFormatDto dto = createMockDiskFormatDto();
        when(diskFormatService.saveOrUpdateDiskFormat(any(DiskFormatDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateDiskFormat(dto));
    }

    @Test
    void getDiskFormatComboListSuccess() throws Exception {
        List<DiskFormatDto> mockList = createMockDiskFormatList();
        when(diskFormatService.getDiskFormatComboList())
                .thenReturn(mockList);

        List<DiskFormatDto> result = controller.getDiskFormatComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(diskFormatService, times(1)).getDiskFormatComboList();
    }

    @Test
    void getDiskFormatComboListEmptyResult() throws Exception {
        when(diskFormatService.getDiskFormatComboList())
                .thenReturn(Collections.emptyList());

        List<DiskFormatDto> result = controller.getDiskFormatComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getDiskFormatComboListThrowsException() throws Exception {
        when(diskFormatService.getDiskFormatComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getDiskFormatComboList());
    }

    @Test
    void setDiskFormatServiceTest() {
        DiskFormatService newService = mock(DiskFormatService.class);
        controller.setDiskFormatService(newService);
        assertDoesNotThrow(() -> controller.setDiskFormatService(newService));
    }

    @Test
    void getDiskFormatListReturnsNull() throws Exception {
        when(diskFormatService.getDiskFormatList())
                .thenReturn(null);

        List<DiskFormatDto> result = controller.getDiskFormatList();

        assertNull(result);
    }

    @Test
    void getDiskFormatComboListReturnsNull() throws Exception {
        when(diskFormatService.getDiskFormatComboList())
                .thenReturn(null);

        List<DiskFormatDto> result = controller.getDiskFormatComboList();

        assertNull(result);
    }

    @Test
    void saveOrUpdateDiskFormatWithNullDto() throws Exception {
        when(diskFormatService.saveOrUpdateDiskFormat(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateDiskFormat(null));
    }

    @Test
    void getDiskFormatListThrowsNullPointerException() throws Exception {
        when(diskFormatService.getDiskFormatList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getDiskFormatList());
    }

    private List<DiskFormatDto> createMockDiskFormatList() {
        List<DiskFormatDto> list = new ArrayList<>();
        DiskFormatDto dto1 = new DiskFormatDto();
        list.add(dto1);

        DiskFormatDto dto2 = new DiskFormatDto();
        list.add(dto2);

        return list;
    }

    private DiskFormatDto createMockDiskFormatDto() {
        DiskFormatDto dto = new DiskFormatDto();
        return dto;
    }
}
