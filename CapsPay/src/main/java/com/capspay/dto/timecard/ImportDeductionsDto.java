package com.capspay.dto.timecard;

import com.capspay.utils.DeductionByEnum;

import java.math.BigDecimal;

public class ImportDeductionsDto {

    private ImportDeductionDto deduction;

    private BigDecimal rate;
    private DeductionByEnum deductionBy;

    public ImportDeductionsDto() {
    }

    public ImportDeductionsDto deduction(ImportDeductionDto deduction) {
        this.deduction = deduction;
        return this;
    }

    public ImportDeductionDto getDeduction() {
        return deduction;
    }

    public void setDeduction(ImportDeductionDto deduction) {
        this.deduction = deduction;
    }

    public ImportDeductionsDto rate(BigDecimal rate) {
        this.rate = rate;
        return this;
    }

    public BigDecimal getRate() {
        return rate;
    }

    public void setRate(BigDecimal rate) {
        this.rate = rate;
    }

    public ImportDeductionsDto deductionBy(DeductionByEnum deductionBy) {

        this.deductionBy = deductionBy;
        return this;
    }

    public DeductionByEnum getDeductionBy() {
        return deductionBy;
    }

    public void setDeductionBy(DeductionByEnum deductionBy) {
        this.deductionBy = deductionBy;
    }

}

