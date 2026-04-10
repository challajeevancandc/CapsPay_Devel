package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * DTO for Canadian Federal Tax information in Payroll History
 * CPY-3934: Support for Canadian taxes
 */
public class PayrollHistoryCanadaFederalDto implements Serializable {

    private static final long serialVersionUID = 1L;

    private BigDecimal canadaFederalTaxableAmount;
    private BigDecimal canadaFederalWHAmount;
    private BigDecimal totalCanadaFederal;

    public BigDecimal getCanadaFederalTaxableAmount() {
        return canadaFederalTaxableAmount;
    }

    public void setCanadaFederalTaxableAmount(BigDecimal canadaFederalTaxableAmount) {
        this.canadaFederalTaxableAmount = canadaFederalTaxableAmount;
    }

    public BigDecimal getCanadaFederalWHAmount() {
        return canadaFederalWHAmount;
    }

    public void setCanadaFederalWHAmount(BigDecimal canadaFederalWHAmount) {
        this.canadaFederalWHAmount = canadaFederalWHAmount;
    }

    public BigDecimal getTotalCanadaFederal() {
        return totalCanadaFederal;
    }

    public void setTotalCanadaFederal(BigDecimal totalCanadaFederal) {
        this.totalCanadaFederal = totalCanadaFederal;
    }
}