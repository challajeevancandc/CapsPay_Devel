package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Date;

public class FringeRuleDetailDto implements Serializable {


	private static final long serialVersionUID = -5930096919734917799L;
    
	private Integer contractId;
	private Integer unionContractId;
	private Integer scheduleId;
	private String projectCategory;
	private String projectSpecialRule;
	private Integer scheduleOccupationId;
	private String budgetType;
	private String workZone;
	private String workState;
	private Integer isOnProd;
	private String workStatus;
	private String workStatusDescription;
	private Integer guaranteeDays;
	private Integer workDayNumber;
	private Integer clientId;
	private String clientType;
	private int batchId;
	private long employeeId;
	private String ssn;
	private Integer projectEmployeeId;
	private long timecardHeaderId;
	private String timecardType;
	private Integer isAllowPartialWorkWeek;
	private String previousTimecardType;
	//tcg.start_Of_Week--> String,
	private Integer calculationError;
	private Integer timecardHeaderUpdateCount;
	private long timecardDayId;
	
	private String workStartDate;
	private Date dateWorkStartDate;
	private String shortWorkStartDate;
	private String workEndDate;
	
	private String payTypeCode;
	private BigDecimal payTypeFringeAmount;
	private Integer multiplier;
	private String rateUnits;
	private BigDecimal payRate;
	private BigDecimal hourlyPayRate;
	private BigDecimal hourlyOTRate;
	private BigDecimal hourlyScaleRate;			
	private BigDecimal payUnits;
	private BigDecimal guaranteeHours;
	private BigDecimal actualWorkHours;
	private BigDecimal fringeableAmount;
	private BigDecimal nonFringeableAmount;
	private BigDecimal npAmount;
	private String description;
	private String multiplierCode;
	private Integer isHoliday;
	private Integer isVacation;
	private Integer fringeRuleId;
	private Integer fringeRuleAssignmentId;
	private Integer fringeLineId;
	private String fringeEffectiveDate;
	private String fringeCode;
	private String fringeType;
	private String fringeDayDescription;
	private String fringePayTypeCode;
	private Integer payToEmployee;
	private Integer billToClient;
	private String roundingCode;
	private BigDecimal minimumUnits;
	private BigDecimal maximumUnits;
	private BigDecimal maximumUnitsDaily;
	private BigDecimal capDaily;
	private BigDecimal capEpisode;
	private BigDecimal capProject;
	private BigDecimal capAnnual;
	private BigDecimal capAnnualPerClient;
	private Integer isExpired;
	private Integer isMultiDayError;
	private String jobTitle;
	private BigDecimal scaleMultiplier;
	
	//for clear fringes
	private Integer fringeEpisodeLine;
	private BigDecimal fringeEpisodeAmount;
	private Integer currentEpisodeFringe;
	private Integer fringeProjectLine;
	private BigDecimal fringeProjectAmount;
	private Integer currentProjectFringe;
	private Integer fringeAnnualLine;
	private BigDecimal fringeAnnualAmount;
	private Integer currentAnnualFringe;
	private BigDecimal totalEmployerFringes;
	private BigDecimal totalEmployeeFringes =  new BigDecimal(0.00);
	private BigDecimal totalAccrueFringes;
	
	// save fringes
	private boolean weekProcessed;
	private boolean dayProcessed;
	private BigDecimal totalGross;
	private BigDecimal paidWorkHours;
	private BigDecimal pensionHours;
	private BigDecimal holidayAmount;
	private BigDecimal holidayRate;
	private BigDecimal vacationAmount;
	private BigDecimal vacationRate;
	private Integer updateUser;
	
	//compute fringes
    private BigDecimal fringeQuantity;
    private BigDecimal fringeAmount;
    private BigDecimal fringeRate;
    private String FringeMultiplier;
    private String calculatedBy;
    private Integer includeNP;
    private BigDecimal multiplierAmount;
    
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
    private Integer currentDayFringe;
    private Integer maximumSumFringes;
    private BigDecimal fringeDayAmount;
    
    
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
	public Integer getIsOnProd() {
		return isOnProd;
	}
	public void setIsOnProd(Integer isOnProd) {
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
	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}
	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}
	public Integer getWorkDayNumber() {
		return workDayNumber;
	}
	public void setWorkDayNumber(Integer workDayNumber) {
		this.workDayNumber = workDayNumber;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
	public String getClientType() {
		return clientType;
	}
	public void setClientType(String clientType) {
		this.clientType = clientType;
	}
	public Integer getBatchId() {
		return batchId;
	}
	public void setBatchId(Integer batchId) {
		this.batchId = batchId;
	}
	public long getEmployeeId() {
		return employeeId;
	}
	public void setEmployeeId(long employeeId) {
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
	public long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}
	public String getTimecardType() {
		return timecardType;
	}
	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}
	public Integer getIsAllowPartialWorkWeek() {
		return isAllowPartialWorkWeek;
	}
	public void setIsAllowPartialWorkWeek(Integer isAllowPartialWorkWeek) {
		this.isAllowPartialWorkWeek = isAllowPartialWorkWeek;
	}
	public String getPreviousTimecardType() {
		return previousTimecardType;
	}
	public void setPreviousTimecardType(String previousTimecardType) {
		this.previousTimecardType = previousTimecardType;
	}
	
	public Integer getCalculationError() {
		return calculationError;
	}
	public void setCalculationError(Integer calculationError) {
		this.calculationError = calculationError;
	}
	public Integer getTimecardHeaderUpdateCount() {
		return timecardHeaderUpdateCount;
	}
	public void setTimecardHeaderUpdateCount(Integer timecardHeaderUpdateCount) {
		this.timecardHeaderUpdateCount = timecardHeaderUpdateCount;
	}
	public long getTimecardDayId() {
		return timecardDayId;
	}
	public void setTimecardDayId(long timecardDayId) {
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
	public Integer getMultiplier() {
		return multiplier;
	}
	public void setMultiplier(Integer multiplier) {
		this.multiplier = multiplier;
	}
	public void setBatchId(int batchId) {
		this.batchId = batchId;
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
	public Integer getIsHoliday() {
		return isHoliday;
	}
	public void setIsHoliday(Integer isHoliday) {
		this.isHoliday = isHoliday;
	}
	public Integer getIsVacation() {
		return isVacation;
	}
	public void setIsVacation(Integer isVacation) {
		this.isVacation = isVacation;
	}
	public Integer getFringeRuleId() {
		return fringeRuleId;
	}
	public void setFringeRuleId(Integer fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}
	public Integer getFringeRuleAssignmentId() {
		return fringeRuleAssignmentId;
	}
	public void setFringeRuleAssignmentId(Integer fringeRuleAssignmentId) {
		this.fringeRuleAssignmentId = fringeRuleAssignmentId;
	}
	public Integer getFringeLineId() {
		return fringeLineId;
	}
	public void setFringeLineId(Integer fringeLineId) {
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
	public Integer getIsExpired() {
		return isExpired;
	}
	public void setIsExpired(Integer isExpired) {
		this.isExpired = isExpired;
	}
	public Integer getIsMultiDayError() {
		return isMultiDayError;
	}
	public void setIsMultiDayError(Integer isMultiDayError) {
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
	public Integer getFringeEpisodeLine() {
		return fringeEpisodeLine;
	}
	public void setFringeEpisodeLine(Integer fringeEpisodeLine) {
		this.fringeEpisodeLine = fringeEpisodeLine;
	}
	public BigDecimal getFringeEpisodeAmount() {
		return fringeEpisodeAmount;
	}
	public void setFringeEpisodeAmount(BigDecimal fringeEpisodeAmount) {
		this.fringeEpisodeAmount = fringeEpisodeAmount;
	}
	public Integer getCurrentEpisodeFringe() {
		return currentEpisodeFringe;
	}
	public void setCurrentEpisodeFringe(Integer currentEpisodeFringe) {
		this.currentEpisodeFringe = currentEpisodeFringe;
	}
	public Integer getFringeProjectLine() {
		return fringeProjectLine;
	}
	public void setFringeProjectLine(Integer fringeProjectLine) {
		this.fringeProjectLine = fringeProjectLine;
	}
	public BigDecimal getFringeProjectAmount() {
		return fringeProjectAmount;
	}
	public void setFringeProjectAmount(BigDecimal fringeProjectAmount) {
		this.fringeProjectAmount = fringeProjectAmount;
	}
	public Integer getCurrentProjectFringe() {
		return currentProjectFringe;
	}
	public void setCurrentProjectFringe(Integer currentProjectFringe) {
		this.currentProjectFringe = currentProjectFringe;
	}
	public Integer getFringeAnnualLine() {
		return fringeAnnualLine;
	}
	public void setFringeAnnualLine(Integer fringeAnnualLine) {
		this.fringeAnnualLine = fringeAnnualLine;
	}
	public BigDecimal getFringeAnnualAmount() {
		return fringeAnnualAmount;
	}
	public void setFringeAnnualAmount(BigDecimal fringeAnnualAmount) {
		this.fringeAnnualAmount = fringeAnnualAmount;
	}
	public Integer getCurrentAnnualFringe() {
		return currentAnnualFringe;
	}
	public void setCurrentAnnualFringe(Integer currentAnnualFringe) {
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
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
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
	public Integer getIncludeNP() {
		return includeNP;
	}
	public void setIncludeNP(Integer includeNP) {
		this.includeNP = includeNP;
	}
	public BigDecimal getMultiplierAmount() {
		return multiplierAmount.setScale(6, RoundingMode.HALF_UP);
	}
	public void setMultiplierAmount(BigDecimal multiplierAmount) {
		this.multiplierAmount = multiplierAmount.setScale(6, RoundingMode.HALF_UP);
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
	public Integer getCurrentDayFringe() {
		return currentDayFringe;
	}
	public void setCurrentDayFringe(Integer currentDayFringe) {
		this.currentDayFringe = currentDayFringe;
	}
	public Integer getMaximumSumFringes() {
		return maximumSumFringes;
	}
	public void setMaximumSumFringes(Integer maximumSumFringes) {
		this.maximumSumFringes = maximumSumFringes;
	}
	public BigDecimal getFringeDayAmount() {
		return fringeDayAmount;
	}
	public void setFringeDayAmount(BigDecimal fringeDayAmount) {
		this.fringeDayAmount = fringeDayAmount;
	}
	
}
