package com.capspay.dto.timecard;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
@JsonIgnoreProperties(ignoreUnknown = true)
public class ImportTimecardDto {

    private Integer batchId;
    private String source;
    private String packageTrackingId;
    private String externalReferenceId;
    private Integer updateUser;
    private String employeeType;
    private String firstName;
    private String middleName;
    private String lastName;
    private Integer eorEmployeeId;
    private String ssn;
    private String last4SSN;
    private Integer clientAlternativeId;
    private BigDecimal estimatedGross;
    private String taxFrequency;
    private String notes;
    private String taxId;
    private List<ImportTimecardMessageDto> errors;
    private List<ImportTimecardMessageDto> warnings;
    private List<ImportTimecardDetailsDto> timecardDayItems;
    private List<ImportTimecardDeductionDto> timecardDeduction;

}