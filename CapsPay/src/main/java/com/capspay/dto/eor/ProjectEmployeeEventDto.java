package com.capspay.dto.eor;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ProjectEmployeeEventDto {

    private Integer eorEmployeeId;
    private Integer projectId;
}
