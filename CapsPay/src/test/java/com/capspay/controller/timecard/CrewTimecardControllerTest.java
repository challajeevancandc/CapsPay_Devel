package com.capspay.controller.timecard;

import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.htg.HtgService;
import com.capspay.service.security.UserService;
import com.capspay.service.timecard.*;
import com.capspay.utils.ApplicationConstants;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockitoAnnotations;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import static org.hamcrest.Matchers.containsString;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

class CrewTimecardControllerTest {

    private MockMvc mockMvc;

    @Mock
    private CrewTimecardService crewTimecardService;
    @Mock
    private FringeService fringeService;
    @Mock
    private HtgDeductionService htgDeductionService;
    @Mock
    private TimecardIoService timecardIoService;
    @Mock
    private TimecardService timecardService;
    @Mock
    private HourTimecardService hourTimecardService;
    @Mock
    private HtgService htgService;
    @Mock
    private CrewTimecardDao crewTimecardDao;
    @Mock
    private PayrollModificationsNotifierDao payrollModificationsNotifierDao;
    @Mock
    private UserService userService;
    @Mock
    private CommonDao commonDao;
    @Mock
    private TimecardEventProducerFPSProxy timecardEventProducerFPSProxy;
    @Mock
    private BatchEventProducerFPSProxy batchEventProducerFPSProxy;

    @InjectMocks
    private CrewTimecardController crewTimecardController;

    @BeforeEach
    void setUp() {
        MockitoAnnotations.openMocks(this);
        mockMvc = MockMvcBuilders.standaloneSetup(crewTimecardController).build();
    }

    @Nested
    class GetCrewTimecardHeaderDetailTest {
        @Test
        void getCrewTimecardHeaderDetail() throws Exception {
            when(crewTimecardService.getCrewTimecardHeaderDetail(eq(1L), eq("SOME_TYPE"), anyBoolean()))
                    .thenReturn(new CrewTimecardHeaderDto());
            mockMvc.perform(get("/crewTimecardController/getCrewTimecardHeaderDetail")
                            .param("timecardHeaderId", "1")
                            .param("timecardType", "SOME_TYPE"))
                    .andExpect(jsonPath("$").isNotEmpty());

        }

        @Test
        void getCrewTimecardHeaderDetail_exceptionThrown() throws Exception {
            when(crewTimecardService.getCrewTimecardHeaderDetail(eq(1L), eq("SOME_TYPE"), anyBoolean()))
                    .thenThrow(new RuntimeException("Test Exception"));

            mockMvc.perform(get("/crewTimecardController/getCrewTimecardHeaderDetail")
                            .param("timecardHeaderId", "1")
                            .param("timecardType", "SOME_TYPE"))
                    .andExpect(status().isBadRequest())
                    .andExpect(content().string(containsString(ApplicationConstants.INTERNAL_ERROR)));
        }


        @Test
        void getCrewTimecardHeaderDetail_unknownExceptionThrown() throws Exception {
            when(crewTimecardService.getCrewTimecardHeaderDetail(eq(1L), eq("SOME_TYPE"), anyBoolean()))
                    .thenThrow(new RuntimeException("unable to process request"));

            mockMvc.perform(get("/crewTimecardController/getCrewTimecardHeaderDetail")
                            .param("timecardHeaderId", "1")
                            .param("timecardType", "SOME_TYPE"))
                    .andExpect(status().isBadRequest())
                    .andExpect(content().string(containsString("unable to process request")));
        }
    }


}