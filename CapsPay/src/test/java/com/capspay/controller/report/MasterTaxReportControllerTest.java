package com.capspay.controller.report;


import com.capspay.controller.reports.MasterTaxReportController;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import com.capspay.service.reports.MasterTaxQuarterlyService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.hibernate.validator.messageinterpolation.ParameterMessageInterpolator;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.validation.beanvalidation.LocalValidatorFactoryBean;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@ExtendWith(MockitoExtension.class)
public class MasterTaxReportControllerTest {


    private MockMvc mockMvc;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Mock
    private MasterTaxQuarterlyService masterTaxQuarterlyService;


    @InjectMocks
    private MasterTaxReportController controller;


    @BeforeEach
    void setUp() {

        LocalValidatorFactoryBean validatorFactoryBean = new LocalValidatorFactoryBean();
        validatorFactoryBean.setMessageInterpolator(new ParameterMessageInterpolator());
        validatorFactoryBean.afterPropertiesSet();

        mockMvc = MockMvcBuilders.standaloneSetup(controller)
                .setValidator(validatorFactoryBean)
                .build();
    }


    @Test
    void shouldReturnAccepted_whenValidRequest() throws Exception {
        QuarterlyTaxParamsDto dto = new QuarterlyTaxParamsDto();
        dto.setStartDate(LocalDateTime.now().minusDays(1).format(DateTimeFormatter.ofPattern("yyyy-MM-dd")));
        dto.setEndDate(LocalDateTime.now().plusDays(1).format(DateTimeFormatter.ofPattern("yyyy-MM-dd")));
        dto.setEmail("test@example.com");
        dto.setUserId(123L);

        mockMvc.perform(post("/masterTaxReportController/load-quarterly-data")
                        .contentType(MediaType.APPLICATION_JSON)
                        .accept(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsBytes(dto)))
                .andExpect(status().isAccepted());

       // verify(masterTaxQuarterlyService).orchestrateEtlQuarterlyMasterTax(dto.getStartDate());
    }


    @Test
    void shouldReturnError_whenValidRequest() throws Exception {
        QuarterlyTaxParamsDto dto = new QuarterlyTaxParamsDto();
        dto.setStartDate(LocalDateTime.now().minusDays(1).toString());
        dto.setEndDate(LocalDateTime.now().plusDays(1).toString());
        dto.setUserId(123L);

        mockMvc.perform(post("/masterTaxReportController/load-quarterly-data")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dto)))
                .andExpect(status().isBadRequest());
    }
}
