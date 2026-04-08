package com.capspay.controller.eor;

import com.capspay.dto.eor.BillingSuiDto;
import com.capspay.service.eor.BillingSuiService;
import com.capspay.utils.ExcelExportService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.io.FileSystemResource;

import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class BillingSuiControllerTest {

    @Mock
    private BillingSuiService billingSuiService;

    @Mock
    private ExcelExportService excelExportService;

    @Mock
    private HttpServletResponse response;

    @InjectMocks
    private BillingSuiController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getBillingSuiListSuccess() throws Exception {
        List<BillingSuiDto> mockList = createMockBillingSuiList();
        when(billingSuiService.getBillingSuiList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<BillingSuiDto> result = controller.getBillingSuiList(1, 2024);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(billingSuiService, times(1)).getBillingSuiList(anyInt(), anyInt());
    }

    @Test
    void getBillingSuiListEmptyResult() throws Exception {
        when(billingSuiService.getBillingSuiList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<BillingSuiDto> result = controller.getBillingSuiList(1, 2024);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateBillingSuiSuccess() throws Exception {
        BillingSuiDto dto = new BillingSuiDto();
        when(billingSuiService.saveOrUpdateBillingSui(any(BillingSuiDto.class)))
                .thenReturn(dto);

        BillingSuiDto result = controller.saveOrUpdateBillingSui(dto);

        assertNotNull(result);
        verify(billingSuiService, times(1)).saveOrUpdateBillingSui(any(BillingSuiDto.class));
    }

    @Test
    void saveOrUpdateBillingSuiThrowsException() throws Exception {
        BillingSuiDto dto = new BillingSuiDto();
        when(billingSuiService.saveOrUpdateBillingSui(any(BillingSuiDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateBillingSui(dto));
    }

    @Test
    void getYearBillingSuiComboListSuccess() throws Exception {
        List<BillingSuiDto> mockList = createMockBillingSuiList();
        when(billingSuiService.getYearBillingSuiComboList(anyInt(), anyString()))
                .thenReturn(mockList);

        List<BillingSuiDto> result = controller.getYearBillingSuiComboList(1, "filter");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(billingSuiService, times(1)).getYearBillingSuiComboList(anyInt(), anyString());
    }

    @Test
    void getYearBillingSuiComboListWithNullEorId() throws Exception {
        List<BillingSuiDto> mockList = createMockBillingSuiList();
        when(billingSuiService.getYearBillingSuiComboList(anyInt(), anyString()))
                .thenReturn(mockList);

        List<BillingSuiDto> result = controller.getYearBillingSuiComboList(null, "filter");

        assertNotNull(result);
        verify(billingSuiService, times(1)).getYearBillingSuiComboList(eq(1), anyString());
    }

    @Test
    void getBillingSuiListExportSuccess() throws Exception {
        List<BillingSuiDto> mockList = createMockBillingSuiListForExport();
        File mockFile = mock(File.class);

        when(billingSuiService.getBillingSuiList(anyInt(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getBillingSuiListExport(1, 2024, response);

        assertNotNull(result);
        verify(billingSuiService, times(1)).getBillingSuiList(anyInt(), anyInt());
    }

    @Test
    void getBillingSuiListExportThrowsExceptionWhenEmptyList() throws Exception {
        when(billingSuiService.getBillingSuiList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        assertThrows(Exception.class, () -> controller.getBillingSuiListExport(1, 2024, response));
    }

    @Test
    void importBillingSuiSuccess() throws Exception {
        List<BillingSuiDto> mockList = createMockBillingSuiList();
        doNothing().when(billingSuiService).saveOrUpdateBillingSuiList(anyList());

        String result = controller.importBillingSui(mockList);

        assertNotNull(result);
        assertEquals("success", result);
        verify(billingSuiService, times(1)).saveOrUpdateBillingSuiList(anyList());
    }

    @Test
    void importBillingSuiThrowsException() {
        List<BillingSuiDto> mockList = createMockBillingSuiList();
        doThrow(new RuntimeException("Import error")).when(billingSuiService).saveOrUpdateBillingSuiList(anyList());

        assertThrows(RuntimeException.class, () -> controller.importBillingSui(mockList));
    }

    @Test
    void setBillingSuiServiceTest() {
        BillingSuiService newService = mock(BillingSuiService.class);
        controller.setBillingSuiService(newService);
        assertDoesNotThrow(() -> controller.setBillingSuiService(newService));
    }

    private List<BillingSuiDto> createMockBillingSuiList() {
        List<BillingSuiDto> list = new ArrayList<>();
        list.add(new BillingSuiDto());
        list.add(new BillingSuiDto());
        return list;
    }

    private List<BillingSuiDto> createMockBillingSuiListForExport() {
        List<BillingSuiDto> list = new ArrayList<>();
        BillingSuiDto dto1 = new BillingSuiDto();
        dto1.setState("CA");
        dto1.setYear(2024);
        dto1.setRate(1.5);
        dto1.setIncludeOtherStateSuiWagesInYtd(1);
        dto1.setEffectiveDate("2024-01-01");
        list.add(dto1);
        return list;
    }
}
