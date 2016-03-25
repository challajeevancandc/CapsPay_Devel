package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class PaySheetDto implements Serializable {

	private static final long serialVersionUID = 4250536571015529662L;

	private Long paySheetId;
	private Long invoiceGroupId;
	private Integer eorEmployeeId;
	private Integer employeeTypeId;
	private String payDate;
	private Integer payYear;
	private Integer payYearMonth;
	private Integer payPeriodDay;
	private Integer payPeriodWeek;
	private Integer payPeriodBiWeek;
	private Integer payPeriodSemiMonth;
	private Integer payPeriodMonth;
	private Integer payPeriodQuarter;
	private Integer payPeriodSemiAnnual;
	private Integer projectEmployeeId;
	private String ssn;
	private Integer eorLoanOutCorpId;
	private Integer isPayToAgent;
	private Integer agentId;
	private String payFrequency;
	private String lastName;
	private String firstName;
	private String middleInitial;
	private String payee;
	private Long eorEmployeeAddressResidentId;
	private Long eorEmployeeAddressMailId;
	private Long eorEmployeeW4federalId;
	private BigDecimal netAmount;
	private Integer expenseCheckNumber;
	private Integer checkNumber;
	private Integer isError;
	private Integer deleted;
	private Integer updateCount;
	private String createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public Integer getPayYear() {
		return payYear;
	}

	public void setPayYear(Integer payYear) {
		this.payYear = payYear;
	}

	public Integer getPayYearMonth() {
		return payYearMonth;
	}

	public void setPayYearMonth(Integer payYearMonth) {
		this.payYearMonth = payYearMonth;
	}

	public Integer getPayPeriodDay() {
		return payPeriodDay;
	}

	public void setPayPeriodDay(Integer payPeriodDay) {
		this.payPeriodDay = payPeriodDay;
	}

	public Integer getPayPeriodWeek() {
		return payPeriodWeek;
	}

	public void setPayPeriodWeek(Integer payPeriodWeek) {
		this.payPeriodWeek = payPeriodWeek;
	}

	public Integer getPayPeriodBiWeek() {
		return payPeriodBiWeek;
	}

	public void setPayPeriodBiWeek(Integer payPeriodBiWeek) {
		this.payPeriodBiWeek = payPeriodBiWeek;
	}

	public Integer getPayPeriodSemiMonth() {
		return payPeriodSemiMonth;
	}

	public void setPayPeriodSemiMonth(Integer payPeriodSemiMonth) {
		this.payPeriodSemiMonth = payPeriodSemiMonth;
	}

	public Integer getPayPeriodMonth() {
		return payPeriodMonth;
	}

	public void setPayPeriodMonth(Integer payPeriodMonth) {
		this.payPeriodMonth = payPeriodMonth;
	}

	public Integer getPayPeriodQuarter() {
		return payPeriodQuarter;
	}

	public void setPayPeriodQuarter(Integer payPeriodQuarter) {
		this.payPeriodQuarter = payPeriodQuarter;
	}

	public Integer getPayPeriodSemiAnnual() {
		return payPeriodSemiAnnual;
	}

	public void setPayPeriodSemiAnnual(Integer payPeriodSemiAnnual) {
		this.payPeriodSemiAnnual = payPeriodSemiAnnual;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getEorLoanOutCorpId() {
		return eorLoanOutCorpId;
	}

	public void setEorLoanOutCorpId(Integer eorLoanOutCorpId) {
		this.eorLoanOutCorpId = eorLoanOutCorpId;
	}

	public Integer getIsPayToAgent() {
		return isPayToAgent;
	}

	public void setIsPayToAgent(Integer isPayToAgent) {
		this.isPayToAgent = isPayToAgent;
	}

	public Integer getAgentId() {
		return agentId;
	}

	public void setAgentId(Integer agentId) {
		this.agentId = agentId;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getMiddleInitial() {
		return middleInitial;
	}

	public void setMiddleInitial(String middleInitial) {
		this.middleInitial = middleInitial;
	}

	public String getPayee() {
		return payee;
	}

	public void setPayee(String payee) {
		this.payee = payee;
	}

	public Long getEorEmployeeAddressResidentId() {
		return eorEmployeeAddressResidentId;
	}

	public void setEorEmployeeAddressResidentId(
			Long eorEmployeeAddressResidentId) {
		this.eorEmployeeAddressResidentId = eorEmployeeAddressResidentId;
	}

	public Long getEorEmployeeAddressMailId() {
		return eorEmployeeAddressMailId;
	}

	public void setEorEmployeeAddressMailId(Long eorEmployeeAddressMailId) {
		this.eorEmployeeAddressMailId = eorEmployeeAddressMailId;
	}

	public Long getEorEmployeeW4federalId() {
		return eorEmployeeW4federalId;
	}

	public void setEorEmployeeW4federalId(Long eorEmployeeW4federalId) {
		this.eorEmployeeW4federalId = eorEmployeeW4federalId;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

	public Integer getExpenseCheckNumber() {
		return expenseCheckNumber;
	}

	public void setExpenseCheckNumber(Integer expenseCheckNumber) {
		this.expenseCheckNumber = expenseCheckNumber;
	}

	public Integer getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(Integer checkNumber) {
		this.checkNumber = checkNumber;
	}

	public Integer getIsError() {
		return isError;
	}

	public void setIsError(Integer isError) {
		this.isError = isError;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public String getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(String createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}