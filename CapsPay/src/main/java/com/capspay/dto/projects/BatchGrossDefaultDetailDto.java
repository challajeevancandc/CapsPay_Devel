package com.capspay.dto.projects;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;
import java.util.Date;
import java.util.List;

@Data
@Getter
@Setter
public class BatchGrossDefaultDetailDto {

    private  Long batchId;
    private String workStartDate;
    private Date workEndDate;
    private Integer isExcludeWeekends;
    private Integer isCombinedToOneLine;
    List<BatchGrossDefaultsDto> batchGrossDefaults;

}
