package com.capspay.dto.timecard;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import lombok.Data;
import java.io.Serializable;

@Data
@JsonIgnoreProperties(ignoreUnknown = true)
public class ImportTimecardMessageDto implements Serializable {
    public ImportTimecardMessageDto() {
    }
    private String message;
    private String type;
    private String fieldName;
    private Integer isMappingError;
    private Integer isResolved;
    private Long sourceId;
    private Long importErrorId;
    private Integer isImportError;
    private String severity;
    private Integer updateUser;
    private Integer isCapsValidation;

    public ImportTimecardMessageDto(String message, Integer isImportError, Integer isCapsValidation) {
        this.message = message;
        this.isImportError = isImportError;
        this.isCapsValidation = isCapsValidation;
    }
}
