package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class FringeRuleLineDto implements Serializable {

	private static final long serialVersionUID = 3356617249798596027L;

	private Long fringeLineId;

	private Long fringeRuleId;

	private Long fringeTypeId;

	private String overheadType;

	private Integer payToEmployee;

	private Integer billToClient;

	private Integer sentToAm;

	private String payTypeCode;

	private Integer includeMp;

	private Integer includeNp;

	private Integer includeLd;

	private Integer includeRv;

	private Integer includePf;

	private Integer includeGross;

	private Integer includeHoliday;

	private Integer includeVacation;

	private Integer includeTravelday;

	private Integer includeIdleDay;

	private Integer includeExpense;

	private Integer deleted;

	private Integer updateCount = 0;

	private Date updateDatetime = new Date();

	private Long updateUser;

	private String fringeType;

	private String fringeSubType;
	
	FringeRuleLineDetailDto fringeRuleLineDetailDto;

	public Long getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Long fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public Long getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Long fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}

	public Long getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(Long fringeTypeId) {
		this.fringeTypeId = fringeTypeId;
	}

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public Integer getPayToEmployee() {
		return payToEmployee;
	}

	public void setPayToEmployee(Integer payToEmployee) {
		this.payToEmployee = payToEmployee;
	}

	public Integer getBillToClient() {
		return billToClient;
	}

	public void setBillToClient(Integer billToClient) {
		this.billToClient = billToClient;
	}

	public Integer getSentToAm() {
		return sentToAm;
	}

	public void setSentToAm(Integer sentToAm) {
		this.sentToAm = sentToAm;
	}

	public String getPayTypeCode() {
		return payTypeCode;
	}

	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}

	public Integer getIncludeMp() {
		return includeMp;
	}

	public void setIncludeMp(Integer includeMp) {
		this.includeMp = includeMp;
	}

	public Integer getIncludeNp() {
		return includeNp;
	}

	public void setIncludeNp(Integer includeNp) {
		this.includeNp = includeNp;
	}

	public Integer getIncludeLd() {
		return includeLd;
	}

	public void setIncludeLd(Integer includeLd) {
		this.includeLd = includeLd;
	}

	public Integer getIncludeRv() {
		return includeRv;
	}

	public void setIncludeRv(Integer includeRv) {
		this.includeRv = includeRv;
	}

	public Integer getIncludePf() {
		return includePf;
	}

	public void setIncludePf(Integer includePf) {
		this.includePf = includePf;
	}

	public Integer getIncludeGross() {
		return includeGross;
	}

	public void setIncludeGross(Integer includeGross) {
		this.includeGross = includeGross;
	}

	public Integer getIncludeHoliday() {
		return includeHoliday;
	}

	public void setIncludeHoliday(Integer includeHoliday) {
		this.includeHoliday = includeHoliday;
	}

	public Integer getIncludeVacation() {
		return includeVacation;
	}

	public void setIncludeVacation(Integer includeVacation) {
		this.includeVacation = includeVacation;
	}

	public Integer getIncludeTravelday() {
		return includeTravelday;
	}

	public void setIncludeTravelday(Integer includeTravelday) {
		this.includeTravelday = includeTravelday;
	}

	public Integer getIncludeIdleDay() {
		return includeIdleDay;
	}

	public void setIncludeIdleDay(Integer includeIdleDay) {
		this.includeIdleDay = includeIdleDay;
	}

	public Integer getIncludeExpense() {
		return includeExpense;
	}

	public void setIncludeExpense(Integer includeExpense) {
		this.includeExpense = includeExpense;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public String getFringeType() {
		return fringeType;
	}

	public void setFringeType(String fringeType) {
		this.fringeType = fringeType;
	}

	public String getFringeSubType() {
		return fringeSubType;
	}

	public void setFringeSubType(String fringeSubType) {
		this.fringeSubType = fringeSubType;
	}

	public FringeRuleLineDetailDto getFringeRuleLineDetailDto() {
		return fringeRuleLineDetailDto;
	}

	public void setFringeRuleLineDetailDto(
			FringeRuleLineDetailDto fringeRuleLineDetailDto) {
		this.fringeRuleLineDetailDto = fringeRuleLineDetailDto;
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

}
