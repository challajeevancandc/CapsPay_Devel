package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.util.Date;

public class EmployeeInquiryFormDto implements Serializable {

	private static final long serialVersionUID = 6249144198849864900L;

	private String ssn;
	private Integer clientId;
	private Integer projectId;
	private Integer unionId;
	private Integer occupationId;
	private String payType;
	private Long batchId;
	private String voucherNumber;
	private String checkNumber;
	private Integer isAllWorkDates;
	private Date workStartDateFrom;
	private Date workStartDateTo;
	private Integer isAllCheckDates;
	private Date checkDateFrom;
	private Date checkDateTo;
	private Integer consolidatedBy;
	private Integer paymentStatus;
	private Integer startIndex;
	private String sortColumn;
	private String sortOrder;
	private Integer pageSize;
	private Integer eorEmployeeId; 
	private String employeeName;
	

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getUnionId() {
		return unionId;
	}

	public void setUnionId(Integer unionId) {
		this.unionId = unionId;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public String getPayType() {
		return payType;
	}

	public void setPayType(String payType) {
		this.payType = payType;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getVoucherNumber() {
		return voucherNumber;
	}

	public void setVoucherNumber(String voucherNumber) {
		this.voucherNumber = voucherNumber;
	}

	public String getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(String checkNumber) {
		this.checkNumber = checkNumber;
	}

	public Integer getIsAllWorkDates() {
		return isAllWorkDates;
	}

	public void setIsAllWorkDates(Integer isAllWorkDates) {
		this.isAllWorkDates = isAllWorkDates;
	}

	public Date getWorkStartDateFrom() {
		return workStartDateFrom;
	}

	public void setWorkStartDateFrom(Date workStartDateFrom) {
		this.workStartDateFrom = workStartDateFrom;
	}

	public Date getWorkStartDateTo() {
		return workStartDateTo;
	}

	public void setWorkStartDateTo(Date workStartDateTo) {
		this.workStartDateTo = workStartDateTo;
	}

	public String getEmployeeName() {
		return employeeName;
	}

	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}

	public Integer getIsAllCheckDates() {
		return isAllCheckDates;
	}

	public void setIsAllCheckDates(Integer isAllCheckDates) {
		this.isAllCheckDates = isAllCheckDates;
	}

	public Date getCheckDateFrom() {
		return checkDateFrom;
	}

	public void setCheckDateFrom(Date checkDateFrom) {
		this.checkDateFrom = checkDateFrom;
	}

	public Date getCheckDateTo() {
		return checkDateTo;
	}

	public void setCheckDateTo(Date checkDateTo) {
		this.checkDateTo = checkDateTo;
	}

	public Integer getConsolidatedBy() {
		return consolidatedBy;
	}

	public void setConsolidatedBy(Integer consolidatedBy) {
		this.consolidatedBy = consolidatedBy;
	}

	public Integer getPaymentStatus() {
		return paymentStatus;
	}

	public void setPaymentStatus(Integer paymentStatus) {
		this.paymentStatus = paymentStatus;
	}

	public Integer getStartIndex() {
		return startIndex;
	}

	public void setStartIndex(Integer startIndex) {
		this.startIndex = startIndex;
	}

	public String getSortColumn() {
		return sortColumn;
	}

	public void setSortColumn(String sortColumn) {
		this.sortColumn = sortColumn;
	}

	public String getSortOrder() {
		return sortOrder;
	}

	public void setSortOrder(String sortOrder) {
		this.sortOrder = sortOrder;
	}

	public Integer getPageSize() {
		return pageSize;
	}

	public void setPageSize(Integer pageSize) {
		this.pageSize = pageSize;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
}
