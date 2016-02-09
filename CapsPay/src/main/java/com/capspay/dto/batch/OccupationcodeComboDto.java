package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;

public class OccupationcodeComboDto implements Serializable {

	private static final long serialVersionUID = -2364425582571507033L;

	private Integer projectEmployeeId;
	private String occupationCode;
	private String description;
	private BigDecimal payRate;
	private String rateUnits;
	private BigDecimal minimumCallHours;
	private Integer scheduleOccupationId;
	private Integer projectEmployeeOccupationId;
	private Integer deleted;
	private Integer updateCount;
	private Integer occupationId;

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
	}

	public Integer getScheduleOccupationId() {
		return scheduleOccupationId;
	}

	public void setScheduleOccupationId(Integer scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}

	public Integer getProjectEmployeeOccupationId() {
		return projectEmployeeOccupationId;
	}

	public void setProjectEmployeeOccupationId(Integer projectEmployeeOccupationId) {
		this.projectEmployeeOccupationId = projectEmployeeOccupationId;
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

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

}
