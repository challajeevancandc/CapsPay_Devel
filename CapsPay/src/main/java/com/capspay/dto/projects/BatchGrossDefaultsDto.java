package com.capspay.dto.projects;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.util.Date;

@Data
@Getter
@Setter
public class BatchGrossDefaultsDto {
    private Integer batchGrossDefaultId;
    private Long batchId;
    private String workStartDate;
    private String workEndDate;
    private String batchWorkStartDate;
    private String batchWorkEndDate;
    private Integer isExcludeWeekends;
    private Integer isCombinedToOneLine;
    private Integer projectLocationId;
    private Integer paymentTypeId;
    private Integer payType;
    private String payDescription;
    private BigDecimal units;
    private BigDecimal amount;
    private Integer isDeleted;
    private Date validFrom;
    private Date validTo;
    private Integer updatedBy;
    private String updatedUserName;
    private Date updatedOn;
    private Integer isDeleteAll;
    private String locationName;
    private Integer isHomeState;
    private Integer identifier;
}
