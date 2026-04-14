package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class PayrollHistoryDetailDto implements Serializable {

	private static final long serialVersionUID = -7956984921586529975L;

	private List<PayrollHistoryDeductionsDto> payrollHistoryDeductions;
	private PayrollHistoryEarningsDto payrollHistoryEarnings;
	private List<PayrollHistoryEftInformationDto> payrollHistoryEftInformation;
	private PayrollHistoryFedaralDto payrollHistoryFedaral;
	private List<PayrollHistoryLocalDto> payrollHistoryLocal;
	private List<PayrollHistoryStateDto> payrollHistoryState;
	private List<PayrollHistoryW4InformationDto> payrollHistoryW4Information;
	private PayrollHistoryEmployerContributionDto payrollHistoryEmployerContribution;
    private PayrollHistoryCanadaFederalDto payrollHistoryCanadaFederal;
    private List<PayrollHistoryCanadaProvinceDto> payrollHistoryCanadaProvince;
	
	private BigDecimal deductionsTotal;
	private BigDecimal wagesTotal;
	private BigDecimal earningWages;
	private BigDecimal hoursTotal;
	private BigDecimal federalTaxTotal;
	private BigDecimal stateTaxTotal;
	private BigDecimal localTaxTotal;
	private BigDecimal netAmount;
    private BigDecimal canadaFederalTaxTotal;
    private BigDecimal canadaProvinceTaxTotal;
	
	public List<PayrollHistoryDeductionsDto> getPayrollHistoryDeductions() {
		return payrollHistoryDeductions;
	}

	public void setPayrollHistoryDeductions(List<PayrollHistoryDeductionsDto> payrollHistoryDeductions) {
		this.payrollHistoryDeductions = payrollHistoryDeductions;
	}

	public PayrollHistoryEarningsDto getPayrollHistoryEarnings() {
		return payrollHistoryEarnings;
	}

	public void setPayrollHistoryEarnings(PayrollHistoryEarningsDto payrollHistoryEarnings) {
		this.payrollHistoryEarnings = payrollHistoryEarnings;
	}

	public List<PayrollHistoryEftInformationDto> getPayrollHistoryEftInformation() {
		return payrollHistoryEftInformation;
	}

	public void setPayrollHistoryEftInformation(
			List<PayrollHistoryEftInformationDto> payrollHistoryEftInformation) {
		this.payrollHistoryEftInformation = payrollHistoryEftInformation;
	}

	public PayrollHistoryFedaralDto getPayrollHistoryFedaral() {
		return payrollHistoryFedaral;
	}

	public void setPayrollHistoryFedaral(PayrollHistoryFedaralDto payrollHistoryFedaral) {
		this.payrollHistoryFedaral = payrollHistoryFedaral;
	}

	public List<PayrollHistoryLocalDto> getPayrollHistoryLocal() {
		return payrollHistoryLocal;
	}

	public void setPayrollHistoryLocal(List<PayrollHistoryLocalDto> payrollHistoryLocal) {
		this.payrollHistoryLocal = payrollHistoryLocal;
	}

	public List<PayrollHistoryStateDto> getPayrollHistoryState() {
		return payrollHistoryState;
	}

	public void setPayrollHistoryState(List<PayrollHistoryStateDto> payrollHistoryState) {
		this.payrollHistoryState = payrollHistoryState;
	}

	public List<PayrollHistoryW4InformationDto> getPayrollHistoryW4Information() {
		return payrollHistoryW4Information;
	}

	public void setPayrollHistoryW4Information(List<PayrollHistoryW4InformationDto> payrollHistoryW4Information) {
		this.payrollHistoryW4Information = payrollHistoryW4Information;
	}

	public PayrollHistoryEmployerContributionDto getPayrollHistoryEmployerContribution() {
		return payrollHistoryEmployerContribution;
	}

	public void setPayrollHistoryEmployerContribution(PayrollHistoryEmployerContributionDto payrollHistoryEmployerContribution) {
		this.payrollHistoryEmployerContribution = payrollHistoryEmployerContribution;
	}

	public BigDecimal getDeductionsTotal() {
		return deductionsTotal;
	}

	public void setDeductionsTotal(BigDecimal deductionsTotal) {
		this.deductionsTotal = deductionsTotal;
	}

	public BigDecimal getWagesTotal() {
		return wagesTotal;
	}

	public void setWagesTotal(BigDecimal wagesTotal) {
		this.wagesTotal = wagesTotal;
	}

	public BigDecimal getFederalTaxTotal() {
		return federalTaxTotal;
	}

	public void setFederalTaxTotal(BigDecimal federalTaxTotal) {
		this.federalTaxTotal = federalTaxTotal;
	}

	public BigDecimal getStateTaxTotal() {
		return stateTaxTotal;
	}

	public void setStateTaxTotal(BigDecimal stateTaxTotal) {
		this.stateTaxTotal = stateTaxTotal;
	}

	public BigDecimal getLocalTaxTotal() {
		return localTaxTotal;
	}

	public void setLocalTaxTotal(BigDecimal localTaxTotal) {
		this.localTaxTotal = localTaxTotal;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

	public BigDecimal getHoursTotal() {
		return hoursTotal;
	}

	public void setHoursTotal(BigDecimal hoursTotal) {
		this.hoursTotal = hoursTotal;
	}

	public BigDecimal getEarningWages() {
		return earningWages;
	}

	public void setEarningWages(BigDecimal earningWages) {
		this.earningWages = earningWages;
	}

    public PayrollHistoryCanadaFederalDto getPayrollHistoryCanadaFederal() {
        return payrollHistoryCanadaFederal;
    }

    public void setPayrollHistoryCanadaFederal(PayrollHistoryCanadaFederalDto payrollHistoryCanadaFederal) {
        this.payrollHistoryCanadaFederal = payrollHistoryCanadaFederal;
    }

    public List<PayrollHistoryCanadaProvinceDto> getPayrollHistoryCanadaProvince() {
        return payrollHistoryCanadaProvince;
    }

    public void setPayrollHistoryCanadaProvince(List<PayrollHistoryCanadaProvinceDto> payrollHistoryCanadaProvince) {
        this.payrollHistoryCanadaProvince = payrollHistoryCanadaProvince;
    }

    public BigDecimal getCanadaFederalTaxTotal() {
        return canadaFederalTaxTotal;
    }

    public void setCanadaFederalTaxTotal(BigDecimal canadaFederalTaxTotal) {
        this.canadaFederalTaxTotal = canadaFederalTaxTotal;
    }

    public BigDecimal getCanadaProvinceTaxTotal() {
        return canadaProvinceTaxTotal;
    }

    public void setCanadaProvinceTaxTotal(BigDecimal canadaProvinceTaxTotal) {
        this.canadaProvinceTaxTotal = canadaProvinceTaxTotal;
    }

}
