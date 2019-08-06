package com.capspay.dto.projects;

import java.io.Serializable;

public class ProjectAccruedDto implements Serializable {

	private static final long serialVersionUID = 8639945070330327309L;

	private String employeeId;
	private String employeeName;
	private String ssn;
	private int batchNewId;
	private int updateUser;
	private String fringeTypeId;
	private String fringeType;
	private String batchNumber;
	private String amount;
	private String paidHnw;
	private String projectId;
	private String payTypeCode;
	private String fromDate;
	private String toDate;
	private int pageOffset;
	private Integer total;
	private String payoutBalance;

	public String getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(String employeeId) {
		this.employeeId = employeeId;
	}

	public String getEmployeeName() {
		return employeeName;
	}

	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public int getBatchNewId() {
		return batchNewId;
	}

	public void setBatchNewId(int batchNewId) {
		this.batchNewId = batchNewId;
	}

	public int getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}

	public String getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(String fringeTypeId) {
		this.fringeTypeId = fringeTypeId;
	}

	public String getFringeType() {
		return fringeType;
	}

	public void setFringeType(String fringeType) {
		this.fringeType = fringeType;
	}

	public String getBatchNumber() {
		return batchNumber;
	}

	public void setBatchNumber(String batchNumber) {
		this.batchNumber = batchNumber;
	}

	public String getAmount() {
		return amount;
	}

	public void setAmount(String amount) {
		this.amount = amount;
	}

	public String getPaidHnw() {
		return paidHnw;
	}

	public void setPaidHnw(String paidHnw) {
		this.paidHnw = paidHnw;
	}

	public String getProjectId() {
		return projectId;
	}

	public void setProjectId(String projectId) {
		this.projectId = projectId;
	}

	public String getPayTypeCode() {
		return payTypeCode;
	}

	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}

	public String getFromDate() {
		return fromDate;
	}

	public void setFromDate(String fromDate) {
		this.fromDate = fromDate;
	}

	public String getToDate() {
		return toDate;
	}

	public void setToDate(String toDate) {
		this.toDate = toDate;
	}

	public int getPageOffset() {
		return pageOffset;
	}

	public void setPageOffset(int pageOffset) {
		this.pageOffset = pageOffset;
	}

	public Integer getTotal() {
		return total;
	}

	public void setTotal(Integer total) {
		this.total = total;
	}

	public String getPayoutBalance() {
		return payoutBalance;
	}

	public void setPayoutBalance(String payoutBalance) {
		this.payoutBalance = payoutBalance;
	}

}
