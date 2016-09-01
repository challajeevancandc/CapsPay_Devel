package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class VoidAdjustmentDto implements Serializable {

	private static final long serialVersionUID = 9127271353282274094L;

	private String bankName;
	private String ssn;
	private Integer eorEmployeeId;
	private String firstName;
	private String lastName;
	private Date payDate;
	private String clientName;
	private String projectName;
	private Long batchId;
	private String batchType;
	private String paymentType;
	private String paymentStatus;
	private String eorStatus;
	private BigDecimal paymentAmount;
	private String employeeName;
	private String bankNumber;
	private Integer checkNumbersMinimum;
	private Integer checkNumbersMaximum;
	private Integer projectId;
	private Long paySheetId;
	private Integer offsetRecordCount;
	

	public String getBankName() {
		return bankName;
	}

	public void setBankName(String bankName) {
		this.bankName = bankName;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public Date getPayDate() {
		return payDate;
	}

	public void setPayDate(Date payDate) {
		this.payDate = payDate;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public String getPaymentType() {
		return paymentType;
	}

	public void setPaymentType(String paymentType) {
		this.paymentType = paymentType;
	}

	public String getPaymentStatus() {
		return paymentStatus;
	}

	public void setPaymentStatus(String paymentStatus) {
		this.paymentStatus = paymentStatus;
	}

	public String getEorStatus() {
		return eorStatus;
	}

	public void setEorStatus(String eorStatus) {
		this.eorStatus = eorStatus;
	}

	public BigDecimal getPaymentAmount() {
		return paymentAmount;
	}

	public void setPaymentAmount(BigDecimal paymentAmount) {
		this.paymentAmount = paymentAmount;
	}

	public String getEmployeeName() {
		return employeeName;
	}

	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}

	public Integer getCheckNumbersMinimum() {
		return checkNumbersMinimum;
	}

	public void setCheckNumbersMinimum(Integer checkNumbersMinimum) {
		this.checkNumbersMinimum = checkNumbersMinimum;
	}

	public Integer getCheckNumbersMaximum() {
		return checkNumbersMaximum;
	}

	public void setCheckNumbersMaximum(Integer checkNumbersMaximum) {
		this.checkNumbersMaximum = checkNumbersMaximum;
	}

	public String getBankNumber() {
		return bankNumber;
	}

	public void setBankNumber(String bankNumber) {
		this.bankNumber = bankNumber;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Integer getOffsetRecordCount() {
		return offsetRecordCount;
	}

	public void setOffsetRecordCount(Integer offsetRecordCount) {
		this.offsetRecordCount = offsetRecordCount;
	}

}
