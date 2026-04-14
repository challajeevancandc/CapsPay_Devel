package com.capspay.controller.eor;

import com.capspay.controller.reports.SubmitReportController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.eor.UploadAPIDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.eor.*;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.setup.InvoiceDataVO;
import com.capspay.queue.CommonProducer;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.service.eor.InvoiceBalanceService;
import com.capspay.service.eor.InvoicePacketService;
import com.capspay.service.eor.InvoiceService;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.utils.EmailService;
import com.capspay.utils.ResponseList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class InvoiceControllerTest {

    @Mock
    private InvoiceService invoiceService;

    @Mock
    private GtnCalculationService gtnCalculationService;

    @Mock
    private CommonProducer gtnProducer;

    @Mock
    private PreInvoiceAuditService preInvoiceAuditService;

    @Mock
    private HttpServletResponse response;

    @Mock
    private HttpServletRequest request;


    @InjectMocks
    private InvoiceController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getInvoiceListSuccess() throws Exception {
        List<PreInvoiceAuditDto> mockList = createMockPreInvoiceAuditList();
        when(invoiceService.getInvoiceList(anyInt(), anyLong(), anyLong(), anyLong(), anyInt(),
                anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyInt(),
                anyString(), anyString(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<List<PreInvoiceAuditDto>> result = controller.getInvoiceList(1, 1L, 1L, 1L, 1,
                1, 1, "Regular", "Active", 1, 1, 1, "2024-01-01", "2024-12-31", 0, 10);

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        assertTrue(result.getSuccess());
        assertEquals(100, result.getTotal());
    }

    @Test
    void getInvoiceListEmptyResult() throws Exception {
        when(invoiceService.getInvoiceList(anyInt(), anyLong(), anyLong(), anyLong(), anyInt(),
                anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyInt(),
                anyString(), anyString(), anyInt(), anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        ResponseList<List<PreInvoiceAuditDto>> result = controller.getInvoiceList(1, 1L, 1L, 1L, 1,
                1, 1, "Regular", "Active", 1, 1, 1, "2024-01-01", "2024-12-31", 0, 10);

        assertNotNull(result);
        assertTrue(result.getData().isEmpty());
        assertEquals(0, result.getTotal());
    }

    @Test
    void unFinalizeInvoiceSuccess() throws Exception {
        List<UnfinalizeInvoiceDto> mockList = createMockUnfinalizeInvoiceList();
        when(preInvoiceAuditService.checkForPrintCheckStatus(anyString()))
                .thenReturn(Collections.emptyList());
        when(invoiceService.unFinalizeInvoice(anyList(), anyBoolean()))
                .thenReturn(1);

        Integer result = controller.unFinalizeInvoice(mockList, true);

        assertNotNull(result);
        assertEquals(1, result);
        verify(invoiceService, times(1)).unFinalizeInvoice(anyList(), anyBoolean());
    }

    @Test
    void unFinalizeInvoiceThrowsExceptionForConcurrency() throws Exception {
        List<UnfinalizeInvoiceDto> mockList = createMockUnfinalizeInvoiceList();
        mockList.get(0).setInvoiceGroupStatus("Processed");
        List<InvoiceGroupStatusDto> statusList = createMockInvoiceGroupStatusList();
        when(preInvoiceAuditService.checkForPrintCheckStatus(anyString()))
                .thenReturn(statusList);

        assertThrows(Exception.class, () -> controller.unFinalizeInvoice(mockList, true));
    }

    @Test
    void updateInvoiceGroupOnHoldSuccess() throws Exception {
        when(invoiceService.updateInvoiceGroupOnHold(anyString(), anyInt()))
                .thenReturn(1);
        when(gtnProducer.sendToQueue(anyString(), anyString(), any(), anyString(), anyString()))
                .thenReturn(true);

        Integer result = controller.updateInvoiceGroupOnHold("1,2,3", 1, 1);

        assertNotNull(result);
        assertEquals(1, result);
        verify(invoiceService, times(1)).updateInvoiceGroupOnHold(anyString(), anyInt());
    }

    @Test
    void updateAchDebitSuccess() {
        when(invoiceService.updateAchDebit(anyLong(), anyInt())).thenReturn(1);

        assertDoesNotThrow(() -> controller.updateAchDebit(1L));

        verify(invoiceService, times(1)).updateAchDebit(anyLong(), anyInt());
    }

    @Test
    void updateAchDebitUnclickSuccess() {
        InvoiceGroupDto mockDto = new InvoiceGroupDto();
        mockDto.setIsSentToAccounting(0);
        mockDto.setIsInvoiceLockedForACHDebit(0);
        when(gtnCalculationService.getInvoiceGroupById(anyLong()))
                .thenReturn(mockDto);
        when(invoiceService.updateAchDebit(anyLong(), anyInt())).thenReturn(1);

        assertDoesNotThrow(() -> controller.updateAchDebitUnclick(1L));

        verify(invoiceService, times(1)).updateAchDebit(anyLong(), anyInt());
    }

    @Test
    void updateAchDebitUnclickThrowsException() {
        InvoiceGroupDto mockDto = new InvoiceGroupDto();
        mockDto.setIsSentToAccounting(1);
        when(gtnCalculationService.getInvoiceGroupById(anyLong()))
                .thenReturn(mockDto);

        assertThrows(Exception.class, () -> controller.updateAchDebitUnclick(1L));
    }

    @Test
    void remapFringesSuccess() throws Exception {
        PostGtnDto mockDto = new PostGtnDto();
        mockDto.setProcedureReturnCode(1);
        when(invoiceService.remapFringes(anyLong(), anyInt()))
                .thenReturn(mockDto);
        doNothing().when(gtnCalculationService).updateInvoiceGroupStatus(anyLong(), anyString());

        PostGtnDto result = controller.remapFringes(1L, 1);

        assertNotNull(result);
        assertEquals(1, result.getProcedureReturnCode());
        verify(invoiceService, times(1)).remapFringes(anyLong(), anyInt());
    }

    @Test
    void remapFringesWithError() throws Exception {
        PostGtnDto mockDto = new PostGtnDto();
        mockDto.setProcedureReturnCode(-1);
        when(invoiceService.remapFringes(anyLong(), anyInt()))
                .thenReturn(mockDto);
        doNothing().when(gtnCalculationService).updateInvoiceGroupStatus(anyLong(), anyString());

        PostGtnDto result = controller.remapFringes(1L, 1);

        assertNotNull(result);
        assertEquals(-1, result.getProcedureReturnCode());
    }

    @Test
    void checkACHDebitToConfirmOrNotSuccess() throws Exception {
        when(invoiceService.checkACHDebitToConfirmOrNot(anyString()))
                .thenReturn("YES");

        String result = controller.checkACHDebitToConfirmOrNot("1,2,3");

        assertNotNull(result);
        assertEquals("YES", result);
    }

    @Test
    void addDDEffectiveDateSuccess() throws Exception {
        List<String> mockInvoiceList = new ArrayList<>();
        mockInvoiceList.add("1");
        when(invoiceService.getInvoiceGroupByInvoiceGroupID(anyString()))
                .thenReturn(mockInvoiceList);
        doNothing().when(invoiceService).updateInvoiceGroup(anyString(), any(Date.class), anyInt());

        String result = controller.addDDEffectiveDate("2027-12-31", "1,2,3", 1);

        assertNotNull(result);
        assertEquals("Success", result);
    }

    @Test
    void addDDEffectiveDateThrowsExceptionWhenInvoiceGroupIdsNull() {
        assertThrows(Exception.class, () -> controller.addDDEffectiveDate("2027-12-31", null, 1));
    }

    @Test
    void addDDEffectiveDateThrowsExceptionWhenDateNull() {
        assertThrows(Exception.class, () -> controller.addDDEffectiveDate(null, "1,2,3", 1));
    }


    @Test
    void getInvoiceDataByIdSuccess() throws Exception {
        List<InvoiceDataVO> mockList = createMockInvoiceDataVOList();
        when(gtnCalculationService.getInvoiceDataByInvoiceNumber(anyString()))
                .thenReturn(mockList);

        List<InvoiceDataVO> result = controller.getInvoiceDataById("1,2,3", response, request);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void saveOrupdateApproveStatusSuccess() throws Exception {
        List<String> invoiceGroupIdList = new ArrayList<>();
        invoiceGroupIdList.add("1");
        invoiceGroupIdList.add("2");
        doNothing().when(invoiceService).saveApproved(anyList(), anyInt());

        assertDoesNotThrow(() -> controller.saveOrupdateApproveStatus(invoiceGroupIdList, 1));

        verify(invoiceService, times(1)).saveApproved(anyList(), anyInt());
    }

    private List<PreInvoiceAuditDto> createMockPreInvoiceAuditList() {
        List<PreInvoiceAuditDto> list = new ArrayList<>();
        PreInvoiceAuditDto dto1 = new PreInvoiceAuditDto();
        dto1.setTotalCount(100);
        list.add(dto1);

        PreInvoiceAuditDto dto2 = new PreInvoiceAuditDto();
        dto2.setTotalCount(100);
        list.add(dto2);

        return list;
    }

    private List<UnfinalizeInvoiceDto> createMockUnfinalizeInvoiceList() {
        List<UnfinalizeInvoiceDto> list = new ArrayList<>();
        UnfinalizeInvoiceDto dto = new UnfinalizeInvoiceDto();
        dto.setInvoiceGroupId(1L);
        dto.setInvoiceGroupStatus("Active");
        dto.setBatchType("Regular");
        dto.setUserId(1);
        list.add(dto);
        return list;
    }

    private List<InvoiceGroupStatusDto> createMockInvoiceGroupStatusList() {
        List<InvoiceGroupStatusDto> list = new ArrayList<>();
        InvoiceGroupStatusDto dto = new InvoiceGroupStatusDto();
        dto.setIsCheckPrinted(1L);
        dto.setIsFinalized(1L);
        list.add(dto);
        return list;
    }

    private List<InvoiceDataVO> createMockInvoiceDataVOList() {
        List<InvoiceDataVO> list = new ArrayList<>();
        list.add(new InvoiceDataVO());
        list.add(new InvoiceDataVO());
        return list;
    }
}
