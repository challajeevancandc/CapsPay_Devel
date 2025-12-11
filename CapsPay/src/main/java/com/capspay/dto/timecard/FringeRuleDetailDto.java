package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class FringeRuleDetailDto implements Serializable {

	private static final long serialVersionUID = -5930096919734917799L;

	private Integer contractId;
	private Integer unionContractId;
	private String unionId;
	private Integer unionLocalId;
	private Integer projectLocationId;
	private Integer occupationId;
	private Integer scheduleId;
	private String projectCategory;
	private String projectSpecialRule;
	private Integer scheduleOccupationId;
	private String budgetType;
	private String workZone;
	private String workState;
	private int isOnProd;
	private String workStatus;
	private String workStatusDescription;
	private int guaranteeDays;
	private int workDayNumber;
	private int clientId;
	private String clientType;
	private Long batchId;
	private Long employeeId;
	private String ssn;
	private Integer projectEmployeeId;
	private Long timecardHeaderId;
	private String timecardType;
	private int isAllowPartialWorkWeek;
	private String previousTimecardType;
	// tcg.start_Of_Week--> String,
	private int calculationError;
	private int timecardHeaderUpdateCount;
	private Long timecardDayId;
	private Long timecardGrossId;

	private String workStartDate;
	private Date dateWorkStartDate;
	private String shortWorkStartDate;
	private String workEndDate;

	private String payTypeCode;
	private BigDecimal payTypeFringeAmount = BigDecimal.ZERO;
	private BigDecimal multiplier = BigDecimal.ZERO;
	private String rateUnits;
	private BigDecimal payRate = BigDecimal.ZERO;
	private BigDecimal hourlyPayRate = BigDecimal.ZERO;
	private BigDecimal hourlyOTRate = BigDecimal.ZERO;
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO;
	private BigDecimal payUnits = BigDecimal.ZERO;
	private BigDecimal guaranteeHours = BigDecimal.ZERO;
	private BigDecimal actualWorkHours = BigDecimal.ZERO;
	private BigDecimal fringeableAmount = BigDecimal.ZERO;
	private BigDecimal nonFringeableAmount = BigDecimal.ZERO;
	private BigDecimal npAmount = BigDecimal.ZERO;
	private String description;
	private String multiplierCode;
	private int isHoliday;
	private int isVacation;
	private int fringeRuleId;
	private int fringeRuleAssignmentId;
	private int fringeLineId;
	private String fringeEffectiveDate;
	private String fringeCode;
	private String fringeType;
	private String fringeDayDescription;
	private String fringePayTypeCode;
	private int payToEmployee;
	private int billToClient;
	private String roundingCode;
	private BigDecimal minimumUnits = BigDecimal.ZERO;
	private BigDecimal maximumUnits = BigDecimal.ZERO;
	private BigDecimal minimumUnitsDaily = BigDecimal.ZERO;
	private BigDecimal maximumUnitsDaily = BigDecimal.ZERO;
	private BigDecimal capDaily = BigDecimal.ZERO;
	private BigDecimal capEpisode = BigDecimal.ZERO;
	private BigDecimal capProject = BigDecimal.ZERO;
	private BigDecimal capAnnual = BigDecimal.ZERO;
	private BigDecimal capAnnualPerClient = BigDecimal.ZERO;
	private int isExpired;
	private int isMultiDayError;
	private String jobTitle;
	private BigDecimal scaleMultiplier = BigDecimal.ZERO;

	// for clear fringes
	private int fringeEpisodeLine;
	private BigDecimal fringeEpisodeAmount = BigDecimal.ZERO;
	private int currentEpisodeFringe;
	private int fringeProjectLine;
	private BigDecimal fringeProjectAmount = BigDecimal.ZERO;
	private int currentProjectFringe;
	private int fringeAnnualLine;
	private BigDecimal fringeAnnualAmount = BigDecimal.ZERO;
	private int currentAnnualFringe;
	private BigDecimal totalEmployerFringes = BigDecimal.ZERO;
	private BigDecimal totalEmployeeFringes = BigDecimal.ZERO;
	private BigDecimal totalAccrueFringes;

	// save fringes
	private boolean weekProcessed;
	private boolean dayProcessed;
	private BigDecimal totalGross = BigDecimal.ZERO;
	private BigDecimal paidWorkHours = BigDecimal.ZERO;
	private BigDecimal pensionHours = BigDecimal.ZERO;
	private BigDecimal holidayAmount = BigDecimal.ZERO;
	private BigDecimal holidayRate = BigDecimal.ZERO;
	private BigDecimal vacationAmount = BigDecimal.ZERO;
	private BigDecimal vacationRate = BigDecimal.ZERO;
	private int updateUser;

	// compute fringes
	private BigDecimal fringeQuantity = BigDecimal.ZERO;
	private BigDecimal fringeAmount = BigDecimal.ZERO;
	private BigDecimal fringeRate = BigDecimal.ZERO;
	private String FringeMultiplier;
	private String calculatedBy;
	private int includeNP;
	private BigDecimal multiplierAmount = BigDecimal.ZERO;

	private String tk1Name;
	private String tk1Value;
	private String tk2Name;
	private String tk2Value;
	private String tk3Name;
	private String tk3Value;
	private String tk4Name;
	private String tk4Value;
	private String tk5Name;
	private String tk5Value;
	private String tk6Name;
	private String tk6Value;
	private String tk7Name;
	private String tk7Value;
	private String tk8Name;
	private String tk8Value;
	private String tk9Name;
	private String tk9Value;
	private String tk10Name;
	private String tk10Value;

	private String fringeEpisode;
	private int currentDayFringe;
	private int maximumSumFringes;
	private BigDecimal fringeDayAmount = BigDecimal.ZERO;
	private Integer locationId;
	private String geocode;
	private BigDecimal minAmtDaily = BigDecimal.ZERO;
	private BigDecimal maxUnitsPerWeek = BigDecimal.ZERO;
	private BigDecimal erMatchMaxPercent = BigDecimal.ZERO;
	private Integer isPaytypeTaxable;
	private BigDecimal erMatchMaxPercentRate = BigDecimal.ZERO;
	private Integer is401kFringeType = 0;
	private Integer frFringeLineDetailId;
	private Integer isWelfareDayFringe = 0;
	private Integer payPeriodWeekNumber;
	private Integer isShiftFringes;
	private Integer timecardTypeId;
	private Integer hasPayPeriod;
	private String payPeriodSOW;
	private String payPeriodStartDate;
	private Integer isCfwtExempt;

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getUnionContractId() {
		return unionContractId;
	}

	public void setUnionContractId(Integer unionContractId) {
		this.unionContractId = unionContractId;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public Integer getScheduleId() {
		return scheduleId;
	}

	public void setScheduleId(Integer scheduleId) {
		this.scheduleId = scheduleId;
	}

	public String getProjectCategory() {
		return projectCategory;
	}

	public void setProjectCategory(String projectCategory) {
		this.projectCategory = projectCategory;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public Integer getScheduleOccupationId() {
		return scheduleOccupationId;
	}

	public void setScheduleOccupationId(Integer scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}

	public String getBudgetType() {
		return budgetType;
	}

	public void setBudgetType(String budgetType) {
		this.budgetType = budgetType;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public int getIsOnProd() {
		return isOnProd;
	}

	public void setIsOnProd(int isOnProd) {
		this.isOnProd = isOnProd;
	}

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public String getWorkStatusDescription() {
		return workStatusDescription;
	}

	public void setWorkStatusDescription(String workStatusDescription) {
		this.workStatusDescription = workStatusDescription;
	}

	public int getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(int guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public int getWorkDayNumber() {
		return workDayNumber;
	}

	public void setWorkDayNumber(int workDayNumber) {
		this.workDayNumber = workDayNumber;
	}

	public int getClientId() {
		return clientId;
	}

	public void setClientId(int clientId) {
		this.clientId = clientId;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Long getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(Long employeeId) {
		this.employeeId = employeeId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public String getTimecardType() {
		return timecardType;
	}

	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}

	public int getIsAllowPartialWorkWeek() {
		return isAllowPartialWorkWeek;
	}

	public void setIsAllowPartialWorkWeek(int isAllowPartialWorkWeek) {
		this.isAllowPartialWorkWeek = isAllowPartialWorkWeek;
	}

	public String getPreviousTimecardType() {
		return previousTimecardType;
	}

	public void setPreviousTimecardType(String previousTimecardType) {
		this.previousTimecardType = previousTimecardType;
	}

	public int getCalculationError() {
		return calculationError;
	}

	public void setCalculationError(int calculationError) {
		this.calculationError = calculationError;
	}

	public int getTimecardHeaderUpdateCount() {
		return timecardHeaderUpdateCount;
	}

	public void setTimecardHeaderUpdateCount(int timecardHeaderUpdateCount) {
		this.timecardHeaderUpdateCount = timecardHeaderUpdateCount;
	}

	public Long getTimecardDayId() {
		return timecardDayId;
	}

	public void setTimecardDayId(Long timecardDayId) {
		this.timecardDayId = timecardDayId;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public Date getDateWorkStartDate() {
		return dateWorkStartDate;
	}

	public void setDateWorkStartDate(Date dateWorkStartDate) {
		this.dateWorkStartDate = dateWorkStartDate;
	}

	public String getShortWorkStartDate() {
		return shortWorkStartDate;
	}

	public void setShortWorkStartDate(String shortWorkStartDate) {
		this.shortWorkStartDate = shortWorkStartDate;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public String getPayTypeCode() {
		return payTypeCode;
	}

	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}

	public BigDecimal getPayTypeFringeAmount() {
		return payTypeFringeAmount;
	}

	public void setPayTypeFringeAmount(BigDecimal payTypeFringeAmount) {
		this.payTypeFringeAmount = payTypeFringeAmount;
	}

	public BigDecimal getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(BigDecimal multiplier) {
		this.multiplier = multiplier;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public BigDecimal getHourlyOTRate() {
		return hourlyOTRate;
	}

	public void setHourlyOTRate(BigDecimal hourlyOTRate) {
		this.hourlyOTRate = hourlyOTRate;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getPayUnits() {
		return payUnits;
	}

	public void setPayUnits(BigDecimal payUnits) {
		this.payUnits = payUnits;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public BigDecimal getActualWorkHours() {
		return actualWorkHours;
	}

	public void setActualWorkHours(BigDecimal actualWorkHours) {
		this.actualWorkHours = actualWorkHours;
	}

	public BigDecimal getFringeableAmount() {
		return fringeableAmount;
	}

	public void setFringeableAmount(BigDecimal fringeableAmount) {
		this.fringeableAmount = fringeableAmount;
	}

	public BigDecimal getNonFringeableAmount() {
		return nonFringeableAmount;
	}

	public void setNonFringeableAmount(BigDecimal nonFringeableAmount) {
		this.nonFringeableAmount = nonFringeableAmount;
	}

	public BigDecimal getNpAmount() {
		return npAmount;
	}

	public void setNpAmount(BigDecimal npAmount) {
		this.npAmount = npAmount;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getMultiplierCode() {
		return multiplierCode;
	}

	public void setMultiplierCode(String multiplierCode) {
		this.multiplierCode = multiplierCode;
	}

	public int getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(int isHoliday) {
		this.isHoliday = isHoliday;
	}

	public int getIsVacation() {
		return isVacation;
	}

	public void setIsVacation(int isVacation) {
		this.isVacation = isVacation;
	}

	public int getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(int fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}

	public int getFringeRuleAssignmentId() {
		return fringeRuleAssignmentId;
	}

	public void setFringeRuleAssignmentId(int fringeRuleAssignmentId) {
		this.fringeRuleAssignmentId = fringeRuleAssignmentId;
	}

	public int getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(int fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public String getFringeEffectiveDate() {
		return fringeEffectiveDate;
	}

	public void setFringeEffectiveDate(String fringeEffectiveDate) {
		this.fringeEffectiveDate = fringeEffectiveDate;
	}

	public String getFringeCode() {
		return fringeCode;
	}

	public void setFringeCode(String fringeCode) {
		this.fringeCode = fringeCode;
	}

	public String getFringeType() {
		return fringeType;
	}

	public void setFringeType(String fringeType) {
		this.fringeType = fringeType;
	}

	public String getFringeDayDescription() {
		return fringeDayDescription;
	}

	public void setFringeDayDescription(String fringeDayDescription) {
		this.fringeDayDescription = fringeDayDescription;
	}

	public String getFringePayTypeCode() {
		return fringePayTypeCode;
	}

	public void setFringePayTypeCode(String fringePayTypeCode) {
		this.fringePayTypeCode = fringePayTypeCode;
	}

	public int getPayToEmployee() {
		return payToEmployee;
	}

	public void setPayToEmployee(int payToEmployee) {
		this.payToEmployee = payToEmployee;
	}

	public int getBillToClient() {
		return billToClient;
	}

	public void setBillToClient(int billToClient) {
		this.billToClient = billToClient;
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

	public int getIsExpired() {
		return isExpired;
	}

	public void setIsExpired(int isExpired) {
		this.isExpired = isExpired;
	}

	public int getIsMultiDayError() {
		return isMultiDayError;
	}

	public void setIsMultiDayError(int isMultiDayError) {
		this.isMultiDayError = isMultiDayError;
	}

	public String getJobTitle() {
		return jobTitle;
	}

	public void setJobTitle(String jobTitle) {
		this.jobTitle = jobTitle;
	}

	public BigDecimal getScaleMultiplier() {
		return scaleMultiplier;
	}

	public void setScaleMultiplier(BigDecimal scaleMultiplier) {
		this.scaleMultiplier = scaleMultiplier;
	}

	public int getFringeEpisodeLine() {
		return fringeEpisodeLine;
	}

	public void setFringeEpisodeLine(int fringeEpisodeLine) {
		this.fringeEpisodeLine = fringeEpisodeLine;
	}

	public BigDecimal getFringeEpisodeAmount() {
		return fringeEpisodeAmount;
	}

	public void setFringeEpisodeAmount(BigDecimal fringeEpisodeAmount) {
		this.fringeEpisodeAmount = fringeEpisodeAmount;
	}

	public int getCurrentEpisodeFringe() {
		return currentEpisodeFringe;
	}

	public void setCurrentEpisodeFringe(int currentEpisodeFringe) {
		this.currentEpisodeFringe = currentEpisodeFringe;
	}

	public int getFringeProjectLine() {
		return fringeProjectLine;
	}

	public void setFringeProjectLine(int fringeProjectLine) {
		this.fringeProjectLine = fringeProjectLine;
	}

	public BigDecimal getFringeProjectAmount() {
		return fringeProjectAmount;
	}

	public void setFringeProjectAmount(BigDecimal fringeProjectAmount) {
		this.fringeProjectAmount = fringeProjectAmount;
	}

	public int getCurrentProjectFringe() {
		return currentProjectFringe;
	}

	public void setCurrentProjectFringe(int currentProjectFringe) {
		this.currentProjectFringe = currentProjectFringe;
	}

	public int getFringeAnnualLine() {
		return fringeAnnualLine;
	}

	public void setFringeAnnualLine(int fringeAnnualLine) {
		this.fringeAnnualLine = fringeAnnualLine;
	}

	public BigDecimal getFringeAnnualAmount() {
		return fringeAnnualAmount;
	}

	public void setFringeAnnualAmount(BigDecimal fringeAnnualAmount) {
		this.fringeAnnualAmount = fringeAnnualAmount;
	}

	public int getCurrentAnnualFringe() {
		return currentAnnualFringe;
	}

	public void setCurrentAnnualFringe(int currentAnnualFringe) {
		this.currentAnnualFringe = currentAnnualFringe;
	}

	public BigDecimal getTotalEmployerFringes() {
		return totalEmployerFringes;
	}

	public void setTotalEmployerFringes(BigDecimal totalEmployerFringes) {
		this.totalEmployerFringes = totalEmployerFringes;
	}

	public BigDecimal getTotalEmployeeFringes() {
		return totalEmployeeFringes;
	}

	public void setTotalEmployeeFringes(BigDecimal totalEmployeeFringes) {
		this.totalEmployeeFringes = totalEmployeeFringes;
	}

	public BigDecimal getTotalAccrueFringes() {
		return totalAccrueFringes;
	}

	public void setTotalAccrueFringes(BigDecimal totalAccrueFringes) {
		this.totalAccrueFringes = totalAccrueFringes;
	}

	public boolean isWeekProcessed() {
		return weekProcessed;
	}

	public void setWeekProcessed(boolean weekProcessed) {
		this.weekProcessed = weekProcessed;
	}

	public boolean isDayProcessed() {
		return dayProcessed;
	}

	public void setDayProcessed(boolean dayProcessed) {
		this.dayProcessed = dayProcessed;
	}

	public BigDecimal getTotalGross() {
		return totalGross;
	}

	public void setTotalGross(BigDecimal totalGross) {
		this.totalGross = totalGross;
	}

	public BigDecimal getPaidWorkHours() {
		return paidWorkHours;
	}

	public void setPaidWorkHours(BigDecimal paidWorkHours) {
		this.paidWorkHours = paidWorkHours;
	}

	public BigDecimal getPensionHours() {
		return pensionHours;
	}

	public void setPensionHours(BigDecimal pensionHours) {
		this.pensionHours = pensionHours;
	}

	public BigDecimal getHolidayAmount() {
		return holidayAmount;
	}

	public void setHolidayAmount(BigDecimal holidayAmount) {
		this.holidayAmount = holidayAmount;
	}

	public BigDecimal getHolidayRate() {
		return holidayRate;
	}

	public void setHolidayRate(BigDecimal holidayRate) {
		this.holidayRate = holidayRate;
	}

	public BigDecimal getVacationAmount() {
		return vacationAmount;
	}

	public void setVacationAmount(BigDecimal vacationAmount) {
		this.vacationAmount = vacationAmount;
	}

	public BigDecimal getVacationRate() {
		return vacationRate;
	}

	public void setVacationRate(BigDecimal vacationRate) {
		this.vacationRate = vacationRate;
	}

	public int getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}

	public BigDecimal getFringeQuantity() {
		return fringeQuantity;
	}

	public void setFringeQuantity(BigDecimal fringeQuantity) {
		this.fringeQuantity = fringeQuantity;
	}

	public BigDecimal getFringeAmount() {
		return fringeAmount;
	}

	public void setFringeAmount(BigDecimal fringeAmount) {
		this.fringeAmount = fringeAmount;
	}

	public BigDecimal getFringeRate() {
		return fringeRate;
	}

	public void setFringeRate(BigDecimal fringeRate) {
		this.fringeRate = fringeRate;
	}

	public String getFringeMultiplier() {
		return FringeMultiplier;
	}

	public void setFringeMultiplier(String fringeMultiplier) {
		FringeMultiplier = fringeMultiplier;
	}

	public String getCalculatedBy() {
		return calculatedBy;
	}

	public void setCalculatedBy(String calculatedBy) {
		this.calculatedBy = calculatedBy;
	}

	public int getIncludeNP() {
		return includeNP;
	}

	public void setIncludeNP(int includeNP) {
		this.includeNP = includeNP;
	}

	public BigDecimal getMultiplierAmount() {
		return multiplierAmount;
	}

	public void setMultiplierAmount(BigDecimal multiplierAmount) {
		this.multiplierAmount = multiplierAmount;
	}

	public String getTk1Name() {
		return tk1Name;
	}

	public void setTk1Name(String tk1Name) {
		this.tk1Name = tk1Name;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Name() {
		return tk2Name;
	}

	public void setTk2Name(String tk2Name) {
		this.tk2Name = tk2Name;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Name() {
		return tk3Name;
	}

	public void setTk3Name(String tk3Name) {
		this.tk3Name = tk3Name;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Name() {
		return tk4Name;
	}

	public void setTk4Name(String tk4Name) {
		this.tk4Name = tk4Name;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Name() {
		return tk5Name;
	}

	public void setTk5Name(String tk5Name) {
		this.tk5Name = tk5Name;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Name() {
		return tk6Name;
	}

	public void setTk6Name(String tk6Name) {
		this.tk6Name = tk6Name;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Name() {
		return tk7Name;
	}

	public void setTk7Name(String tk7Name) {
		this.tk7Name = tk7Name;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Name() {
		return tk8Name;
	}

	public void setTk8Name(String tk8Name) {
		this.tk8Name = tk8Name;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Name() {
		return tk9Name;
	}

	public void setTk9Name(String tk9Name) {
		this.tk9Name = tk9Name;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Name() {
		return tk10Name;
	}

	public void setTk10Name(String tk10Name) {
		this.tk10Name = tk10Name;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
	}

	public String getFringeEpisode() {
		return fringeEpisode;
	}

	public void setFringeEpisode(String fringeEpisode) {
		this.fringeEpisode = fringeEpisode;
	}

	public int getCurrentDayFringe() {
		return currentDayFringe;
	}

	public void setCurrentDayFringe(int currentDayFringe) {
		this.currentDayFringe = currentDayFringe;
	}

	public int getMaximumSumFringes() {
		return maximumSumFringes;
	}

	public void setMaximumSumFringes(int maximumSumFringes) {
		this.maximumSumFringes = maximumSumFringes;
	}

	public BigDecimal getFringeDayAmount() {
		return fringeDayAmount;
	}

	public void setFringeDayAmount(BigDecimal fringeDayAmount) {
		this.fringeDayAmount = fringeDayAmount;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public String getGeocode() {
		return geocode;
	}

	public void setGeocode(String geocode) {
		this.geocode = geocode;
	}

	public Long getTimecardGrossId() {
		return timecardGrossId;
	}

	public void setTimecardGrossId(Long timecardGrossId) {
		this.timecardGrossId = timecardGrossId;
	}

	public BigDecimal getMinAmtDaily() {
		return minAmtDaily;
	}

	public void setMinAmtDaily(BigDecimal minAmtDaily) {
		this.minAmtDaily = minAmtDaily;
	}

	public BigDecimal getMaxUnitsPerWeek() {
		return maxUnitsPerWeek;
	}

	public void setMaxUnitsPerWeek(BigDecimal maxUnitsPerWeek) {
		this.maxUnitsPerWeek = maxUnitsPerWeek;
	}

	public BigDecimal getErMatchMaxPercent() {
		return erMatchMaxPercent;
	}

	public void setErMatchMaxPercent(BigDecimal erMatchMaxPercent) {
		this.erMatchMaxPercent = erMatchMaxPercent;
	}

	public Integer getIsPaytypeTaxable() {
		return isPaytypeTaxable;
	}

	public void setIsPaytypeTaxable(Integer isPaytypeTaxable) {
		this.isPaytypeTaxable = isPaytypeTaxable;
	}

	public BigDecimal getErMatchMaxPercentRate() {
		return erMatchMaxPercentRate;
	}

	public void setErMatchMaxPercentRate(BigDecimal erMatchMaxPercentRate) {
		this.erMatchMaxPercentRate = erMatchMaxPercentRate;
	}

	public Integer getIs401kFringeType() {
		return is401kFringeType;
	}

	public void setIs401kFringeType(Integer is401kFringeType) {
		this.is401kFringeType = is401kFringeType;
	}

	public Integer getFrFringeLineDetailId() {
		return frFringeLineDetailId;
	}

	public void setFrFringeLineDetailId(Integer frFringeLineDetailId) {
		this.frFringeLineDetailId = frFringeLineDetailId;
	}

	public Integer getIsWelfareDayFringe() {
		return isWelfareDayFringe;
	}

	public void setIsWelfareDayFringe(Integer isWelfareDayFringe) {
		this.isWelfareDayFringe = isWelfareDayFringe;
	}

	public Integer getPayPeriodWeekNumber() {
		return payPeriodWeekNumber;
	}

	public void setPayPeriodWeekNumber(Integer payPeriodWeekNumber) {
		this.payPeriodWeekNumber = payPeriodWeekNumber;
	}

	public Integer getIsShiftFringes() {
		return isShiftFringes;
	}

	public void setIsShiftFringes(Integer isShiftFringes) {
		this.isShiftFringes = isShiftFringes;
	}

	public Integer getTimecardTypeId() {
		return timecardTypeId;
	}

	public void setTimecardTypeId(Integer timecardTypeId) {
		this.timecardTypeId = timecardTypeId;
	}

	public Integer getHasPayPeriod() {
		return hasPayPeriod;
	}

	public void setHasPayPeriod(Integer hasPayPeriod) {
		this.hasPayPeriod = hasPayPeriod;
	}

	public String getPayPeriodSOW() {
		return payPeriodSOW;
	}

	public void setPayPeriodSOW(String payPeriodSOW) {
		this.payPeriodSOW = payPeriodSOW;
	}

	public String getPayPeriodStartDate() {
		return payPeriodStartDate;
	}

	public void setPayPeriodStartDate(String payPeriodStartDate) {
		this.payPeriodStartDate = payPeriodStartDate;
	}

	public Integer getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(Integer isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}
}
