package com.capspay.controller.eor;

import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.eor.BatchCoverSheetDto;
import com.capspay.dto.eor.WorkListDto;
import com.capspay.service.eor.WorkListService;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ResponseList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.io.FileSystemResource;

import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class WorkListControllerTest {

    @Mock
    private WorkListService workListService;

    @Mock
    private ExcelExportService excelExportService;


    @Mock
    private HttpServletResponse response;

    @InjectMocks
    private WorkListController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getWorkListDetailsSuccess() throws Exception {
        List<WorkListDto> mockList = createMockWorkListWithTotal();
        when(workListService.getWorkListDetails(anyInt(), anyInt(), anyInt(), anyLong(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);

        ResponseList<WorkListDto> result = controller.getWorkListDetails(1, 1, 1, 1L, 1,
                1, 1, 1, "Active", "2024-01-01", "2024-12-31", 1, 1, "2024-06-01", 0);

        assertNotNull(result);
        if (result.getData() != null) {
            assertEquals(2, ((List<?>) result.getData()).size());
        }
        assertTrue(result.getSuccess());
        verify(workListService, times(1)).getWorkListDetails(anyInt(), anyInt(), anyInt(), anyLong(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt());
    }

    @Test
    void getWorkListDetailsThrowsException() throws Exception {
        when(workListService.getWorkListDetails(anyInt(), anyInt(), anyInt(), anyLong(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWorkListDetails(1, 1, 1, 1L, 1,
                1, 1, 1, "Active", "2024-01-01", "2024-12-31", 1, 1, "2024-06-01", 0));
    }

    @Test
    void updateWorkListDetailsInBatchSuccess() throws Exception {
        List<WorkListDto> mockList = createMockWorkList();
        when(workListService.updateWorkListDetailsInBatch(anyList()))
                .thenReturn(mockList);

        List<WorkListDto> result = controller.updateWorkListDetailsInBatch(mockList);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workListService, times(1)).updateWorkListDetailsInBatch(anyList());
    }

    @Test
    void updateWorkListDetailsInBatchEmptyList() throws Exception {
        when(workListService.updateWorkListDetailsInBatch(anyList()))
                .thenReturn(Collections.emptyList());

        List<WorkListDto> result = controller.updateWorkListDetailsInBatch(Collections.emptyList());

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void updateWorkListDetailsInBatchThrowsException() throws Exception {
        List<WorkListDto> mockList = createMockWorkList();
        when(workListService.updateWorkListDetailsInBatch(anyList()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.updateWorkListDetailsInBatch(mockList));
    }

    @Test
    void getProjectComboListByClientIdSuccess() throws Exception {
        List<ProjectHeaderComboDto> mockList = createMockProjectComboList();
        when(workListService.getProjectComboListByClientId(anyInt()))
                .thenReturn(mockList);

        List<ProjectHeaderComboDto> result = controller.getProjectComboListByClientId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workListService, times(1)).getProjectComboListByClientId(anyInt());
    }

    @Test
    void getProjectComboListByClientIdEmptyResult() throws Exception {
        when(workListService.getProjectComboListByClientId(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectHeaderComboDto> result = controller.getProjectComboListByClientId(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectComboListByClientIdThrowsException() throws Exception {
        when(workListService.getProjectComboListByClientId(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getProjectComboListByClientId(1));
    }

    @Test
    void getBatchCoverSheetDataByBatchIdSuccess() throws Exception {
        List<BatchCoverSheetDto> mockList = createMockBatchCoverSheetList();
        when(workListService.getBatchCoverSheetDataByBatchId(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<BatchCoverSheetDto> result = controller.getBatchCoverSheetDataByBatchId(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workListService, times(1)).getBatchCoverSheetDataByBatchId(anyInt(), anyInt());
    }

    @Test
    void getBatchCoverSheetDataByBatchIdEmptyResult() throws Exception {
        when(workListService.getBatchCoverSheetDataByBatchId(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<BatchCoverSheetDto> result = controller.getBatchCoverSheetDataByBatchId(1, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void updateBatchCoverSheetSuccess() throws Exception {
        BatchCoverSheetDto dto = new BatchCoverSheetDto();
        when(workListService.updateBatchCoverSheet(any(BatchCoverSheetDto.class)))
                .thenReturn(dto);

        BatchCoverSheetDto result = controller.updateBatchCoverSheet(dto);

        assertNotNull(result);
        verify(workListService, times(1)).updateBatchCoverSheet(any(BatchCoverSheetDto.class));
    }

    @Test
    void updateBatchCoverSheetThrowsException() throws Exception {
        BatchCoverSheetDto dto = new BatchCoverSheetDto();
        when(workListService.updateBatchCoverSheet(any(BatchCoverSheetDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.updateBatchCoverSheet(dto));
    }

    @Test
    void isPayrollCoordinatorSuccess() throws Exception {
        when(workListService.isPayrollCoordinator(anyInt()))
                .thenReturn("YES");

        String result = controller.isPayrollCoordinator(1);

        assertNotNull(result);
        assertEquals("YES", result);
        verify(workListService, times(1)).isPayrollCoordinator(anyInt());
    }

    @Test
    void isPayrollCoordinatorThrowsException() {
        when(workListService.isPayrollCoordinator(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.isPayrollCoordinator(1));
    }

    @Test
    void setWorkListServiceTest() {
        WorkListService newService = mock(WorkListService.class);
        controller.setWorkListService(newService);
        assertDoesNotThrow(() -> controller.setWorkListService(newService));
    }

    @Test
    void getWorkListExportExcelThrowsExceptionWhenNoData() throws Exception {
        when(workListService.getWorkListDetails(anyInt(), anyInt(), anyInt(), anyLong(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        assertThrows(Exception.class, () -> controller.getWorkListExportExcel(1, 1, 1, 1L, 1,
                1, 1, 1, "Active", "2024-01-01", "2024-12-31", 1, 1, "2024-06-01", 0, response));
    }

    @Test
    void getWorkListExportExcelSuccess() throws Exception {
        List<WorkListDto> mockList = createMockWorkListForExport();
        File mockFile = mock(File.class);

        when(workListService.getWorkListDetails(anyInt(), anyInt(), anyInt(), anyLong(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getWorkListExportExcel(1, 1, 1, 1L, 1,
                1, 1, 1, "Active", "2024-01-01", "2024-12-31", 1, 1, "2024-06-01", 0, response);

        assertNotNull(result);
        verify(workListService, times(1)).getWorkListDetails(anyInt(), anyInt(), anyInt(), anyLong(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt());
        verify(excelExportService, times(1)).exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any(HttpServletResponse.class));
    }

    private List<WorkListDto> createMockWorkList() {
        List<WorkListDto> list = new ArrayList<>();
        WorkListDto dto1 = new WorkListDto();
        dto1.setBatchId(1);
        dto1.setClientName("Client 1");
        list.add(dto1);

        WorkListDto dto2 = new WorkListDto();
        dto2.setBatchId(2);
        dto2.setClientName("Client 2");
        list.add(dto2);

        return list;
    }

    private List<WorkListDto> createMockWorkListWithTotal() {
        List<WorkListDto> list = createMockWorkList();

        WorkListDto totalDto = new WorkListDto();
        totalDto.setTotalBatches(2);
        list.add(totalDto);

        return list;
    }

    private List<WorkListDto> createMockWorkListForExport() {
        List<WorkListDto> list = new ArrayList<>();
        WorkListDto dto1 = new WorkListDto();
        dto1.setBatchId(1);
        dto1.setClientName("Client 1");
        dto1.setOfficeName("Office 1");
        dto1.setBatchStatus("Active");
        dto1.setBatchArrivalDate("2024-01-01");
        dto1.setBatchDescription("Test Batch");
        dto1.setBatchSource("Manual");
        dto1.setCoordinatorName("John Doe");
        dto1.setAmCustomerNum("C001");
        dto1.setProjectName("Project 1");
        dto1.setDueDate("2024-12-31");
        dto1.setCheckPrintDate("2024-06-01");
        dto1.setClientReqCheckDate("2024-06-01");
        dto1.setWorkStartDate("2024-01-15");
        dto1.setNumberOfTimecards(10);
        dto1.setNotes("Test notes");
        dto1.setBatchTotalGross(new BigDecimal("10000.00"));
        dto1.setUserId("user1");
        dto1.setIsMasterfiled(1);
        dto1.setMasterfiledUpdatedUser("user1");
        dto1.setIsKeyed(1);
        dto1.setKeyedUpdatedUser("user2");
        dto1.setIsQCQA(1);
        dto1.setQcqaUpdatedUser("user3");
        dto1.setIsAuditSent(1);
        dto1.setAuditSent("2024-02-01");
        dto1.setAuditSentTime("10:00");
        dto1.setIsFollowedUp(1);
        dto1.setFollowedUp("2024-02-15");
        dto1.setIsClientApproved(1);
        dto1.setClientApprovedOn("2024-03-01");
        dto1.setApprovalStatus("Approved");
        list.add(dto1);

        WorkListDto totalDto = new WorkListDto();
        totalDto.setTotalBatches(1);
        list.add(totalDto);

        return list;
    }

    private List<ProjectHeaderComboDto> createMockProjectComboList() {
        List<ProjectHeaderComboDto> list = new ArrayList<>();
        ProjectHeaderComboDto dto1 = new ProjectHeaderComboDto();
        list.add(dto1);

        ProjectHeaderComboDto dto2 = new ProjectHeaderComboDto();
        list.add(dto2);

        return list;
    }

    private List<BatchCoverSheetDto> createMockBatchCoverSheetList() {
        List<BatchCoverSheetDto> list = new ArrayList<>();
        BatchCoverSheetDto dto1 = new BatchCoverSheetDto();
        list.add(dto1);

        BatchCoverSheetDto dto2 = new BatchCoverSheetDto();
        list.add(dto2);

        return list;
    }
}
