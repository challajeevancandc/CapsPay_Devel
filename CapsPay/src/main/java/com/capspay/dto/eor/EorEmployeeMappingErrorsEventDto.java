package com.capspay.dto.eor;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class EorEmployeeMappingErrorsEventDto {

    private String requestId;
    private String errorMessage;
    private String firstName;
    private String lastName;
    private String middleName;
    private String ssn;
    private Long batchId;
    private Long timecardHeaderId;
    private String externalReferenceId;
    private Integer clientAlternativeId;
}