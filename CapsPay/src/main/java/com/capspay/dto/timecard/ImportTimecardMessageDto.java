package com.capspay.dto.timecard;

import lombok.Data;

@Data
public class ImportTimecardMessageDto {
    public ImportTimecardMessageDto() {
    }
    private String message;
    private String type;
    private String fieldName;
    private Integer isMappingError;
    private Integer isResolved;
    private Long sourceId;
    private Long importErrorId;
}
