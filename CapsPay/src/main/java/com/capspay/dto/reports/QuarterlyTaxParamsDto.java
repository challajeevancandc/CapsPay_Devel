package com.capspay.dto.reports;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;
import lombok.ToString;

import javax.validation.constraints.NotBlank;
import javax.validation.constraints.NotNull;

@Data
@ToString(exclude = "email")
public class QuarterlyTaxParamsDto {

    @NotNull(message = "Start date is required")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
    private String startDate;
    @NotNull(message = "End date is required")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
    private String endDate;
    @NotNull(message = "eMail is required")
    @NotBlank(message = "eMail cannot be blank")
    private String email;
    @NotNull(message = "User ID is required")
    private Long userId;
}
