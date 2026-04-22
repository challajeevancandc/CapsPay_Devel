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
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.timecard.HomeStateDto;
import com.capspay.dto.timecard.ImportTimecardMessageDto;
import com.capspay.model.timecard.TimecardHeader;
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
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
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

    // Positive test cases for cloneTimecards
    @Test
    void cloneTimecards_success() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        TimecardHeader clonedTimecard2 = new TimecardHeader();
        clonedTimecard2.setTimecardHeaderId(12092385L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard1);
        expectedClonedTimecards.add(clonedTimecard2);

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
        assertThat(result.get(1).getTimecardHeaderId()).isEqualTo(12092385L);
    }

    @Test
    void cloneTimecards_emptyList() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_exceptionThrown() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .thenThrow(new RuntimeException("Error cloning timecards"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Error cloning timecards");
    }

    // Negative test cases for cloneTimecards
    @Test
    void cloneTimecards_nullTimecardHeaderId() throws Exception {
        //GIVEN
        Long timecardHeaderId = null;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_invalidTimecardHeaderId() throws Exception {
        //GIVEN
        Long timecardHeaderId = -1L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_zeroTimecardHeaderId() throws Exception {
        //GIVEN
        Long timecardHeaderId = 0L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_nullEorEmployeeIds() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = null;
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_emptyEorEmployeeIds() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_nullUpdateUser() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = null;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_databaseError() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .thenThrow(new RuntimeException("Database connection failed"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Database connection failed");
    }

    @Test
    void cloneTimecards_sqlException() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .thenThrow(new RuntimeException("SQL syntax error in stored procedure"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("SQL syntax error");
    }

    @Test
    void cloneTimecards_timecardNotFound() throws Exception {
        //GIVEN
        Long timecardHeaderId = 99999999L; // Non-existent ID
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    // Additional test cases
    @Test
    void cloneTimecards_multipleTimecards_success() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3,4,5";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        TimecardHeader clonedTimecard2 = new TimecardHeader();
        clonedTimecard2.setTimecardHeaderId(12092385L);

        TimecardHeader clonedTimecard3 = new TimecardHeader();
        clonedTimecard3.setTimecardHeaderId(12092386L);

        TimecardHeader clonedTimecard4 = new TimecardHeader();
        clonedTimecard4.setTimecardHeaderId(12092387L);

        TimecardHeader clonedTimecard5 = new TimecardHeader();
        clonedTimecard5.setTimecardHeaderId(12092388L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard1);
        expectedClonedTimecards.add(clonedTimecard2);
        expectedClonedTimecards.add(clonedTimecard3);
        expectedClonedTimecards.add(clonedTimecard4);
        expectedClonedTimecards.add(clonedTimecard5);

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(5);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
        assertThat(result.get(4).getTimecardHeaderId()).isEqualTo(12092388L);
    }

    @Test
    void cloneTimecards_singleTimecard_success() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard = new TimecardHeader();
        clonedTimecard.setTimecardHeaderId(12092384L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard);

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
    }

    @Test
    void cloneTimecards_largeNumberOfEmployees() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20";
        Integer updateUser = 100;

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        for (int i = 0; i < 20; i++) {
            TimecardHeader tc = new TimecardHeader();
            tc.setTimecardHeaderId(12092384L + i);
            expectedClonedTimecards.add(tc);
        }

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(20);
    }

    @Test
    void cloneTimecards_specialCharactersInEmployeeIds() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3;4";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_duplicateEmployeeIds() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,2,3,3,3";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        TimecardHeader clonedTimecard2 = new TimecardHeader();
        clonedTimecard2.setTimecardHeaderId(12092385L);

        TimecardHeader clonedTimecard3 = new TimecardHeader();
        clonedTimecard3.setTimecardHeaderId(12092386L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard1);
        expectedClonedTimecards.add(clonedTimecard2);
        expectedClonedTimecards.add(clonedTimecard3);

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(3);
    }

    @Test
    void cloneTimecards_whitespaceInEmployeeIds() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = " 1 , 2 , 3 ";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard1);

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isNotEmpty();
    }

    @Test
    void cloneTimecards_singleEmployeeId() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "12345";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard = new TimecardHeader();
        clonedTimecard.setTimecardHeaderId(12092384L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard);

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
    }

    @Test
    void cloneTimecards_invalidEmployeeIdFormat() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "abc,def,123";
        Integer updateUser = 100;

        when(timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardServiceImpl.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    // --- CPY-4353: matchEorEmployeeToTimecard homestate auto-update tests ---

    private void setupCommonMatchMocks(Integer projectEmployeeId, Long timecardHeaderId) throws Exception {
        ProjectEmployeeDto oldPe = new ProjectEmployeeDto();
        oldPe.setProjectId(500);
        oldPe.setClientId(10);
        oldPe.setClientEmployeeId(99);
        oldPe.setContractId(1);
        oldPe.setContractUnionId(2);
        oldPe.setContractUnionScheduleId(3);

        ClientEmployeeDto existingCe = new ClientEmployeeDto();
        existingCe.setClientEmployeeId(55);

        when(projectEmployeeDao.getProjectEmployeeOccupationList(projectEmployeeId)).thenReturn(new ArrayList<>());
        when(projectEmployeeDao.getProjectEmployeeById(projectEmployeeId)).thenReturn(oldPe);
        when(eorEmployeeDao.getEorEmployeeDataDetails(anyInt(), anyInt(), anyInt()))
                .thenReturn(Collections.singletonList(new EorEmployeeDataDto()));
        when(clientEmployeeDao.getClientEmployeeByClientIdAndEorEmployeeId(anyInt(), anyInt())).thenReturn(existingCe);
        when(projectEmployeeDao.getProjectEmployeeIdByContractId(anyInt(), anyInt(), anyInt(), anyInt(), anyInt())).thenReturn(200);
        when(fringeDao.calculateFringesFor401k(anyInt(), anyLong())).thenReturn(0);
    }

    @Test
    void matchEorEmployeeToTimecard_noHomestateErrors_skipsLocationUpdate() throws Exception {
        //GIVEN
        Integer projectEmployeeId = 1;
        Long timecardHeaderId = 99001L;
        setupCommonMatchMocks(projectEmployeeId, timecardHeaderId);
        when(hourTimecardDao.getHourTimecardIssues(timecardHeaderId)).thenReturn(new ArrayList<>());

        //WHEN
        String result = timecardServiceImpl.matchEorEmployeeToTimecard(1, 100L, timecardHeaderId, projectEmployeeId, 99, 200, 1, 10);

        //THEN
        assertThat(result).isEqualTo("Success");
        verify(timecardDao, never()).updateHomestateLocationAfterMatch(any(), any(), any(), any(), any());
    }

    @Test
    void matchEorEmployeeToTimecard_withHomestateErrors_andValidHomestate_updatesLocationAndResolvesErrors() throws Exception {
        //GIVEN
        Integer projectEmployeeId = 1;
        Long timecardHeaderId = 99002L;
        setupCommonMatchMocks(projectEmployeeId, timecardHeaderId);

        ImportTimecardMessageDto homestateMsg = new ImportTimecardMessageDto("Please add the Employee to CAPS and then select their Home State for this timecard", 0, 0);
        homestateMsg.setIsResolved(0);
        when(hourTimecardDao.getHourTimecardIssues(timecardHeaderId)).thenReturn(Collections.singletonList(homestateMsg));

        HomeStateDto validatedDto = new HomeStateDto();
        validatedDto.setIsError(0);
        validatedDto.setLocationId(27);
        validatedDto.setProjectLocationId(5);
        validatedDto.setState("WA");
        when(hourTimecardService.validateHomeState(any(HomeStateDto.class))).thenReturn(validatedDto);

        //WHEN
        String result = timecardServiceImpl.matchEorEmployeeToTimecard(1, 100L, timecardHeaderId, projectEmployeeId, 99, 200, 1, 10);

        //THEN
        assertThat(result).isEqualTo("Success");
        verify(timecardDao).updateHomestateLocationAfterMatch(eq(timecardHeaderId), eq(27), eq(5), eq("WA"), eq(1));
        verify(hourTimecardService).resolveHourtimecardErrors(anyList());
    }

    @Test
    void matchEorEmployeeToTimecard_withHomestateErrors_andInvalidHomestate_skipsLocationUpdate() throws Exception {
        //GIVEN
        Integer projectEmployeeId = 1;
        Long timecardHeaderId = 99003L;
        setupCommonMatchMocks(projectEmployeeId, timecardHeaderId);

        ImportTimecardMessageDto homestateMsg = new ImportTimecardMessageDto("Please add the Employee to CAPS and then select their Home State for this timecard", 0, 0);
        homestateMsg.setIsResolved(0);
        when(hourTimecardDao.getHourTimecardIssues(timecardHeaderId)).thenReturn(Collections.singletonList(homestateMsg));

        HomeStateDto errorDto = new HomeStateDto();
        errorDto.setIsError(1);
        when(hourTimecardService.validateHomeState(any(HomeStateDto.class))).thenReturn(errorDto);

        //WHEN
        String result = timecardServiceImpl.matchEorEmployeeToTimecard(1, 100L, timecardHeaderId, projectEmployeeId, 99, 200, 1, 10);

        //THEN
        assertThat(result).isEqualTo("Success");
        verify(timecardDao, never()).updateHomestateLocationAfterMatch(any(), any(), any(), any(), any());
    }

    @Test
    void matchEorEmployeeToTimecard_homestateExceptionSwallowed_matchStillSucceeds() throws Exception {
        //GIVEN
        Integer projectEmployeeId = 1;
        Long timecardHeaderId = 99004L;
        setupCommonMatchMocks(projectEmployeeId, timecardHeaderId);
        when(hourTimecardDao.getHourTimecardIssues(timecardHeaderId)).thenThrow(new RuntimeException("Unexpected DB failure"));

        //WHEN
        String result = timecardServiceImpl.matchEorEmployeeToTimecard(1, 100L, timecardHeaderId, projectEmployeeId, 99, 200, 1, 10);

        //THEN
        assertThat(result).isEqualTo("Success");
        verify(timecardDao, never()).updateHomestateLocationAfterMatch(any(), any(), any(), any(), any());
    }

}