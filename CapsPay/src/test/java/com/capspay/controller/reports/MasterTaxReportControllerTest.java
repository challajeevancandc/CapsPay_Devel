package com.capspay.controller.reports;

import com.capspay.dto.rules.QuarterlyTaxParamsDto;
import com.capspay.service.mastertax.MasterTaxQuarterlyService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.validation.beanvalidation.LocalValidatorFactoryBean;

import java.time.LocalDateTime;

import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@ExtendWith(MockitoExtension.class)
public class MasterTaxReportControllerTest {

    private MockMvc mockMvc;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Mock
    private MasterTaxQuarterlyService masterTaxQuarterlyService;

    private MasterTaxReportController controller;

    @BeforeEach
    void setUp() {
        controller = new MasterTaxReportController(masterTaxQuarterlyService);

        // Validator setup (requires Hibernate Validator on classpath)
        LocalValidatorFactoryBean validator = new LocalValidatorFactoryBean();
        validator.afterPropertiesSet();

        mockMvc = MockMvcBuilders.standaloneSetup(controller)
                .setValidator(validator) // ✅ register validator for @Valid
                .build();
    }

    @Test
    void shouldReturnAccepted_whenValidRequest() throws Exception {
        QuarterlyTaxParamsDto dto = new QuarterlyTaxParamsDto();
        dto.setStartDate(LocalDateTime.now().minusDays(1).toString());
        dto.setEndDate(LocalDateTime.now().plusDays(1).toString());
        dto.setEMail("test@example.com");
        dto.setUserId(123L);

        mockMvc.perform(post("/MasterTaxReportController/saveOrUpdateReportGroup")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dto)))
                .andExpect(status().isAccepted());

        verify(masterTaxQuarterlyService).orchestrateEtlQuarterlyMasterTax(dto);
    }



    @Test
    void shouldReturnBadRequest_whenMissingRequiredFields() throws Exception {
        QuarterlyTaxParamsDto dto = new QuarterlyTaxParamsDto();
        // leave all fields null

        mockMvc.perform(post("/MasterTaxReportController/saveOrUpdateReportGroup")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dto)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors").exists());
    }
}
