package com.capspay.controller.common;

import com.capspay.dto.common.VendorDto;
import com.capspay.service.common.VendorService;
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
class VendorControllerTest {

    @Mock
    private VendorService vendorService;

    @InjectMocks
    private VendorController controller;

    @BeforeEach
    void setUp() {
        controller = new VendorController();
        controller.setVendorService(vendorService);
    }

    @Test
    void getVendorListSuccess() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList("Vendor Name", "V001", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(vendorService, times(1)).getVendorList(anyString(), anyString(), eq(1));
    }

    @Test
    void getVendorListWithNullVendorName() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(isNull(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList(null, "V001", 1);

        assertNotNull(result);
        verify(vendorService).getVendorList(isNull(), anyString(), eq(1));
    }

    @Test
    void getVendorListWithNullVendorNumber() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(anyString(), isNull(), anyInt()))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList("Vendor Name", null, 1);

        assertNotNull(result);
        verify(vendorService).getVendorList(anyString(), isNull(), eq(1));
    }

    @Test
    void getVendorListWithNullEorId() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(anyString(), anyString(), isNull()))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList("Vendor Name", "V001", null);

        assertNotNull(result);
        verify(vendorService).getVendorList(anyString(), anyString(), isNull());
    }

    @Test
    void getVendorListWithAllNullParameters() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList(null, null, null);

        assertNotNull(result);
        verify(vendorService).getVendorList(isNull(), isNull(), isNull());
    }

    @Test
    void getVendorListReturnsEmptyList() throws Exception {
        when(vendorService.getVendorList(anyString(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<VendorDto> result = controller.getVendorList("NonExistent", "V999", 999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getVendorListWithSpecialCharacters() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList("<script>alert('xss')</script>", "V&001", 1);

        assertNotNull(result);
        verify(vendorService).getVendorList(anyString(), anyString(), eq(1));
    }

    @Test
    void getVendorListThrowsException() throws Exception {
        when(vendorService.getVendorList(anyString(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getVendorList("Vendor Name", "V001", 1));
    }

    @Test
    void getVendorListWithLargeResultSet() throws Exception {
        List<VendorDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            VendorDto dto = new VendorDto();
            dto.setVendorId(i);
            largeList.add(dto);
        }
        when(vendorService.getVendorList(anyString(), anyString(), anyInt()))
                .thenReturn(largeList);

        List<VendorDto> result = controller.getVendorList("Vendor", "V", 1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void getVendorListWithZeroEorId() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(anyString(), anyString(), eq(0)))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList("Vendor", "V001", 0);

        assertNotNull(result);
        verify(vendorService).getVendorList(anyString(), anyString(), eq(0));
    }

    @Test
    void getVendorListWithNegativeEorId() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(anyString(), anyString(), eq(-1)))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList("Vendor", "V001", -1);

        assertNotNull(result);
        verify(vendorService).getVendorList(anyString(), anyString(), eq(-1));
    }

    @Test
    void getVendorListMultipleCalls() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        controller.getVendorList("Vendor1", "V001", 1);
        controller.getVendorList("Vendor2", "V002", 2);
        controller.getVendorList("Vendor3", "V003", 3);

        verify(vendorService, times(3)).getVendorList(anyString(), anyString(), anyInt());
    }

    @Test
    void setVendorServiceTest() {
        VendorService newService = mock(VendorService.class);
        controller.setVendorService(newService);
        assertDoesNotThrow(() -> controller.setVendorService(newService));
    }

    @Test
    void getVendorListWithEmptyStrings() throws Exception {
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(eq(""), eq(""), anyInt()))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList("", "", 1);

        assertNotNull(result);
        verify(vendorService).getVendorList(eq(""), eq(""), eq(1));
    }

    @Test
    void getVendorListWithLongStrings() throws Exception {
        String longName = repeatString("A", 500);
        String longNumber = repeatString("1", 500);
        List<VendorDto> mockList = createMockVendorList();
        when(vendorService.getVendorList(anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<VendorDto> result = controller.getVendorList(longName, longNumber, 1);

        assertNotNull(result);
        verify(vendorService).getVendorList(anyString(), anyString(), eq(1));
    }

    @Test
    void getVendorListServiceReturnsNull() throws Exception {
        when(vendorService.getVendorList(anyString(), anyString(), anyInt()))
                .thenReturn(null);

        List<VendorDto> result = controller.getVendorList("Vendor", "V001", 1);

        assertNull(result);
    }

    private List<VendorDto> createMockVendorList() {
        List<VendorDto> list = new ArrayList<>();
        VendorDto dto1 = new VendorDto();
        dto1.setVendorId(1);
        dto1.setVendorName("Vendor 1");
        list.add(dto1);

        VendorDto dto2 = new VendorDto();
        dto2.setVendorId(2);
        dto2.setVendorName("Vendor 2");
        list.add(dto2);

        return list;
    }

    private String repeatString(String s, int times) {
        StringBuilder sb = new StringBuilder(s.length() * Math.max(times, 0));
        for (int i = 0; i < times; i++) sb.append(s);
        return sb.toString();
    }
}

