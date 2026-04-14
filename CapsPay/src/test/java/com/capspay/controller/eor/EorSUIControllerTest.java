package com.capspay.controller.eor;

import com.capspay.dto.combo.YearDto;
import com.capspay.dto.eor.EorSUIDto;
import com.capspay.service.eor.EorSUIService;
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
class EorSUIControllerTest {

    @Mock
    private EorSUIService eorSUIService;

    @Mock
    private ExcelExportService excelExportService;

    @Mock
    private HttpServletResponse response;

    @InjectMocks
    private EorSUIController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getEorSUIListSuccess() throws Exception {
        List<EorSUIDto> mockList = createMockEorSUIList();
        when(eorSUIService.getEorSUIList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<EorSUIDto> result = controller.getEorSUIList(1, 2024);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(eorSUIService, times(1)).getEorSUIList(anyInt(), anyInt());
    }

    @Test
    void getEorSUIListEmptyResult() throws Exception {
        when(eorSUIService.getEorSUIList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<EorSUIDto> result = controller.getEorSUIList(1, 2024);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getEorSUIListThrowsException() throws Exception {
        when(eorSUIService.getEorSUIList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getEorSUIList(1, 2024));
    }

    @Test
    void saveOrUpdateEorSUISuccess() throws Exception {
        EorSUIDto dto = new EorSUIDto();
        when(eorSUIService.saveOrUpdateEorSUI(any(EorSUIDto.class)))
                .thenReturn(dto);

        EorSUIDto result = controller.saveOrUpdateEorSUI(dto);

        assertNotNull(result);
        verify(eorSUIService, times(1)).saveOrUpdateEorSUI(any(EorSUIDto.class));
    }

    @Test
    void saveOrUpdateEorSUIThrowsException() throws Exception {
        EorSUIDto dto = new EorSUIDto();
        when(eorSUIService.saveOrUpdateEorSUI(any(EorSUIDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateEorSUI(dto));
    }

    @Test
    void getYearComboListSuccess() throws Exception {
        List<YearDto> mockList = createMockYearList();
        when(eorSUIService.getYearComboList(anyInt(), anyString()))
                .thenReturn(mockList);

        List<YearDto> result = controller.getYearComboList(1, "filter");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(eorSUIService, times(1)).getYearComboList(anyInt(), anyString());
    }

    @Test
    void getYearComboListWithNullEorId() throws Exception {
        List<YearDto> mockList = createMockYearList();
        when(eorSUIService.getYearComboList(anyInt(), anyString()))
                .thenReturn(mockList);

        List<YearDto> result = controller.getYearComboList(null, "filter");

        assertNotNull(result);
        verify(eorSUIService, times(1)).getYearComboList(eq(1), anyString());
    }

    @Test
    void getEorSUIListExportSuccess() throws Exception {
        List<EorSUIDto> mockList = createMockEorSUIListForExport();
        File mockFile = mock(File.class);

        when(eorSUIService.getEorSUIList(anyInt(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getEorSUIListExport(1, 2024, response);

        assertNotNull(result);
        verify(eorSUIService, times(1)).getEorSUIList(anyInt(), anyInt());
    }

    @Test
    void getEorSUIListExportThrowsExceptionWhenEmptyList() throws Exception {
        when(eorSUIService.getEorSUIList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        assertThrows(Exception.class, () -> controller.getEorSUIListExport(1, 2024, response));
    }

    @Test
    void importEorSuiSuccess() throws Exception {
        List<EorSUIDto> mockList = createMockEorSUIList();
        doNothing().when(eorSUIService).saveOrUpdateEorSuiList(anyList());

        String result = controller.importEorSui(mockList);

        assertNotNull(result);
        assertEquals("success", result);
        verify(eorSUIService, times(1)).saveOrUpdateEorSuiList(anyList());
    }

    @Test
    void importEorSuiThrowsException() throws Exception {
        List<EorSUIDto> mockList = createMockEorSUIList();
        doThrow(new RuntimeException("Import error")).when(eorSUIService).saveOrUpdateEorSuiList(anyList());

        assertThrows(RuntimeException.class, () -> controller.importEorSui(mockList));
    }

    @Test
    void setEorSUIServiceTest() {
        EorSUIService newService = mock(EorSUIService.class);
        controller.setEorSUIService(newService);
        assertDoesNotThrow(() -> controller.setEorSUIService(newService));
    }

    private List<EorSUIDto> createMockEorSUIList() {
        List<EorSUIDto> list = new ArrayList<>();
        list.add(new EorSUIDto());
        list.add(new EorSUIDto());
        return list;
    }

    private List<EorSUIDto> createMockEorSUIListForExport() {
        List<EorSUIDto> list = new ArrayList<>();
        EorSUIDto dto1 = new EorSUIDto();
        dto1.setState("CA");
        dto1.setYear(2024);
        dto1.setRate(1.5);
        dto1.setIncludeOtherStateSuiWagesInYtd(1);
        dto1.setEffectiveDate("2024-01-01");
        list.add(dto1);
        return list;
    }

    private List<YearDto> createMockYearList() {
        List<YearDto> list = new ArrayList<>();
        list.add(new YearDto());
        list.add(new YearDto());
        return list;
    }
}
