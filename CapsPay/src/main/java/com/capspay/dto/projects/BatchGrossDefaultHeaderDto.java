package com.capspay.dto.projects;

import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

@Data
@Setter
@Getter
public class BatchGrossDefaultHeaderDto {
    private Integer batchId;
    private String batchWorkStartDate;
    private String batchWorkEndDate;
    private Integer isExcludeWeekends;
    private Integer isCombineToOneLine;
    private Integer batchGrossDefaultsId;
    private String workStartDate;
    private String workEndDate;
    private Integer projectLocationId;
    private Integer paymentTypeId;
    private Integer paySacleId;
    private String payDescription;
    private BigDecimal units;
    private BigDecimal amount;
    private Integer isDeleted;
    private Integer updatedBy;
    private BigDecimal scale;
    private String payType;
    private Long timeCardHeaderId;
    private String userId;
    private Date updatedOn;
    private String updatedUserName;
    private String locationCode;
    private Integer isHomeState;
    private Integer identifier;
    private Integer columnIdentifier;
    private String workState;
    private String workCountry;
    private String workLocation;
    private String geoCode;
    private Integer isTimecardAvailable;
    private List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtos;
}
