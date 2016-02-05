package com.capspay.dto.inquiry;

import java.io.Serializable;

public class EmployeeWorkedByStateDto implements Serializable {

	private static final long serialVersionUID = -8916499997791141330L;

	private int eorEmployeeId;
	private int officeId;
	private String searchState;
	private int weekStartDay;
	private String allCheck;
	private String checkTo;
	private String checkFrom;
	private String allWork;
	private String workTo;
	private String workFrom;
	private String sortColumn;
	private String sortDirectory;
	private String consolidatedBy;
	private int pageOffset;
	
	private String workStartDate;
	private String workEndDate;
	private String workState;
	private String payUnits;
	private String grossAmount;
	private String workDays;
	private String taxableGross;
	private String nonTaxableGross;

	
	private int checkNumbersAssigned;
	private int isAdjustment;
	private String orderCols;
	

	
	private String invoiceGroupId;
	private int batchId;

	private String ssn;
	private String employeeName;
	private Integer offsetRecordsCount;
	public int getEorEmployeeId() {
		return eorEmployeeId;
	}
	public void setEorEmployeeId(int eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	public int getOfficeId() {
		return officeId;
	}
	public void setOfficeId(int officeId) {
		this.officeId = officeId;
	}
	public String getSearchState() {
		return searchState;
	}
	public void setSearchState(String searchState) {
		this.searchState = searchState;
	}
	public int getWeekStartDay() {
		return weekStartDay;
	}
	public void setWeekStartDay(int weekStartDay) {
		this.weekStartDay = weekStartDay;
	}
	public String getAllCheck() {
		return allCheck;
	}
	public void setAllCheck(String allCheck) {
		this.allCheck = allCheck;
	}
	public String getCheckTo() {
		return checkTo;
	}
	public void setCheckTo(String checkTo) {
		this.checkTo = checkTo;
	}
	public String getCheckFrom() {
		return checkFrom;
	}
	public void setCheckFrom(String checkFrom) {
		this.checkFrom = checkFrom;
	}
	public String getAllWork() {
		return allWork;
	}
	public void setAllWork(String allWork) {
		this.allWork = allWork;
	}
	public String getWorkTo() {
		return workTo;
	}
	public void setWorkTo(String workTo) {
		this.workTo = workTo;
	}
	public String getWorkFrom() {
		return workFrom;
	}
	public void setWorkFrom(String workFrom) {
		this.workFrom = workFrom;
	}
	public String getSortColumn() {
		return sortColumn;
	}
	public void setSortColumn(String sortColumn) {
		this.sortColumn = sortColumn;
	}
	public String getSortDirectory() {
		return sortDirectory;
	}
	public void setSortDirectory(String sortDirectory) {
		this.sortDirectory = sortDirectory;
	}
	public String getConsolidatedBy() {
		return consolidatedBy;
	}
	public void setConsolidatedBy(String consolidatedBy) {
		this.consolidatedBy = consolidatedBy;
	}
	public int getPageOffset() {
		return pageOffset;
	}
	public void setPageOffset(int pageOffset) {
		this.pageOffset = pageOffset;
	}
	public String getWorkStartDate() {
		return workStartDate;
	}
	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}
	public String getWorkEndDate() {
		return workEndDate;
	}
	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}
	public String getWorkState() {
		return workState;
	}
	public void setWorkState(String workState) {
		this.workState = workState;
	}
	public String getPayUnits() {
		return payUnits;
	}
	public void setPayUnits(String payUnits) {
		this.payUnits = payUnits;
	}
	public String getGrossAmount() {
		return grossAmount;
	}
	public void setGrossAmount(String grossAmount) {
		this.grossAmount = grossAmount;
	}
	public String getWorkDays() {
		return workDays;
	}
	public void setWorkDays(String workDays) {
		this.workDays = workDays;
	}
	public String getTaxableGross() {
		return taxableGross;
	}
	public void setTaxableGross(String taxableGross) {
		this.taxableGross = taxableGross;
	}
	public String getNonTaxableGross() {
		return nonTaxableGross;
	}
	public void setNonTaxableGross(String nonTaxableGross) {
		this.nonTaxableGross = nonTaxableGross;
	}
	public int getCheckNumbersAssigned() {
		return checkNumbersAssigned;
	}
	public void setCheckNumbersAssigned(int checkNumbersAssigned) {
		this.checkNumbersAssigned = checkNumbersAssigned;
	}
	public int getIsAdjustment() {
		return isAdjustment;
	}
	public void setIsAdjustment(int isAdjustment) {
		this.isAdjustment = isAdjustment;
	}
	public String getOrderCols() {
		return orderCols;
	}
	public void setOrderCols(String orderCols) {
		this.orderCols = orderCols;
	}
	public String getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(String invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public int getBatchId() {
		return batchId;
	}
	public void setBatchId(int batchId) {
		this.batchId = batchId;
	}
	public String getSsn() {
		return ssn;
	}
	public void setSsn(String ssn) {
		this.ssn = ssn;
	}
	public String getEmployeeName() {
		return employeeName;
	}
	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}
	public Integer getOffsetRecordsCount() {
		return offsetRecordsCount;
	}
	public void setOffsetRecordsCount(Integer offsetRecordsCount) {
		this.offsetRecordsCount = offsetRecordsCount;
	}

}
