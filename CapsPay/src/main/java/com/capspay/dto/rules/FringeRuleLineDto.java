package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class FringeRuleLineDto implements Serializable {

	private static final long serialVersionUID = 3356617249798596027L;

	private Integer fringeLineId;
	private Integer fringeRuleId;
	private Integer fringeTypeId;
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
	private Integer isIncludePensionGross;
	private Integer isIncludePensionUnits;
	private Integer isTrainingTrust;
	private Integer deleted;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private Integer updateUser;
	private String fringeType;
	private String fringeSubType;
	private String userId;
	
	private Integer fringeLineDetailId;
	private BigDecimal amount;
	private String multiplierCode;
	private String roundingCode;
	private BigDecimal minimumUnits;
	private BigDecimal maximumUnits;
	private BigDecimal minimumUnitsDaily;
	private BigDecimal maximumUnitsDaily;
	private BigDecimal capDaily;
	private BigDecimal capEpisode;
	private BigDecimal capProject;
	private BigDecimal capAnnual;
	private BigDecimal capAnnualPerClient;
	private Integer inUse;
	private Integer isHNWDoNotCalculate;
	private BigDecimal erMatchMaxPercent;
	private Integer is401k;
	private BigDecimal maxUnitsPerWeek;
	private Integer isInfoOnly;
	private List<FringeRuleLineDetailDto> fringeRuleLineDetailDto;
	private BigDecimal minAmtDaily ;
	private Integer isShowOnCheckStub;

	public Integer getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Integer fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public Integer getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Integer fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}

	public Integer getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(Integer fringeTypeId) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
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

	public List<FringeRuleLineDetailDto> getFringeRuleLineDetailDto() {
		return fringeRuleLineDetailDto;
	}

	public void setFringeRuleLineDetailDto(
			List<FringeRuleLineDetailDto> fringeRuleLineDetailDto) {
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

	public Integer getFringeLineDetailId() {
		return fringeLineDetailId;
	}

	public void setFringeLineDetailId(Integer fringeLineDetailId) {
		this.fringeLineDetailId = fringeLineDetailId;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public String getMultiplierCode() {
		return multiplierCode;
	}

	public void setMultiplierCode(String multiplierCode) {
		this.multiplierCode = multiplierCode;
	}

	public String getRoundingCode() {
		return roundingCode;
	}

	public void setRoundingCode(String roundingCode) {
		this.roundingCode = roundingCode;
	}

	public BigDecimal getMinimumUnits() {
		return minimumUnits;
	}

	public void setMinimumUnits(BigDecimal minimumUnits) {
		this.minimumUnits = minimumUnits;
	}

	public BigDecimal getMaximumUnits() {
		return maximumUnits;
	}

	public void setMaximumUnits(BigDecimal maximumUnits) {
		this.maximumUnits = maximumUnits;
	}

	public BigDecimal getMinimumUnitsDaily() {
		return minimumUnitsDaily;
	}

	public void setMinimumUnitsDaily(BigDecimal minimumUnitsDaily) {
		this.minimumUnitsDaily = minimumUnitsDaily;
	}

	public BigDecimal getMaximumUnitsDaily() {
		return maximumUnitsDaily;
	}

	public void setMaximumUnitsDaily(BigDecimal maximumUnitsDaily) {
		this.maximumUnitsDaily = maximumUnitsDaily;
	}

	public BigDecimal getCapDaily() {
		return capDaily;
	}

	public void setCapDaily(BigDecimal capDaily) {
		this.capDaily = capDaily;
	}

	public BigDecimal getCapEpisode() {
		return capEpisode;
	}

	public void setCapEpisode(BigDecimal capEpisode) {
		this.capEpisode = capEpisode;
	}

	public BigDecimal getCapProject() {
		return capProject;
	}

	public void setCapProject(BigDecimal capProject) {
		this.capProject = capProject;
	}

	public BigDecimal getCapAnnual() {
		return capAnnual;
	}

	public void setCapAnnual(BigDecimal capAnnual) {
		this.capAnnual = capAnnual;
	}

	public BigDecimal getCapAnnualPerClient() {
		return capAnnualPerClient;
	}

	public void setCapAnnualPerClient(BigDecimal capAnnualPerClient) {
		this.capAnnualPerClient = capAnnualPerClient;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getInUse() {
		return inUse;
	}

	public void setInUse(Integer inUse) {
		this.inUse = inUse;
	}

	public Integer getIsIncludePensionGross() {
		return isIncludePensionGross;
	}

	public void setIsIncludePensionGross(Integer isIncludePensionGross) {
		this.isIncludePensionGross = isIncludePensionGross;
	}

	public Integer getIsIncludePensionUnits() {
		return isIncludePensionUnits;
	}

	public void setIsIncludePensionUnits(Integer isIncludePensionUnits) {
		this.isIncludePensionUnits = isIncludePensionUnits;
	}

	public Integer getIsTrainingTrust() {
		return isTrainingTrust;
	}

	public void setIsTrainingTrust(Integer isTrainingTrust) {
		this.isTrainingTrust = isTrainingTrust;
	}

	public BigDecimal getMinAmtDaily() {
		return minAmtDaily;
	}

	public void setMinAmtDaily(BigDecimal minAmtDaily) {
		this.minAmtDaily = minAmtDaily;
	}

	public Integer getIsHNWDoNotCalculate() {
		return isHNWDoNotCalculate;
	}

	public void setIsHNWDoNotCalculate(Integer isHNWDoNotCalculate) {
		this.isHNWDoNotCalculate = isHNWDoNotCalculate;
	}

	public BigDecimal getErMatchMaxPercent() {
		return erMatchMaxPercent;
	}

	public void setErMatchMaxPercent(BigDecimal erMatchMaxPercent) {
		this.erMatchMaxPercent = erMatchMaxPercent;
	}
	
	public Integer getIs401k() {
		return is401k;
	}

	public void setIs401k(Integer is401k) {
		this.is401k = is401k;
	}

	public BigDecimal getMaxUnitsPerWeek() {
		return maxUnitsPerWeek;
	}

	public void setMaxUnitsPerWeek(BigDecimal maxUnitsPerWeek) {
		this.maxUnitsPerWeek = maxUnitsPerWeek;
	}

	public Integer getIsInfoOnly() {return isInfoOnly;}

	public void setIsInfoOnly(Integer isInfoOnly) {this.isInfoOnly = isInfoOnly;}

	public Integer getIsShowOnCheckStub() {
		return isShowOnCheckStub;
	}

	public void setIsShowOnCheckStub(Integer isShowOnCheckStub) {
		this.isShowOnCheckStub = isShowOnCheckStub;
	}
}