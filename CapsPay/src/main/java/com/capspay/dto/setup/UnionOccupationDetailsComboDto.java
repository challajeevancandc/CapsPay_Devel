package com.capspay.dto.setup;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.fasterxml.jackson.annotation.JsonInclude;

@JsonInclude(JsonInclude.Include.NON_NULL)
public class UnionOccupationDetailsComboDto {
	private Integer projectId;
	private Integer unionLocalId;
	private Integer jobTitleId;
	private String occupationCode;
	private String effectiveDate;
	private BigDecimal negotiatedRate;
	private String rateUnit;
	private BigDecimal guaranteeHours;
	private List<Map<String,Object>> workDates;
	private Integer contractId;
	private Integer scheduleId;

	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public Integer getUnionLocalId() {
		return unionLocalId;
	}
	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}
	public Integer getJobTitleId() {
		return jobTitleId;
	}
	public void setJobTitleId(Integer jobTitleId) {
		this.jobTitleId = jobTitleId;
	}
	public String getEffectiveDate() {
		return effectiveDate;
	}
	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}
	public BigDecimal getNegotiatedRate() {
		return negotiatedRate;
	}
	public void setNegotiatedRate(BigDecimal negotiatedRate) {
		this.negotiatedRate = negotiatedRate;
	}
	public String getRateUnit() {
		return rateUnit;
	}
	public void setRateUnit(String rateUnit) {
		this.rateUnit = rateUnit;
	}
	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}
	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}
	public List<Map<String, Object>> getWorkDates() {
		return workDates;
	}
	public void setWorkDates(List<Map<String, Object>> workDates) {
		this.workDates = workDates;
	}
	public String getOccupationCode() {
		return occupationCode;
	}
	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getScheduleId() {
		return scheduleId;
	}

	public void setScheduleId(Integer scheduleId) {
		this.scheduleId = scheduleId;
	}
}
