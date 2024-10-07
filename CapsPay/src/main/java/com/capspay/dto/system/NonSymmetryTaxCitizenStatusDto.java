package com.capspay.dto.system;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.util.Date;

@Data
@Setter
@Getter
public class NonSymmetryTaxCitizenStatusDto {
    private static final long serialVersionUID = 9008975011471560979L;

    private String nonSymmetryTaxCitizenStatus;
    private Integer nonSymmetryTaxId;
    private Integer deleted;
    private Integer updateCount;
    private Date updateDatetime = new Date();
    private Integer updateUser;
}
