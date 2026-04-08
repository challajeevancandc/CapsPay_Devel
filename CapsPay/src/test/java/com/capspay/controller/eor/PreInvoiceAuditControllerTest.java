package com.capspay.controller.eor;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ResponseList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.io.FileSystemResource;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class PreInvoiceAuditControllerTest {

    @Mock
    private PreInvoiceAuditService preInvoiceAuditService;

    @Mock
    private PreInvoiceAuditDao preInvoiceAuditDao;

    @Mock
    private SubmitReportService submitReportService;

    @InjectMocks
    private PreInvoiceAuditController controller;

    private MockHttpServletResponse response;
    private MockHttpServletRequest request;

    @BeforeEach
    void setUp() {
        response = new MockHttpServletResponse();
        request = new MockHttpServletRequest();
    }

    @Test
    void getPreInvoiceAuditListSuccessWithAllParameters() throws Exception {
        List<PreInvoiceAuditDto> mockList = createMockPreInvoiceAuditList();
        when(preInvoiceAuditService.getPreInvoiceAuditList(1, 1L, 1000L, 1L, 1, 1, 1, 1, 1, "2024-01-01", "2024-12-31", 0, 10, "REGULAR", "PENDING"))
                .thenReturn(mockList);

        ResponseList<List<PreInvoiceAuditDto>> result = controller.getPreInvoiceAuditList(
                1, 1L, 1000L, 1L, 1, 1, 1, 1, 1, "2024-01-01", "2024-12-31", 0, 10, "REGULAR", "PENDING");

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(2, result.getTotal());
        assertEquals(2, result.getData().size());
        verify(preInvoiceAuditService, times(1)).getPreInvoiceAuditList(
                1, 1L, 1000L, 1L, 1, 1, 1, 1, 1, "2024-01-01", "2024-12-31", 0, 10, "REGULAR", "PENDING");
    }

    @Test
    void getPreInvoiceAuditListEmptyResult() throws Exception {
        when(preInvoiceAuditService.getPreInvoiceAuditList(anyInt(), anyLong(), anyLong(), anyLong(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyString()))
                .thenReturn(Collections.emptyList());

        ResponseList<List<PreInvoiceAuditDto>> result = controller.getPreInvoiceAuditList(
                1, 1L, 1000L, 1L, 1, 1, 1, 1, 1, "2024-01-01", "2024-12-31", 0, 10, "REGULAR", "PENDING");

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(0, result.getTotal());
    }

    @Test
    void getPreInvoiceAuditListNullResult() throws Exception {
        when(preInvoiceAuditService.getPreInvoiceAuditList(anyInt(), anyLong(), anyLong(), anyLong(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyString()))
                .thenReturn(null);

        ResponseList<List<PreInvoiceAuditDto>> result = controller.getPreInvoiceAuditList(
                1, 1L, 1000L, 1L, 1, 1, 1, 1, 1, "2024-01-01", "2024-12-31", 0, 10, "REGULAR", "PENDING");

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(0, result.getTotal());
    }

    @Test
    void getPreInvoiceAuditListWithNullValues() throws Exception {
        List<PreInvoiceAuditDto> mockList = createMockPreInvoiceAuditList();
        when(preInvoiceAuditService.getPreInvoiceAuditList(isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        ResponseList<List<PreInvoiceAuditDto>> result = controller.getPreInvoiceAuditList(
                null, null, null, null, null, null, null, null, null, null, null, null, null, null, null);

        assertNotNull(result);
    }

    @Test
    void getPreInvoiceAuditListWithSpecialCharacters() throws Exception {
        List<PreInvoiceAuditDto> mockList = createMockPreInvoiceAuditList();
        when(preInvoiceAuditService.getPreInvoiceAuditList(anyInt(), anyLong(), anyLong(), anyLong(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(), eq("OVERTIME"), anyString()))
                .thenReturn(mockList);

        ResponseList<List<PreInvoiceAuditDto>> result = controller.getPreInvoiceAuditList(
                1, 1L, 1000L, 1L, 1, 1, 1, 1, 1, "2024-01-01", "2024-12-31", 0, 10, "OVERTIME", "PENDING");

        assertNotNull(result);
    }

    @Test
    void getPreInvoiceAuditListWithDifferentStatus() throws Exception {
        List<PreInvoiceAuditDto> mockList = createMockPreInvoiceAuditList();
        when(preInvoiceAuditService.getPreInvoiceAuditList(anyInt(), anyLong(), anyLong(), anyLong(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyString(), eq("APPROVED")))
                .thenReturn(mockList);

        ResponseList<List<PreInvoiceAuditDto>> result = controller.getPreInvoiceAuditList(
                1, 1L, 1000L, 1L, 1, 1, 1, 1, 1, "2024-01-01", "2024-12-31", 0, 10, "REGULAR", "APPROVED");

        assertNotNull(result);
    }

    @Test
    void updateDueDateOfInvoiceGroupSuccess() throws Exception {
        when(preInvoiceAuditService.updateDueDateOfInvoiceGroup("2024-12-31", 1, 1L))
                .thenReturn(1);

        Integer result = controller.updateDueDateOfInvoiceGroup("2024-12-31", 1, 1L);

        assertEquals(1, result);
        verify(preInvoiceAuditService, times(1)).updateDueDateOfInvoiceGroup("2024-12-31", 1, 1L);
    }

    @Test
    void updateDueDateOfInvoiceGroupReturnsZero() throws Exception {
        when(preInvoiceAuditService.updateDueDateOfInvoiceGroup(anyString(), anyInt(), anyLong()))
                .thenReturn(0);

        Integer result = controller.updateDueDateOfInvoiceGroup("2024-12-31", 1, 1L);

        assertEquals(0, result);
    }

    @Test
    void updateDueDateOfInvoiceGroupWithSpecialCharacters() throws Exception {
        when(preInvoiceAuditService.updateDueDateOfInvoiceGroup(anyString(), anyInt(), anyLong()))
                .thenReturn(1);

        Integer result = controller.updateDueDateOfInvoiceGroup("<script>alert('test')</script>", 1, 1L);

        assertEquals(1, result);
    }

    @Test
    void updateDueDateOfInvoiceGroupThrowsException() throws Exception {
        when(preInvoiceAuditService.updateDueDateOfInvoiceGroup(anyString(), anyInt(), anyLong()))
                .thenThrow(new RuntimeException("Update failed"));

        assertThrows(RuntimeException.class, () ->
                controller.updateDueDateOfInvoiceGroup("2024-12-31", 1, 1L));
    }

    @Test
    void updateDueDateOfInvoiceGroupWithNullPayDate() throws Exception {
        when(preInvoiceAuditService.updateDueDateOfInvoiceGroup(isNull(), anyInt(), anyLong()))
                .thenReturn(0);

        Integer result = controller.updateDueDateOfInvoiceGroup(null, 1, 1L);

        assertEquals(0, result);
    }

    @Test
    void unconsolidateInvoiceGroupSuccess() throws Exception {
        PreInvoiceAuditDto mockDto = new PreInvoiceAuditDto();
        mockDto.setInvoiceGroupId(1L);
        when(preInvoiceAuditService.unconsolidateInvoiceGroup(1L, 1, 0, "TEST", true))
                .thenReturn(mockDto);

        PreInvoiceAuditDto result = controller.unconsolidateInvoiceGroup(1L, 1, 0, "TEST", true);

        assertNotNull(result);
        assertEquals(1L, result.getInvoiceGroupId());
        verify(preInvoiceAuditService, times(1)).unconsolidateInvoiceGroup(1L, 1, 0, "TEST", true);
    }

    @Test
    void unconsolidateInvoiceGroupReturnsNull() throws Exception {
        when(preInvoiceAuditService.unconsolidateInvoiceGroup(anyLong(), anyInt(), anyInt(), anyString(), anyBoolean()))
                .thenReturn(null);

        PreInvoiceAuditDto result = controller.unconsolidateInvoiceGroup(1L, 1, 0, "TEST", true);

        assertNull(result);
    }

    @Test
    void unconsolidateInvoiceGroupWithSpecialCharacters() throws Exception {
        PreInvoiceAuditDto mockDto = new PreInvoiceAuditDto();
        when(preInvoiceAuditService.unconsolidateInvoiceGroup(anyLong(), anyInt(), anyInt(), anyString(), anyBoolean()))
                .thenReturn(mockDto);

        PreInvoiceAuditDto result = controller.unconsolidateInvoiceGroup(1L, 1, 0, "<script>alert('test')</script>", true);

        assertNotNull(result);
    }

    @Test
    void unconsolidateInvoiceGroupThrowsException() throws Exception {
        when(preInvoiceAuditService.unconsolidateInvoiceGroup(anyLong(), anyInt(), anyInt(), anyString(), anyBoolean()))
                .thenThrow(new RuntimeException("Unconsolidate failed"));

        assertThrows(RuntimeException.class, () ->
                controller.unconsolidateInvoiceGroup(1L, 1, 0, "TEST", true));
    }

    @Test
    void unconsolidateInvoiceGroupAsNonAdmin() throws Exception {
        PreInvoiceAuditDto mockDto = new PreInvoiceAuditDto();
        when(preInvoiceAuditService.unconsolidateInvoiceGroup(anyLong(), anyInt(), anyInt(), anyString(), eq(false)))
                .thenReturn(mockDto);

        PreInvoiceAuditDto result = controller.unconsolidateInvoiceGroup(1L, 1, 0, "TEST", false);

        assertNotNull(result);
    }

    @Test
    void getMessagesOrWarningsSuccess() throws Exception {
        List<TimeCardMessageDto> mockMessages = createMockTimeCardMessages();
        when(preInvoiceAuditService.getMessagesOrWarnings(1L))
                .thenReturn(mockMessages);

        List<TimeCardMessageDto> result = controller.getMessagesOrWarnings(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(preInvoiceAuditService, times(1)).getMessagesOrWarnings(1L);
    }

    @Test
    void getMessagesOrWarningsEmptyList() throws Exception {
        when(preInvoiceAuditService.getMessagesOrWarnings(anyLong()))
                .thenReturn(Collections.emptyList());

        List<TimeCardMessageDto> result = controller.getMessagesOrWarnings(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMessagesOrWarningsNullResult() throws Exception {
        when(preInvoiceAuditService.getMessagesOrWarnings(anyLong()))
                .thenReturn(null);

        List<TimeCardMessageDto> result = controller.getMessagesOrWarnings(1L);

        assertNull(result);
    }

    @Test
    void getMessagesOrWarningsThrowsException() throws Exception {
        when(preInvoiceAuditService.getMessagesOrWarnings(anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getMessagesOrWarnings(1L));
    }

    @Test
    void getInvoiceNotesSuccess() throws Exception {
        List<NoteDto> mockNotes = createMockNotes();
        when(preInvoiceAuditService.getInvoiceNotes(1L))
                .thenReturn(mockNotes);

        List<NoteDto> result = controller.getInvoiceNotes(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(preInvoiceAuditService, times(1)).getInvoiceNotes(1L);
    }

    @Test
    void getInvoiceNotesEmptyList() throws Exception {
        when(preInvoiceAuditService.getInvoiceNotes(anyLong()))
                .thenReturn(Collections.emptyList());

        List<NoteDto> result = controller.getInvoiceNotes(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getInvoiceNotesNullResult() throws Exception {
        when(preInvoiceAuditService.getInvoiceNotes(anyLong()))
                .thenReturn(null);

        List<NoteDto> result = controller.getInvoiceNotes(1L);

        assertNull(result);
    }

    @Test
    void getInvoiceNotesThrowsException() throws Exception {
        when(preInvoiceAuditService.getInvoiceNotes(anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getInvoiceNotes(1L));
    }

    @Test
    void setPreInvoiceAuditServiceWorks() {
        PreInvoiceAuditService newService = mock(PreInvoiceAuditService.class);
        controller.setPreInvoiceAuditService(newService);
        assertNotNull(controller);
    }

    @Test
    void getOfficeIdSuccess() throws Exception {
        when(preInvoiceAuditDao.getBankIdForOfficeLoc(1, 1, 1L))
                .thenReturn(100);

        Integer result = controller.getOfficeId("1", "1", "1", response, request);

        assertEquals(100, result);
        verify(preInvoiceAuditDao, times(1)).getBankIdForOfficeLoc(1, 1, 1L);
    }

    @Test
    void getOfficeIdReturnsNull() throws Exception {
        when(preInvoiceAuditDao.getBankIdForOfficeLoc(anyInt(), anyInt(), anyLong()))
                .thenReturn(null);

        Integer result = controller.getOfficeId("1", "1", "1", response, request);

        assertNull(result);
    }

    @Test
    void getOfficeIdWithSpecialCharacters() throws Exception {
        assertThrows(NumberFormatException.class, () ->
                controller.getOfficeId("<script>alert('test')</script>", "1", "1", response, request));
    }

    @Test
    void getOfficeIdThrowsException() {
        when(preInvoiceAuditDao.getBankIdForOfficeLoc(anyInt(), anyInt(), anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getOfficeId("1", "1", "1", response, request));
    }

    @Test
    void getInvoiceGroupFinalizeStatusSuccess() throws Exception {
        when(preInvoiceAuditDao.getInvoiceGroupFinalizeStatus("1"))
                .thenReturn(1);

        Integer result = controller.getInvoiceGroupFinalizeStatus("1", response, request);

        assertEquals(1, result);
        verify(preInvoiceAuditDao, times(1)).getInvoiceGroupFinalizeStatus("1");
    }

    @Test
    void getInvoiceGroupFinalizeStatusReturnsZero() throws Exception {
        when(preInvoiceAuditDao.getInvoiceGroupFinalizeStatus(anyString()))
                .thenReturn(0);

        Integer result = controller.getInvoiceGroupFinalizeStatus("1", response, request);

        assertEquals(0, result);
    }

    @Test
    void getInvoiceGroupFinalizeStatusThrowsException() {
        when(preInvoiceAuditDao.getInvoiceGroupFinalizeStatus(anyString()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getInvoiceGroupFinalizeStatus("1", response, request));
    }

    @Test
    void getInvoiceGroupFinalizeStatusByBatchIdSuccess() throws Exception {
        when(preInvoiceAuditDao.getInvoiceGroupFinalizeStatusByBatchId(1L))
                .thenReturn(1);

        Integer result = controller.getInvoiceGroupFinalizeStatusByBatchId(1L);

        assertEquals(1, result);
        verify(preInvoiceAuditDao, times(1)).getInvoiceGroupFinalizeStatusByBatchId(1L);
    }

    @Test
    void getInvoiceGroupFinalizeStatusByBatchIdReturnsZero() throws Exception {
        when(preInvoiceAuditDao.getInvoiceGroupFinalizeStatusByBatchId(anyLong()))
                .thenReturn(0);

        Integer result = controller.getInvoiceGroupFinalizeStatusByBatchId(1L);

        assertEquals(0, result);
    }

    @Test
    void getInvoiceGroupFinalizeStatusByBatchIdThrowsException() throws Exception {
        when(preInvoiceAuditDao.getInvoiceGroupFinalizeStatusByBatchId(anyLong()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getInvoiceGroupFinalizeStatusByBatchId(1L));
    }

    @Test
    void hotBudgetReportSuccess() throws Exception {
        File mockFile = new File("HotBudgetReport_test.xlsx");
        when(submitReportService.hotBudgetReport(1L, 1L, 1000L, 1, response))
                .thenReturn(mockFile);

        FileSystemResource result = controller.hotBudgetReport(1L, 1L, 1000L, 1, response);

        assertNotNull(result);
        verify(submitReportService, times(1)).hotBudgetReport(1L, 1L, 1000L, 1, response);
    }

    @Test
    void hotBudgetReportReturnsNull() throws Exception {
        when(submitReportService.hotBudgetReport(anyLong(), anyLong(), anyLong(), anyInt(), any()))
                .thenReturn(null);

        FileSystemResource result = controller.hotBudgetReport(1L, 1L, 1000L, 1, response);

        assertNull(result);
    }

    @Test
    void hotBudgetReportThrowsException() {
        when(submitReportService.hotBudgetReport(anyLong(), anyLong(), anyLong(), anyInt(), any()))
                .thenThrow(new RuntimeException("Report generation failed"));

        assertThrows(RuntimeException.class, () ->
                controller.hotBudgetReport(1L, 1L, 1000L, 1, response));
    }

    @Test
    void hotBudgetReportWithNullBatchId() throws Exception {
        File mockFile = new File("HotBudgetReport_test.xlsx");
        when(submitReportService.hotBudgetReport(isNull(), anyLong(), anyLong(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.hotBudgetReport(null, 1L, 1000L, 1, response);

        assertNotNull(result);
    }

    @Test
    void hotBudgetReportWithNullInvoiceGroupId() throws Exception {
        File mockFile = new File("HotBudgetReport_test.xlsx");
        when(submitReportService.hotBudgetReport(anyLong(), isNull(), anyLong(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.hotBudgetReport(1L, null, 1000L, 1, response);

        assertNotNull(result);
    }

    @Test
    void hotBudgetReportWithNullInvoiceNumber() throws Exception {
        File mockFile = new File("HotBudgetReport_test.xlsx");
        when(submitReportService.hotBudgetReport(anyLong(), anyLong(), isNull(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.hotBudgetReport(1L, 1L, null, 1, response);

        assertNotNull(result);
    }

    @Test
    void hotBudgetReportWithZeroIsTcRequest() throws Exception {
        File mockFile = new File("HotBudgetReport_test.xlsx");
        when(submitReportService.hotBudgetReport(anyLong(), anyLong(), anyLong(), eq(0), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.hotBudgetReport(1L, 1L, 1000L, 0, response);

        assertNotNull(result);
    }

    private List<PreInvoiceAuditDto> createMockPreInvoiceAuditList() {
        List<PreInvoiceAuditDto> list = new ArrayList<>();

        PreInvoiceAuditDto dto1 = new PreInvoiceAuditDto();
        dto1.setInvoiceGroupId(1L);
        dto1.setInvoiceNumber(1000L);
        dto1.setBatchId(1L);
        dto1.setTotalCount(2);

        PreInvoiceAuditDto dto2 = new PreInvoiceAuditDto();
        dto2.setInvoiceGroupId(2L);
        dto2.setInvoiceNumber(1001L);
        dto2.setBatchId(2L);
        dto2.setTotalCount(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private List<TimeCardMessageDto> createMockTimeCardMessages() {
        List<TimeCardMessageDto> list = new ArrayList<>();

        TimeCardMessageDto msg1 = new TimeCardMessageDto();
        msg1.setComputeMessage("Test message 1");
        msg1.setSeverity("WARNING");

        TimeCardMessageDto msg2 = new TimeCardMessageDto();
        msg2.setComputeMessage("Test message 2");
        msg2.setSeverity("ERROR");

        list.add(msg1);
        list.add(msg2);

        return list;
    }

    private List<NoteDto> createMockNotes() {
        List<NoteDto> list = new ArrayList<>();

        NoteDto note1 = new NoteDto();
        note1.setTextId(1);
        note1.setNote("Test note 1");

        NoteDto note2 = new NoteDto();
        note2.setTextId(2);
        note2.setNote("Test note 2");

        list.add(note1);
        list.add(note2);

        return list;
    }
}

