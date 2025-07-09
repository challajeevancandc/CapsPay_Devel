package com.capspay.dto.combo;

import lombok.Data;

import java.io.Serializable;

@Data
public class ArrivalMethodDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer arrivalMethodId;
    private String arrivalMethod;
    private Integer isActive = 0;

}
