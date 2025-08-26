package com.capspay.dto.reports;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

@Data
public class QuarterlyTaxParamsDto {

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
    private String startDate;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
    private String endDate;
    private String email;
    private Long userId;
}
