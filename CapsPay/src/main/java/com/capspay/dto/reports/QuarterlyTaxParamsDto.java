package com.capspay.dto.reports;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;
import lombok.ToString;

import javax.validation.constraints.NotBlank;
import javax.validation.constraints.NotNull;

@Data
public class QuarterlyTaxParamsDto {

    private String startDate;
    private String endDate;
    private String email;
    private Long userId;
}
