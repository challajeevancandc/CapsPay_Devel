package com.capspay.dto.reports;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.validation.constraints.FutureOrPresent;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PastOrPresent;
import lombok.Data;

@Data
public class QuarterlyTaxParamsDto {
    @NotNull(message = "Start date is required")
    @PastOrPresent(message = "Start date must be in the past or present")
    //  @JsonFormat(pattern = "yyyy-MM-dd'T'HH:mm:ss")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
    private String startDate;
    @NotNull(message = "End date is required")
    @FutureOrPresent(message = "End date must be in the present or future")
    //  @JsonFormat(pattern = "yyyy-MM-dd'T'HH:mm:ss")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
    private String endDate;
    @NotBlank(message = "eMail required")
    private String eMail;
    @NotNull(message = "User ID is required")
    private Long userId;
}
