package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.util.List;

public class PayrollHistoryDetailDto implements Serializable {

	private static final long serialVersionUID = -7956984921586529975L;

	private List<PayrollHistoryDeductionsDto> payrollHistoryDeductions;
	private PayrollHistoryEarningsDto payrollHistoryEarnings;
	private PayrollHistoryEftInformationDto payrollHistoryEftInformation;
	private PayrollHistoryFedaralDto payrollHistoryFedaral;
	private List<PayrollHistoryLocalDto> payrollHistoryLocal;
	private List<PayrollHistoryStateDto> payrollHistoryState;
	private PayrollHistoryW4InformationDto payrollHistoryW4Information;
	private PayrollHistoryEmployerContributionDto payrollHistoryEmployerContribution;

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

	public PayrollHistoryEftInformationDto getPayrollHistoryEftInformation() {
		return payrollHistoryEftInformation;
	}

	public void setPayrollHistoryEftInformation(PayrollHistoryEftInformationDto payrollHistoryEftInformation) {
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

	public PayrollHistoryW4InformationDto getPayrollHistoryW4Information() {
		return payrollHistoryW4Information;
	}

	public void setPayrollHistoryW4Information(PayrollHistoryW4InformationDto payrollHistoryW4Information) {
		this.payrollHistoryW4Information = payrollHistoryW4Information;
	}

	public PayrollHistoryEmployerContributionDto getPayrollHistoryEmployerContribution() {
		return payrollHistoryEmployerContribution;
	}

	public void setPayrollHistoryEmployerContribution(PayrollHistoryEmployerContributionDto payrollHistoryEmployerContribution) {
		this.payrollHistoryEmployerContribution = payrollHistoryEmployerContribution;
	}

}
