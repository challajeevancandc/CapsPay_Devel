package com.capspay.service.projects;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;
import java.util.Date;
import java.util.List;

@Data
@Getter
@Setter
public class BatchGrossDefaultDetailDto {

    private  Integer batchId;
    private Date workStartDate;
    private Date workEndDate;
    private Integer isExludeWeekend;
    private Integer isCombinedToOneLine;
    List<BatchGrossDefaultsDto> batchGrossDefaults;

}
