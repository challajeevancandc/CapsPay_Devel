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
	private BigDecimal maximumUnitsDaily;
	private BigDecimal capDaily;
	private BigDecimal capEpisode;
	private BigDecimal capProject;
	private BigDecimal capAnnual;
	private BigDecimal capAnnualPerClient;
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	private String tk6Value;
	private String tk7Value;
	private String tk8Value;
	private String tk9Value;
	private String tk10Value;
	
	private List<FringeRuleLineDetailDto> fringeRuleLineDetailDto;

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

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
