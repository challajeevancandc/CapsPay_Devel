package com.capspay.dto.timecard;

import lombok.Data;

import java.io.Serializable;
import java.util.List;

@Data
public class TotalTrackingKeysUpdateDto implements Serializable {

    private static final long serialVersionUID = 1L;

    private Long timecardHeaderId;

    // Source type: GROSS, EXPENSE, OTHER_PAY
    private String sourceType;

    // Source record IDs (parsed from comma-separated SP output)
    private List<Long> sourceIds;

    // Tk values
    private String tk1Val;
    private String tk2Val;
    private String tk3Val;
    private String tk4Val;
    private String tk5Val;
    private String tk6Val;
    private String tk7Val;
    private String tk8Val;
    private String tk9Val;
    private String tk10Val;

    // Audit
    private String updatedBy;
}
