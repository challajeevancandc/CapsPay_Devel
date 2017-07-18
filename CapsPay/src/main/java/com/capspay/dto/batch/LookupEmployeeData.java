package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;

public class LookupEmployeeData implements Serializable {

	private static final long serialVersionUID = -4515473897016395468L;
	
	private Integer projectId;
	private int sorter;
	private String lastName;
	private String firstName;
	private String ssn;
	private String contractName;
	private String unionId;
	private String scheduleCode;
	private Integer clientEmployeeId;
	private Integer projectEmployeeId;
	private Integer contractUnionId;
	private Integer contractUnionScheduleId;
	private String occupationCode;
	private Integer occupationId;
	private int isDifferentProject;
	private Integer contractId;
	private Integer contractUnionScheduleOccupationId;
	private Integer unionLocalId;
	private Integer eorEmployeeId;
	private int updateCount;
	private Integer timecardTypeId;
	private Integer isSickTimeAccrual;
	
	// #1519: Show Project Employee Occupation Pay Rate and Rate Units in Project Employee Lookup search
	private BigDecimal payRate;
	private String rateUnits;

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public int getSorter() {
		return sorter;
	}

	public void setSorter(int sorter) {
		this.sorter = sorter;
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

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getScheduleCode() {
		return scheduleCode;
	}

	public void setScheduleCode(String scheduleCode) {
		this.scheduleCode = scheduleCode;
	}

	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public int getIsDifferentProject() {
		return isDifferentProject;
	}

	public void setIsDifferentProject(int isDifferentProject) {
		this.isDifferentProject = isDifferentProject;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getTimecardTypeId() {
		return timecardTypeId;
	}

	public void setTimecardTypeId(Integer timecardTypeId) {
		this.timecardTypeId = timecardTypeId;
	}

	
	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public BigDecimal getPayrate() {
		return payRate;
	}

	public void setPayrate(BigDecimal payRate) {
		this.payRate = payRate;
	}
	
	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}
}
