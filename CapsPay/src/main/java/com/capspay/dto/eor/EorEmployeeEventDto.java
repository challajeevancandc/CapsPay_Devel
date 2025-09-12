package com.capspay.dto.eor;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class EorEmployeeEventDto {

    public EorEmployeeEventDto(Integer eorEmployeeId) {
        this.eorEmployeeId = eorEmployeeId;
    }

    private Integer eorEmployeeId;
}
