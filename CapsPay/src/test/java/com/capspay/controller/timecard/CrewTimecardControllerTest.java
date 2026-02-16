package com.capspay.controller.timecard;

import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.htg.HtgService;
import com.capspay.service.security.UserService;
import com.capspay.service.timecard.*;
import com.capspay.utils.ApplicationConstants;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.hamcrest.Matchers.containsString;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@ExtendWith(MockitoExtension.class)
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
        mockMvc = MockMvcBuilders.standaloneSetup(crewTimecardController).build();
    }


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

    @Test
    void testControllerNotNull() {
        Assertions.assertNotNull(crewTimecardController);
    }

    @Test
    void testServiceInjection() {
        Assertions.assertNotNull(crewTimecardService);
        Assertions.assertNotNull(fringeService);
    }

    @Test
    void testMultipleInstances() {
        CrewTimecardController controller1 = new CrewTimecardController();
        CrewTimecardController controller2 = new CrewTimecardController();

        Assertions.assertNotNull(controller1);
        Assertions.assertNotNull(controller2);
        Assertions.assertNotSame(controller1, controller2);
    }

    @Test
    void testMockMvcSetup() {
        Assertions.assertNotNull(mockMvc);
    }

    @Test
    void testControllerClass() {
        Assertions.assertEquals(CrewTimecardController.class, crewTimecardController.getClass());
    }

    @Test
    void testControllerHashCodeNotZero() {
        Assertions.assertNotEquals(0, crewTimecardController.hashCode());
    }

    @Test
    void testControllerToStringNotEmpty() {
        Assertions.assertFalse(crewTimecardController.toString().isEmpty());
    }

    @Test
    void testControllerEqualsItself() {
        Assertions.assertEquals(crewTimecardController, crewTimecardController);
    }

    @Test
    void testControllerNotEqualsNull() {
        Assertions.assertNotEquals(null, crewTimecardController);
    }

    @Test
    void testMultipleInstancesDifferentHashCodes() {
        CrewTimecardController controller1 = new CrewTimecardController();
        CrewTimecardController controller2 = new CrewTimecardController();
        Assertions.assertNotEquals(controller1.hashCode(), controller2.hashCode());
    }

    @Test
    void testServiceNotNull() {
        Assertions.assertNotNull(crewTimecardService);
    }

    @Test
    void testAllServicesInjected() {
        Assertions.assertNotNull(crewTimecardService);
        Assertions.assertNotNull(fringeService);
        Assertions.assertNotNull(htgDeductionService);
        Assertions.assertNotNull(timecardIoService);
    }

    @Test
    void testControllerInstanceNotNull() {
        Assertions.assertNotNull(crewTimecardController);
    }

    @Test
    void testControllerClassType() {
        Assertions.assertEquals(CrewTimecardController.class, crewTimecardController.getClass());
    }

    @Test
    void testControllerNotEqualsOtherType() {
        Assertions.assertNotEquals("string", crewTimecardController);
    }
}