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
import java.util.List;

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
}