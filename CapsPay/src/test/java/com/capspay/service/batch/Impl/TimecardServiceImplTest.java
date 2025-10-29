package com.capspay.service.batch.Impl;

import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.controller.common.CommonController;
import com.capspay.controller.timecard.HourTimecardController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.NoteDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dao.system.WorkStatusDao;
import com.capspay.dao.system.WorkZoneDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.FringeDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.setup.ContractUnionScheduleService;
import com.capspay.service.timecard.*;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.utils.EmailService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TimecardServiceImplTest {

    @Mock
    TimecardDao timecardDao;
    @Mock
    HourTimecardDao hourTimecardDao;
    @Mock
    NoteDao noteDao;
    @Mock
    ProjectLocationDao projectLocationDao;
    @Mock
    TimecardMessageDao timecardMsgeDao;
    @Mock
    EmailService emailService;
    @Mock
    AutomationTimecardService automationTimecardService;
    @Mock
    StudioPlusOrganizationService studioPlusOrganizationService;
    @Mock
    SubmitReportDao submitReportDao;
    @Mock
    CommonDao commonDao;
    @Mock
    CommonController commonController;
    @Mock
    PayrollModificationsNotifierDao payrollModificationsNotifierDao;
    @Mock
    FringeDao fringeDao;
    @Mock
    FringeService fringeService;
    @Mock
    TimecardIoService timecardIoService;
    @Mock
    ContractUnionDao contractUnionDao;
    @Mock
    HourTimecardController hourTimecardController;
    @Mock
    ContractUnionScheduleService contractUnionScheduleService;
    @Mock
    TimecardService timecardService;
    @Mock
    HourTimecardService hourTimecardService;
    @Mock
    HtgDeductionService htgDeductionService;
    @Mock
    TimecardEventProducerFPSProxy timecardEventProducerFPSProxy;
    @Mock
    BatchEventProducerFPSProxy batchEventProducerFPSProxy;
    @Mock
    WorkZoneDao workZoneDao;
    @Mock
    WorkStatusDao workStatusDao;
    @Mock
    private ProjectEmployeeDao projectEmployeeDao;
    @Mock
    private ClientEmployeeDao clientEmployeeDao;
    @Mock
    private CrewTimecardService crewTimecardService;
    @Mock
    private EorEmployeeDao eorEmployeeDao;
    @Mock
    private BatchDao batchDao;
    @Mock
    private CrewTimecardDao crewTimecardDao;

    @InjectMocks
    private TimecardServiceImpl timecardServiceImpl;

    @Test
    void getTimecardsList() throws Exception {
        //GIVEN
        List<TimecardDto> timecardDtoList = new ArrayList<>();
        when(timecardDao.getTimecardsList(anyLong(), anyString(), anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyString())).thenReturn(timecardDtoList);
        //WHEN
        List<TimecardDto> timecardsList = timecardServiceImpl.getTimecardsList(1L, "search", 0, 1, 1, 1, "sortBy", "sortOrder", 0, 0, "filter");
        //THEN
        assertThat(timecardsList).isEmpty();
    }

    @Test
    void getTimecardsList_exceptionThrown() throws Exception {
        //GIVEN
        List<TimecardDto> timecardDtoList = new ArrayList<>();
        when(timecardDao.getTimecardsList(anyLong(), anyString(), anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyString())).thenThrow(new RuntimeException("error occurred while fetching timecards"));
        //WHEN-THEN
        assertThatThrownBy(() -> timecardServiceImpl.getTimecardsList(1L, "search", 0, 1, 1, 1, "sortBy", "sortOrder", 0, 0, "filter")).isInstanceOf(RuntimeException.class).hasMessage("error occurred while fetching timecards");

    }

    @Test
    void getFpsTimecardWarningMessages_returnsWarningMessages() {
        //GIVEN - Messages with severity 'W' and process type 'FPSERRORS'
        List<String> expectedMessages = new ArrayList<>();
        expectedMessages.add("FPS Warning Message 1");
        expectedMessages.add("FPS Warning Message 2");
        expectedMessages.add("FPS Warning Message 3");

        when(timecardMsgeDao.getFpsTimecardWarningMessages(anyInt())).thenReturn(expectedMessages);

        //WHEN
        List<String> actualMessages = timecardServiceImpl.getFpsTimecardWarningMessages(123);

        //THEN
        assertThat(actualMessages).isNotEmpty();
        assertThat(actualMessages).hasSize(3);
        assertThat(actualMessages).containsExactly("FPS Warning Message 1", "FPS Warning Message 2", "FPS Warning Message 3");
    }

    @Test
    void getFpsTimecardWarningMessages_returnsEmptyListWhenNoMessages() {
        //GIVEN - No FPS warning messages for the timecard
        when(timecardMsgeDao.getFpsTimecardWarningMessages(anyInt())).thenReturn(new ArrayList<>());

        //WHEN
        List<String> actualMessages = timecardServiceImpl.getFpsTimecardWarningMessages(456);

        //THEN
        assertThat(actualMessages).isEmpty();
    }

    @Test
    void getFpsTimecardWarningMessages_returnsSingleMessage() {
        //GIVEN - Single FPS warning message
        List<String> expectedMessages = new ArrayList<>();
        expectedMessages.add("Single FPS Warning");

        when(timecardMsgeDao.getFpsTimecardWarningMessages(anyInt())).thenReturn(expectedMessages);

        //WHEN
        List<String> actualMessages = timecardServiceImpl.getFpsTimecardWarningMessages(789);

        //THEN
        assertThat(actualMessages).isNotEmpty();
        assertThat(actualMessages).hasSize(1);
        assertThat(actualMessages.get(0)).isEqualTo("Single FPS Warning");
    }

    @Test
    void getFpsTimecardWarningMessages_exceptionThrown() {
        //GIVEN - DAO throws exception
        when(timecardMsgeDao.getFpsTimecardWarningMessages(anyInt())).thenThrow(new RuntimeException("Database connection error"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardServiceImpl.getFpsTimecardWarningMessages(999))
            .isInstanceOf(RuntimeException.class)
            .hasMessage("Database connection error");
    }

    @Test
    void getTimecardDetailsByBatchId_returnsTimecardDetailsWithEmployeeFields() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12345L;
        Integer tcOutputId = 1;
        Integer expenseOutputId = 2;

        List<Map<String, Object>> tcDetails = new ArrayList<>();
        Map<String, Object> tcDetail = new java.util.HashMap<>();
        tcDetail.put("timecardHeaderId", 12345L);
        tcDetail.put("batchId", 100L);
        tcDetail.put("batchStatus", "APPROVED");
        tcDetail.put("isCalcError", false);
        tcDetail.put("updatedOn", "2025-10-28");
        tcDetail.put("updatedBy", "testUser");
        tcDetail.put("headerItemId", "H001");
        tcDetail.put("timecardType", "CREW");
        tcDetail.put("startOfWeek", "2025-10-20");
        tcDetail.put("projectId", 500);
        tcDetail.put("notes", "Test notes");
        tcDetail.put("isCfwtExempt", false);
        tcDetail.put("isPayPremiumOt", false);
        tcDetail.put("projectLocationId", 1);
        tcDetail.put("rateUnit", "HOURLY");
        tcDetail.put("guaranteeDays", 0);
        tcDetail.put("hireLocationId", 1);
        tcDetail.put("projectLocationName", "Studio A");
        tcDetail.put("hireLocationCode", "LA");
        tcDetail.put("hireLocationName", "Los Angeles");
        tcDetail.put("eorEmployeeId", 999);
        tcDetail.put("eorId", 123);
        tcDetail.put("employeeTypeId", 456);
        tcDetail.put("employeeType", "W2");
        tcDetail.put("occCode", "OCC001");
        tcDetail.put("occDesc", "Camera Operator");
        tcDetail.put("unionId", "IA");
        tcDetail.put("unionLocalId", 600);
        tcDetail.put("unionDescription", "IATSE Local 600");
        tcDetail.put("negotiationRate", "50.00");
        tcDetail.put("guaranteeHours", "8.00");
        tcDetail.put("timecardDayId", 1L);
        tcDetail.put("gridDate", "2025-10-20");
        tcDetail.put("isHalfDay", false);
        tcDetail.put("timeIn", "8.00");
        tcDetail.put("timeOut", "17.00");
        tcDetail.put("isNdb", false);
        tcDetails.add(tcDetail);

        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, tcOutputId)).thenReturn(tcDetails);
        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, expenseOutputId)).thenReturn(new ArrayList<>());

        //WHEN
        String result = timecardServiceImpl.getTimecardDetailsByBatchId(timecardHeaderId);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isNotEmpty();
        assertThat(result).contains("\"eorId\":123");
        assertThat(result).contains("\"employeeTypeId\":456");
        assertThat(result).contains("\"empType\":\"W2\"");
        assertThat(result).contains("\"batchId\":100");
        assertThat(result).contains("\"batchStatus\":\"APPROVED\"");
    }

    @Test
    void getTimecardDetailsByBatchId_returnsEmptyWhenNoTimecardDetailsFound() throws Exception {
        //GIVEN
        Long timecardHeaderId = 99999L;
        Integer tcOutputId = 1;

        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, tcOutputId)).thenReturn(new ArrayList<>());

        //WHEN
        String result = timecardServiceImpl.getTimecardDetailsByBatchId(timecardHeaderId);

        //THEN
        assertThat(result).isEmpty();
    }

    @Test
    void getTimecardDetailsByBatchId_handlesNullEmployeeFieldsGracefully() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12345L;
        Integer tcOutputId = 1;
        Integer expenseOutputId = 2;

        List<Map<String, Object>> tcDetails = new ArrayList<>();
        Map<String, Object> tcDetail = new java.util.HashMap<>();
        tcDetail.put("timecardHeaderId", 12345L);
        tcDetail.put("batchId", 100L);
        tcDetail.put("batchStatus", "PENDING");
        tcDetail.put("isCalcError", false);
        tcDetail.put("updatedOn", "2025-10-28");
        tcDetail.put("updatedBy", "testUser");
        tcDetail.put("headerItemId", "H001");
        tcDetail.put("timecardType", "CREW");
        tcDetail.put("startOfWeek", "2025-10-20");
        tcDetail.put("projectId", 500);
        tcDetail.put("eorEmployeeId", 999);
        tcDetail.put("eorId", null);
        tcDetail.put("employeeTypeId", null);
        tcDetail.put("employeeType", null);
        tcDetail.put("occCode", "OCC001");
        tcDetail.put("occDesc", "Camera Operator");
        tcDetail.put("unionId", "IA");
        tcDetail.put("unionLocalId", 600);
        tcDetail.put("unionDescription", "IATSE Local 600");
        tcDetail.put("timecardDayId", 1L);
        tcDetail.put("gridDate", "2025-10-20");
        tcDetails.add(tcDetail);

        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, tcOutputId)).thenReturn(tcDetails);
        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, expenseOutputId)).thenReturn(new ArrayList<>());

        //WHEN
        String result = timecardServiceImpl.getTimecardDetailsByBatchId(timecardHeaderId);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isNotEmpty();
    }

    @Test
    void getTimecardDetailsByBatchId_includesMultipleTimecards() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12345L;
        Integer tcOutputId = 1;
        Integer expenseOutputId = 2;

        List<Map<String, Object>> tcDetails = new ArrayList<>();

        Map<String, Object> tcDetail1 = new java.util.HashMap<>();
        tcDetail1.put("timecardHeaderId", 12345L);
        tcDetail1.put("batchId", 100L);
        tcDetail1.put("batchStatus", "APPROVED");
        tcDetail1.put("isCalcError", false);
        tcDetail1.put("updatedOn", "2025-10-28");
        tcDetail1.put("updatedBy", "testUser");
        tcDetail1.put("eorEmployeeId", 999);
        tcDetail1.put("eorId", 123);
        tcDetail1.put("employeeTypeId", 1);
        tcDetail1.put("employeeType", "W2");
        tcDetail1.put("timecardDayId", 1L);
        tcDetail1.put("gridDate", "2025-10-20");
        tcDetail1.put("projectId", 500);
        tcDetail1.put("unionId", "IA");
        tcDetail1.put("unionLocalId", 600);
        tcDetails.add(tcDetail1);

        Map<String, Object> tcDetail2 = new java.util.HashMap<>();
        tcDetail2.put("timecardHeaderId", 12346L);
        tcDetail2.put("batchId", 100L);
        tcDetail2.put("batchStatus", "APPROVED");
        tcDetail2.put("isCalcError", false);
        tcDetail2.put("updatedOn", "2025-10-28");
        tcDetail2.put("updatedBy", "testUser");
        tcDetail2.put("eorEmployeeId", 888);
        tcDetail2.put("eorId", 456);
        tcDetail2.put("employeeTypeId", 2);
        tcDetail2.put("employeeType", "1099");
        tcDetail2.put("timecardDayId", 2L);
        tcDetail2.put("gridDate", "2025-10-20");
        tcDetail2.put("projectId", 500);
        tcDetail2.put("unionId", "IA");
        tcDetail2.put("unionLocalId", 600);
        tcDetails.add(tcDetail2);

        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, tcOutputId)).thenReturn(tcDetails);
        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, expenseOutputId)).thenReturn(new ArrayList<>());

        //WHEN
        String result = timecardServiceImpl.getTimecardDetailsByBatchId(timecardHeaderId);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).contains("\"eorId\":123");
        assertThat(result).contains("\"eorId\":456");
        assertThat(result).contains("\"empType\":\"W2\"");
        assertThat(result).contains("\"empType\":\"1099\"");
    }

    @Test
    void getTimecardDetailsByBatchId_includesExpenseDetails() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12345L;
        Integer tcOutputId = 1;
        Integer expenseOutputId = 2;

        List<Map<String, Object>> tcDetails = new ArrayList<>();
        Map<String, Object> tcDetail = new java.util.HashMap<>();
        tcDetail.put("timecardHeaderId", 12345L);
        tcDetail.put("batchId", 100L);
        tcDetail.put("batchStatus", "APPROVED");
        tcDetail.put("isCalcError", false);
        tcDetail.put("updatedOn", "2025-10-28");
        tcDetail.put("updatedBy", "testUser");
        tcDetail.put("eorEmployeeId", 999);
        tcDetail.put("eorId", 123);
        tcDetail.put("employeeTypeId", 1);
        tcDetail.put("employeeType", "W2");
        tcDetail.put("timecardDayId", 1L);
        tcDetail.put("gridDate", "2025-10-20");
        tcDetail.put("projectId", 500);
        tcDetail.put("unionId", "IA");
        tcDetail.put("unionLocalId", 600);
        tcDetails.add(tcDetail);

        List<Map<String, Object>> expenseList = new ArrayList<>();
        Map<String, Object> expense = new java.util.HashMap<>();
        expense.put("timecardExpenseId", 1L);
        expense.put("expenseDate", "2025-10-20");
        expense.put("expenseItemId", "EXP001");
        expense.put("expenseName", "Mileage");
        expense.put("expenseDefId", 10);
        expense.put("expenseQuantity", "100");
        expense.put("expenseRate", "0.67");
        expense.put("expenseTotal", "67.00");
        expenseList.add(expense);

        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, tcOutputId)).thenReturn(tcDetails);
        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, expenseOutputId)).thenReturn(expenseList);

        //WHEN
        String result = timecardServiceImpl.getTimecardDetailsByBatchId(timecardHeaderId);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).contains("\"eorId\":123");
        assertThat(result).contains("reimbursements");
        assertThat(result).contains("\"expenseName\":\"Mileage\"");
    }


    @Test
    void getTimecardDetailsByBatchId_returnsEmptyString_whenNumericFieldsAreInvalid() throws Exception {
        //GIVEN - Test that the method handles NumberFormatException gracefully
        Long timecardHeaderId = 12345L;
        Integer tcOutputId = 1;

        List<Map<String, Object>> tcDetails = new ArrayList<>();
        Map<String, Object> tcDetail = new HashMap<>();
        tcDetail.put("timecardHeaderId", 12345L);
        tcDetail.put("batchId", 100L);
        tcDetail.put("batchStatus", "APPROVED");
        tcDetail.put("isCalcError", false);
        tcDetail.put("updatedOn", "2025-10-28");
        tcDetail.put("updatedBy", "testUser");
        tcDetail.put("eorEmployeeId", "not_a_number"); // Invalid value that will cause NumberFormatException
        tcDetail.put("eorId", 123);
        tcDetail.put("employeeTypeId", 1);
        tcDetail.put("employeeType", "W2");
        tcDetail.put("timecardDayId", 1L);
        tcDetail.put("gridDate", "2025-10-20");
        tcDetail.put("projectId", 500);
        tcDetails.add(tcDetail);

        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, tcOutputId)).thenReturn(tcDetails);

        //WHEN
        String result = timecardServiceImpl.getTimecardDetailsByBatchId(timecardHeaderId);

        //THEN - Method should handle the exception and return empty string
        assertThat(result).isEmpty();
    }

    @Test
    void getTimecardDetailsByBatchId_returnsEmptyString_whenEorIdIsInvalid() throws Exception {
        //GIVEN - Test that the method handles NumberFormatException gracefully for eorId
        Long timecardHeaderId = 12345L;
        Integer tcOutputId = 1;

        List<Map<String, Object>> tcDetails = new ArrayList<>();
        Map<String, Object> tcDetail = new HashMap<>();
        tcDetail.put("timecardHeaderId", 12345L);
        tcDetail.put("batchId", 100L);
        tcDetail.put("batchStatus", "APPROVED");
        tcDetail.put("isCalcError", false);
        tcDetail.put("updatedOn", "2025-10-28");
        tcDetail.put("updatedBy", "testUser");
        tcDetail.put("eorEmployeeId", 999);
        tcDetail.put("eorId", "invalid"); // Invalid value that will cause NumberFormatException
        tcDetail.put("employeeTypeId", 1);
        tcDetail.put("employeeType", "W2");
        tcDetail.put("timecardDayId", 1L);
        tcDetail.put("gridDate", "2025-10-20");
        tcDetail.put("projectId", 500);
        tcDetails.add(tcDetail);

        when(timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, tcOutputId)).thenReturn(tcDetails);

        //WHEN
        String result = timecardServiceImpl.getTimecardDetailsByBatchId(timecardHeaderId);

        //THEN - Method should handle the exception and return empty string
        assertThat(result).isEmpty();
    }




}