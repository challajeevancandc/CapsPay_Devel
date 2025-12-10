package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class EmployeeInquiryDto implements Serializable {

	private static final long serialVersionUID = -8383647519018424663L;

	private String projectName;
	private Long batchId;
	private Date workStartDate;
	private Date workEndDate;
	private String locationCode;
	private String clientName;
	private String occupationCode;
	private String payCode;
	private BigDecimal payUnits;
	private BigDecimal payAmount;
	private BigDecimal paidAmount;
	private BigDecimal hourlyScaleRate;
	private BigDecimal payRate;
	private String unionId;
	private String contractType;
	private String agentNumber;
	private Long invoiceNumber;
	private Long checkNumber;
	private Date checkDate;
	private String revMaskCorp;
	private String expMaskCorp;
	private String customerNumber;
	private String voucherNumber;
	private BigDecimal pensionHours;
	private String paymentStatus;
	private Integer offsetRecordsCount;
	private Integer eorEmployeeId;
	private String employeeName;
	private Integer IsCheckNumbersAssigned;
	private Integer IsAdjustment;
	private String ssn;
	private String jobNumber;
	private BigDecimal pensionAmount;
	private String batchType;
	private Integer isTaxable;
	private Integer isWorkedHours;
	private String payTypeDescription;
	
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

	public Date getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(Date workStartDate) {
		this.workStartDate = workStartDate;
	}

	public Date getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(Date workEndDate) {
		this.workEndDate = workEndDate;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getPayCode() {
		return payCode;
	}

	public void setPayCode(String payCode) {
		this.payCode = payCode;
	}

	public BigDecimal getPayUnits() {
		return payUnits;
	}

	public void setPayUnits(BigDecimal payUnits) {
		this.payUnits = payUnits;
	}

	public BigDecimal getPayAmount() {
		return payAmount;
	}

	public void setPayAmount(BigDecimal payAmount) {
		this.payAmount = payAmount;
	}

	public BigDecimal getPaidAmount() {
		return paidAmount;
	}

	public void setPaidAmount(BigDecimal paidAmount) {
		this.paidAmount = paidAmount;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public String getAgentNumber() {
		return agentNumber;
	}

	public void setAgentNumber(String agentNumber) {
		this.agentNumber = agentNumber;
	}

	public Long getInvoiceNumber() {
		return invoiceNumber;
	}

	public void setInvoiceNumber(Long invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}

	public Long getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(Long checkNumber) {
		this.checkNumber = checkNumber;
	}

	public Date getCheckDate() {
		return checkDate;
	}

	public void setCheckDate(Date checkDate) {
		this.checkDate = checkDate;
	}

	public String getRevMaskCorp() {
		return revMaskCorp;
	}

	public void setRevMaskCorp(String revMaskCorp) {
		this.revMaskCorp = revMaskCorp;
	}

	public String getExpMaskCorp() {
		return expMaskCorp;
	}

	public void setExpMaskCorp(String expMaskCorp) {
		this.expMaskCorp = expMaskCorp;
	}

	public String getCustomerNumber() {
		return customerNumber;
	}

	public void setCustomerNumber(String customerNumber) {
		this.customerNumber = customerNumber;
	}

	public String getVoucherNumber() {
		return voucherNumber;
	}

	public void setVoucherNumber(String voucherNumber) {
		this.voucherNumber = voucherNumber;
	}

	public BigDecimal getPensionHours() {
		return pensionHours;
	}

	public void setPensionHours(BigDecimal pensionHours) {
		this.pensionHours = pensionHours;
	}

	public String getPaymentStatus() {
		return paymentStatus;
	}

	public void setPaymentStatus(String paymentStatus) {
		this.paymentStatus = paymentStatus;
	}

	public Integer getOffsetRecordsCount() {
		return offsetRecordsCount;
	}

	public void setOffsetRecordsCount(Integer offsetRecordsCount) {
		this.offsetRecordsCount = offsetRecordsCount;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getEmployeeName() {
		return employeeName;
	}

	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}

	public Integer getIsCheckNumbersAssigned() {
		return IsCheckNumbersAssigned;
	}

	public void setIsCheckNumbersAssigned(Integer isCheckNumbersAssigned) {
		IsCheckNumbersAssigned = isCheckNumbersAssigned;
	}

	public Integer getIsAdjustment() {
		return IsAdjustment;
	}

	public void setIsAdjustment(Integer isAdjustment) {
		IsAdjustment = isAdjustment;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getJobNumber() {
		return jobNumber;
	}

	public void setJobNumber(String jobNumber) {
		this.jobNumber = jobNumber;
	}

	public BigDecimal getPensionAmount() {
		return pensionAmount;
	}

	public void setPensionAmount(BigDecimal pensionAmount) {
		this.pensionAmount = pensionAmount;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public Integer getIsTaxable() {
		return isTaxable;
	}

	public void setIsTaxable(Integer isTaxable) {
		this.isTaxable = isTaxable;
	}

	public Integer getIsWorkedHours() {
		return isWorkedHours;
	}

	public void setIsWorkedHours(Integer isWorkedHours) {
		this.isWorkedHours = isWorkedHours;
	}

	public String getPayTypeDescription() {
		return payTypeDescription;
	}

	public void setPayTypeDescription(String payTypeDescription) {
		this.payTypeDescription = payTypeDescription;
	}
	
}
