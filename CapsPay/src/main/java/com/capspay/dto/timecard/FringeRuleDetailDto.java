package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class FringeRuleDetailDto implements Serializable {


	private static final long serialVersionUID = -5930096919734917799L;
    
/*	private Integer contractId;
	private Integer unionContractId;
	private Integer scheduleId;
	private String projectCategory;
	private String projectSpecialRule;
	private Integer scheduleOccupationId;
	private String budgetType;
	private String workZone;
	private Integer isOnProd;
	private String workStatus;
	private String workStatusDescription;
	private Integer guaranteeDays;
	private Integer workDayNumber;
	private String workStartDate;
	private Integer clientId;
	private String clientType;
	private Integer batchId;
	private long employeeId;
	private String ssn;
	
	
	
	private Date dateWorkStartDate;
	private String shortWorkStartDate;
	private String workEndDate;*/
	
	
	
	
	
	
	
	private int updateUser;
	private String jobTitle;
	private String scaleMultiplier = "0";
	private boolean dayProcessed;
	private boolean weekProcessed;
	private int pass;
	private int calculateAccruals;
	private int batchId;
	private long employeeId;
	private long projectEmployeeId;
	private String unionId;
	private String unionContractId;
	private String clientId;
	private String clientType;
	private String contractId;
	private int scheduleId;
	private int scheduleOccupationId;
	private int scheduleOccupationId2;
	private String workZone;
	private String prod;
	private String subContractType;
	private String projectCategory;
	private String projectSpecialRule;
	private String workStatus;
	private String workStatusDesc;
	private int fringeRuleId;
	private int fringeRuleAssignmentId;
	private String fringeLine;
	private String fringeEffectiveDate;
	private String fringeCode;
	private String fringeType;
	private String fringeSubType;
	private String description;
	private String calculatedBy;
	private String multiplierCode;
	private String multiplierAmount;
	private String roundingCode;
	private String minimumUnits;
	private String maximumUnits;
	private String maximumUnitsDaily;
	private String capDaily;
	private String capEpisode;
	private String capProject;
	private String capAnnual;
	private String capAnnualPerClient;
	private String sortOrder;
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
	private String payToEmployee;
	private String billToClient;
	private String payTypeCode;
	private String payTypeFringeAmount;

	private String includeHoliday;
	private String includeVacation;

	private String includeExpenses;

	private String isHoliday;
	private String isVacation;
	private long timecardHeaderId;
	private String calculationError;
	private String totalGross;
	private int timecardHeaderUpdateCount;
	private String timecardType;
	private String allowPartialWorkWeek;
	private String previousTimecardType;
	private String timecardDayId;
	private String workStartDate;
	private Date dateWorkStartDate;
	private String shortWorkStartDate;
	private String workEndDate;
	private int guaranteeDays;
	private int workDayNum;
	private String fringePayTypeCode;
	private String rateUnits;
	private String multiplier;
	private String payRate;
	private String hourlyPayRate;
	private String hourlyOTRate;
	private String hourlyScaleRate;
	private String payUnits;
	private String guaranteeHours;
	private String actualWorkHours;
	private String paidWorkHours;
	private String pensionHours;
	private String fringeableAmount;
	private String nonFringeableAmount;
	private String holidayAmt;
	private String vacationAmt;
	private String holidayRate;
	private String vacationRate;


	private String isExpired;
	private int isMultiDayError = 0;

	private int includeNP = 0;
	private String npAmount;
	

	private int currentDayFringe = -1;
	private int fringeDayLine;
	private String fringeDayDescription;
	private BigDecimal fringeDayAmount;
	private int currentEpisode = -1;
	private int currentEpisodeFringe;
	private String fringeEpisodes;
	private int fringeEpisodeLine;
	private String fringeEpisodeDescription;
	private BigDecimal fringeEpisodeAmount;
	private int currentProjectFringe = -1;
	private int fringeProjectLine;
	private String fringeProjectDescription;
	private BigDecimal fringeProjectAmount;
	private int currentAnnualFringe = -1;
	private int fringeAnnualLine;
	private String fringeAnnualDescription;
	private BigDecimal fringeAnnualAmount;
	private int currentAnnualPerClientFringe = -1;
	private int fringeAnnualPerClientLine;
	private String fringeAnnualPerClientDescription;
	private BigDecimal fringeAnnualPerClientAmount;
	private String clientCalcFringes = ""; 
	private String contractCalcFringes = "";
	private String fringeDate = "";
	
	
	private BigDecimal   totalEmployerFringes;
	private BigDecimal   totalEmployeeFringes;
	private BigDecimal   totalAccrueFringes;

	
	
	public int getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}
	public String getJobTitle() {
		return jobTitle;
	}
	public void setJobTitle(String jobTitle) {
		this.jobTitle = jobTitle;
	}
	public String getScaleMultiplier() {
		return scaleMultiplier;
	}
	public void setScaleMultiplier(String scaleMultiplier) {
		this.scaleMultiplier = scaleMultiplier;
	}
	public boolean isDayProcessed() {
		return dayProcessed;
	}
	public void setDayProcessed(boolean dayProcessed) {
		this.dayProcessed = dayProcessed;
	}
	public boolean isWeekProcessed() {
		return weekProcessed;
	}
	public void setWeekProcessed(boolean weekProcessed) {
		this.weekProcessed = weekProcessed;
	}
	public int getPass() {
		return pass;
	}
	public void setPass(int pass) {
		this.pass = pass;
	}
	public int getCalculateAccruals() {
		return calculateAccruals;
	}
	public void setCalculateAccruals(int calculateAccruals) {
		this.calculateAccruals = calculateAccruals;
	}
	public int getBatchId() {
		return batchId;
	}
	public void setBatchId(int batchId) {
		this.batchId = batchId;
	}
	public long getEmployeeId() {
		return employeeId;
	}
	public void setEmployeeId(long employeeId) {
		this.employeeId = employeeId;
	}
	public long getProjectEmployeeId() {
		return projectEmployeeId;
	}
	public void setProjectEmployeeId(long projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}
	public String getUnionId() {
		return unionId;
	}
	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}
	public String getUnionContractId() {
		return unionContractId;
	}
	public void setUnionContractId(String unionContractId) {
		this.unionContractId = unionContractId;
	}
	public String getClientId() {
		return clientId;
	}
	public void setClientId(String clientId) {
		this.clientId = clientId;
	}
	public String getClientType() {
		return clientType;
	}
	public void setClientType(String clientType) {
		this.clientType = clientType;
	}
	public String getContractId() {
		return contractId;
	}
	public void setContractId(String contractId) {
		this.contractId = contractId;
	}
	public int getScheduleId() {
		return scheduleId;
	}
	public void setScheduleId(int scheduleId) {
		this.scheduleId = scheduleId;
	}
	public int getScheduleOccupationId() {
		return scheduleOccupationId;
	}
	public void setScheduleOccupationId(int scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}
	public int getScheduleOccupationId2() {
		return scheduleOccupationId2;
	}
	public void setScheduleOccupationId2(int scheduleOccupationId2) {
		this.scheduleOccupationId2 = scheduleOccupationId2;
	}
	public String getWorkZone() {
		return workZone;
	}
	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}
	public String getProd() {
		return prod;
	}
	public void setProd(String prod) {
		this.prod = prod;
	}
	public String getSubContractType() {
		return subContractType;
	}
	public void setSubContractType(String subContractType) {
		this.subContractType = subContractType;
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
	public String getWorkStatus() {
		return workStatus;
	}
	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}
	public String getWorkStatusDesc() {
		return workStatusDesc;
	}
	public void setWorkStatusDesc(String workStatusDesc) {
		this.workStatusDesc = workStatusDesc;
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
	public String getFringeLine() {
		return fringeLine;
	}
	public void setFringeLine(String fringeLine) {
		this.fringeLine = fringeLine;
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
	public String getFringeSubType() {
		return fringeSubType;
	}
	public void setFringeSubType(String fringeSubType) {
		this.fringeSubType = fringeSubType;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public String getCalculatedBy() {
		return calculatedBy;
	}
	public void setCalculatedBy(String calculatedBy) {
		this.calculatedBy = calculatedBy;
	}
	public String getMultiplierCode() {
		return multiplierCode;
	}
	public void setMultiplierCode(String multiplierCode) {
		this.multiplierCode = multiplierCode;
	}
	public String getMultiplierAmount() {
		return multiplierAmount;
	}
	public void setMultiplierAmount(String multiplierAmount) {
		this.multiplierAmount = multiplierAmount;
	}
	public String getRoundingCode() {
		return roundingCode;
	}
	public void setRoundingCode(String roundingCode) {
		this.roundingCode = roundingCode;
	}
	public String getMinimumUnits() {
		return minimumUnits;
	}
	public void setMinimumUnits(String minimumUnits) {
		this.minimumUnits = minimumUnits;
	}
	public String getMaximumUnits() {
		return maximumUnits;
	}
	public void setMaximumUnits(String maximumUnits) {
		this.maximumUnits = maximumUnits;
	}
	public String getMaximumUnitsDaily() {
		return maximumUnitsDaily;
	}
	public void setMaximumUnitsDaily(String maximumUnitsDaily) {
		this.maximumUnitsDaily = maximumUnitsDaily;
	}
	public String getCapDaily() {
		return capDaily;
	}
	public void setCapDaily(String capDaily) {
		this.capDaily = capDaily;
	}
	public String getCapEpisode() {
		return capEpisode;
	}
	public void setCapEpisode(String capEpisode) {
		this.capEpisode = capEpisode;
	}
	public String getCapProject() {
		return capProject;
	}
	public void setCapProject(String capProject) {
		this.capProject = capProject;
	}
	public String getCapAnnual() {
		return capAnnual;
	}
	public void setCapAnnual(String capAnnual) {
		this.capAnnual = capAnnual;
	}
	public String getCapAnnualPerClient() {
		return capAnnualPerClient;
	}
	public void setCapAnnualPerClient(String capAnnualPerClient) {
		this.capAnnualPerClient = capAnnualPerClient;
	}
	public String getSortOrder() {
		return sortOrder;
	}
	public void setSortOrder(String sortOrder) {
		this.sortOrder = sortOrder;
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
	public String getPayToEmployee() {
		return payToEmployee;
	}
	public void setPayToEmployee(String payToEmployee) {
		this.payToEmployee = payToEmployee;
	}
	public String getBillToClient() {
		return billToClient;
	}
	public void setBillToClient(String billToClient) {
		this.billToClient = billToClient;
	}
	public String getPayTypeCode() {
		return payTypeCode;
	}
	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}
	public String getPayTypeFringeAmount() {
		return payTypeFringeAmount;
	}
	public void setPayTypeFringeAmount(String payTypeFringeAmount) {
		this.payTypeFringeAmount = payTypeFringeAmount;
	}
	public String getIncludeHoliday() {
		return includeHoliday;
	}
	public void setIncludeHoliday(String includeHoliday) {
		this.includeHoliday = includeHoliday;
	}
	public String getIncludeVacation() {
		return includeVacation;
	}
	public void setIncludeVacation(String includeVacation) {
		this.includeVacation = includeVacation;
	}
	public String getIncludeExpenses() {
		return includeExpenses;
	}
	public void setIncludeExpenses(String includeExpenses) {
		this.includeExpenses = includeExpenses;
	}
	public String getIsHoliday() {
		return isHoliday;
	}
	public void setIsHoliday(String isHoliday) {
		this.isHoliday = isHoliday;
	}
	public String getIsVacation() {
		return isVacation;
	}
	public void setIsVacation(String isVacation) {
		this.isVacation = isVacation;
	}
	public long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}
	public String getCalculationError() {
		return calculationError;
	}
	public void setCalculationError(String calculationError) {
		this.calculationError = calculationError;
	}
	public String getTotalGross() {
		return totalGross;
	}
	public void setTotalGross(String totalGross) {
		this.totalGross = totalGross;
	}
	public int getTimecardHeaderUpdateCount() {
		return timecardHeaderUpdateCount;
	}
	public void setTimecardHeaderUpdateCount(int timecardHeaderUpdateCount) {
		this.timecardHeaderUpdateCount = timecardHeaderUpdateCount;
	}
	public String getTimecardType() {
		return timecardType;
	}
	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}
	public String getAllowPartialWorkWeek() {
		return allowPartialWorkWeek;
	}
	public void setAllowPartialWorkWeek(String allowPartialWorkWeek) {
		this.allowPartialWorkWeek = allowPartialWorkWeek;
	}
	public String getPreviousTimecardType() {
		return previousTimecardType;
	}
	public void setPreviousTimecardType(String previousTimecardType) {
		this.previousTimecardType = previousTimecardType;
	}
	public String getTimecardDayId() {
		return timecardDayId;
	}
	public void setTimecardDayId(String timecardDayId) {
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
	public int getGuaranteeDays() {
		return guaranteeDays;
	}
	public void setGuaranteeDays(int guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}
	public int getWorkDayNum() {
		return workDayNum;
	}
	public void setWorkDayNum(int workDayNum) {
		this.workDayNum = workDayNum;
	}
	public String getFringePayTypeCode() {
		return fringePayTypeCode;
	}
	public void setFringePayTypeCode(String fringePayTypeCode) {
		this.fringePayTypeCode = fringePayTypeCode;
	}
	public String getRateUnits() {
		return rateUnits;
	}
	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}
	public String getMultiplier() {
		return multiplier;
	}
	public void setMultiplier(String multiplier) {
		this.multiplier = multiplier;
	}
	public String getPayRate() {
		return payRate;
	}
	public void setPayRate(String payRate) {
		this.payRate = payRate;
	}
	public String getHourlyPayRate() {
		return hourlyPayRate;
	}
	public void setHourlyPayRate(String hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}
	public String getHourlyOTRate() {
		return hourlyOTRate;
	}
	public void setHourlyOTRate(String hourlyOTRate) {
		this.hourlyOTRate = hourlyOTRate;
	}
	public String getHourlyScaleRate() {
		return hourlyScaleRate;
	}
	public void setHourlyScaleRate(String hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}
	public String getPayUnits() {
		return payUnits;
	}
	public void setPayUnits(String payUnits) {
		this.payUnits = payUnits;
	}
	public String getGuaranteeHours() {
		return guaranteeHours;
	}
	public void setGuaranteeHours(String guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}
	public String getActualWorkHours() {
		return actualWorkHours;
	}
	public void setActualWorkHours(String actualWorkHours) {
		this.actualWorkHours = actualWorkHours;
	}
	public String getPaidWorkHours() {
		return paidWorkHours;
	}
	public void setPaidWorkHours(String paidWorkHours) {
		this.paidWorkHours = paidWorkHours;
	}
	public String getPensionHours() {
		return pensionHours;
	}
	public void setPensionHours(String pensionHours) {
		this.pensionHours = pensionHours;
	}
	public String getFringeableAmount() {
		return fringeableAmount;
	}
	public void setFringeableAmount(String fringeableAmount) {
		this.fringeableAmount = fringeableAmount;
	}
	public String getNonFringeableAmount() {
		return nonFringeableAmount;
	}
	public void setNonFringeableAmount(String nonFringeableAmount) {
		this.nonFringeableAmount = nonFringeableAmount;
	}
	public String getHolidayAmt() {
		return holidayAmt;
	}
	public void setHolidayAmt(String holidayAmt) {
		this.holidayAmt = holidayAmt;
	}
	public String getVacationAmt() {
		return vacationAmt;
	}
	public void setVacationAmt(String vacationAmt) {
		this.vacationAmt = vacationAmt;
	}
	public String getHolidayRate() {
		return holidayRate;
	}
	public void setHolidayRate(String holidayRate) {
		this.holidayRate = holidayRate;
	}
	public String getVacationRate() {
		return vacationRate;
	}
	public void setVacationRate(String vacationRate) {
		this.vacationRate = vacationRate;
	}
	public String getIsExpired() {
		return isExpired;
	}
	public void setIsExpired(String isExpired) {
		this.isExpired = isExpired;
	}
	public int getIsMultiDayError() {
		return isMultiDayError;
	}
	public void setIsMultiDayError(int isMultiDayError) {
		this.isMultiDayError = isMultiDayError;
	}
	public int getIncludeNP() {
		return includeNP;
	}
	public void setIncludeNP(int includeNP) {
		this.includeNP = includeNP;
	}
	public String getNpAmount() {
		return npAmount;
	}
	public void setNpAmount(String npAmount) {
		this.npAmount = npAmount;
	}
	public int getCurrentDayFringe() {
		return currentDayFringe;
	}
	public void setCurrentDayFringe(int currentDayFringe) {
		this.currentDayFringe = currentDayFringe;
	}
	public int getFringeDayLine() {
		return fringeDayLine;
	}
	public void setFringeDayLine(int fringeDayLine) {
		this.fringeDayLine = fringeDayLine;
	}
	public String getFringeDayDescription() {
		return fringeDayDescription;
	}
	public void setFringeDayDescription(String fringeDayDescription) {
		this.fringeDayDescription = fringeDayDescription;
	}
	public BigDecimal getFringeDayAmount() {
		return fringeDayAmount;
	}
	public void setFringeDayAmount(BigDecimal fringeDayAmount) {
		this.fringeDayAmount = fringeDayAmount;
	}
	public int getCurrentEpisode() {
		return currentEpisode;
	}
	public void setCurrentEpisode(int currentEpisode) {
		this.currentEpisode = currentEpisode;
	}
	public int getCurrentEpisodeFringe() {
		return currentEpisodeFringe;
	}
	public void setCurrentEpisodeFringe(int currentEpisodeFringe) {
		this.currentEpisodeFringe = currentEpisodeFringe;
	}
	public String getFringeEpisodes() {
		return fringeEpisodes;
	}
	public void setFringeEpisodes(String fringeEpisodes) {
		this.fringeEpisodes = fringeEpisodes;
	}
	public int getFringeEpisodeLine() {
		return fringeEpisodeLine;
	}
	public void setFringeEpisodeLine(int fringeEpisodeLine) {
		this.fringeEpisodeLine = fringeEpisodeLine;
	}
	public String getFringeEpisodeDescription() {
		return fringeEpisodeDescription;
	}
	public void setFringeEpisodeDescription(String fringeEpisodeDescription) {
		this.fringeEpisodeDescription = fringeEpisodeDescription;
	}
	public BigDecimal getFringeEpisodeAmount() {
		return fringeEpisodeAmount;
	}
	public void setFringeEpisodeAmount(BigDecimal fringeEpisodeAmount) {
		this.fringeEpisodeAmount = fringeEpisodeAmount;
	}
	public int getCurrentProjectFringe() {
		return currentProjectFringe;
	}
	public void setCurrentProjectFringe(int currentProjectFringe) {
		this.currentProjectFringe = currentProjectFringe;
	}
	public int getFringeProjectLine() {
		return fringeProjectLine;
	}
	public void setFringeProjectLine(int fringeProjectLine) {
		this.fringeProjectLine = fringeProjectLine;
	}
	public String getFringeProjectDescription() {
		return fringeProjectDescription;
	}
	public void setFringeProjectDescription(String fringeProjectDescription) {
		this.fringeProjectDescription = fringeProjectDescription;
	}
	public BigDecimal getFringeProjectAmount() {
		return fringeProjectAmount;
	}
	public void setFringeProjectAmount(BigDecimal fringeProjectAmount) {
		this.fringeProjectAmount = fringeProjectAmount;
	}
	public int getCurrentAnnualFringe() {
		return currentAnnualFringe;
	}
	public void setCurrentAnnualFringe(int currentAnnualFringe) {
		this.currentAnnualFringe = currentAnnualFringe;
	}
	public int getFringeAnnualLine() {
		return fringeAnnualLine;
	}
	public void setFringeAnnualLine(int fringeAnnualLine) {
		this.fringeAnnualLine = fringeAnnualLine;
	}
	public String getFringeAnnualDescription() {
		return fringeAnnualDescription;
	}
	public void setFringeAnnualDescription(String fringeAnnualDescription) {
		this.fringeAnnualDescription = fringeAnnualDescription;
	}
	public BigDecimal getFringeAnnualAmount() {
		return fringeAnnualAmount;
	}
	public void setFringeAnnualAmount(BigDecimal fringeAnnualAmount) {
		this.fringeAnnualAmount = fringeAnnualAmount;
	}
	public int getCurrentAnnualPerClientFringe() {
		return currentAnnualPerClientFringe;
	}
	public void setCurrentAnnualPerClientFringe(int currentAnnualPerClientFringe) {
		this.currentAnnualPerClientFringe = currentAnnualPerClientFringe;
	}
	public int getFringeAnnualPerClientLine() {
		return fringeAnnualPerClientLine;
	}
	public void setFringeAnnualPerClientLine(int fringeAnnualPerClientLine) {
		this.fringeAnnualPerClientLine = fringeAnnualPerClientLine;
	}
	public String getFringeAnnualPerClientDescription() {
		return fringeAnnualPerClientDescription;
	}
	public void setFringeAnnualPerClientDescription(
			String fringeAnnualPerClientDescription) {
		this.fringeAnnualPerClientDescription = fringeAnnualPerClientDescription;
	}
	public BigDecimal getFringeAnnualPerClientAmount() {
		return fringeAnnualPerClientAmount;
	}
	public void setFringeAnnualPerClientAmount(
			BigDecimal fringeAnnualPerClientAmount) {
		this.fringeAnnualPerClientAmount = fringeAnnualPerClientAmount;
	}
	public String getClientCalcFringes() {
		return clientCalcFringes;
	}
	public void setClientCalcFringes(String clientCalcFringes) {
		this.clientCalcFringes = clientCalcFringes;
	}
	public String getContractCalcFringes() {
		return contractCalcFringes;
	}
	public void setContractCalcFringes(String contractCalcFringes) {
		this.contractCalcFringes = contractCalcFringes;
	}
	public String getFringeDate() {
		return fringeDate;
	}
	public void setFringeDate(String fringeDate) {
		this.fringeDate = fringeDate;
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
	
		
}
