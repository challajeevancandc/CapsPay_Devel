package com.capspay.dto.timecard;

import java.io.Serializable;
import java.util.List;


public class CrewTimecardDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private Long timecardHeaderId;
	
	private Integer isUseFrenchHours;
	
	private String frenchHoursDay1;
	
	private String frenchHoursDay2;
	
	private String frenchHoursDay3;
	
	private String frenchHoursDay4;

	private String frenchHoursDay5;
	
	private String frenchHoursDay6;
	
	private String frenchHoursDay7;
	
	private Integer isAllowWalkingMeals;
	
	private Integer isSuppressRegPay;
	
	private String defaultWorkZone;
	
	private Integer isTravelAtOTPremRate;
	
	private Integer isDefaultOnProd;
	
	private Integer isWaiveMp;
	
	private Integer isIgnorePremiumOT;
	
	private Integer isAllowPremiumOT;
	
	private String workStartDate;
	
	private String startOfWeek ;
	
	private String batchStatus ;
	
	private String dueDate;
	
	private String startOfProducersWeek;
	
	private Integer projectId;
	
	private String projectName;
	
	private String projectCategory;
	
	private String projectSpecialRule;
	
	private String amDepartment;
	
	private String budget;
	
	private Integer clientId;
	
	private Integer isOptionToWaiveMp;
	
	private Integer isForceToZeroScale;
	
	private Integer isClientFringesCalculated;
	
	private Integer isClientTaxCalculated;
	
	private Integer isUnlockCommOccPayRates;
	
	private String timecardSOW;
		
	private Integer useCostcodeMapping;
	
	private Integer payPremiumOtType;
	
	private Integer isAutoTimecardRefresh;
	
	private Integer locationId;
	
	private Integer projectLocationId;
	
	private String workLocation;
	
	private String workState;
	
	private Integer isProducersWeek;
	
	private Integer isEtcBatch;
	
	private Integer isCfwtExempt;
	
	private Integer isSickTimeAccrual;
	
	private List<TimecardDayDto> timecardDayList;
	
	

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getIsUseFrenchHours() {
		return isUseFrenchHours;
	}

	public void setIsUseFrenchHours(Integer isUseFrenchHours) {
		this.isUseFrenchHours = isUseFrenchHours;
	}

	public String getFrenchHoursDay1() {
		return frenchHoursDay1;
	}

	public void setFrenchHoursDay1(String frenchHoursDay1) {
		this.frenchHoursDay1 = frenchHoursDay1;
	}

	public String getFrenchHoursDay2() {
		return frenchHoursDay2;
	}

	public void setFrenchHoursDay2(String frenchHoursDay2) {
		this.frenchHoursDay2 = frenchHoursDay2;
	}

	public String getFrenchHoursDay3() {
		return frenchHoursDay3;
	}

	public void setFrenchHoursDay3(String frenchHoursDay3) {
		this.frenchHoursDay3 = frenchHoursDay3;
	}

	public String getFrenchHoursDay4() {
		return frenchHoursDay4;
	}

	public void setFrenchHoursDay4(String frenchHoursDay4) {
		this.frenchHoursDay4 = frenchHoursDay4;
	}

	public String getFrenchHoursDay5() {
		return frenchHoursDay5;
	}

	public void setFrenchHoursDay5(String frenchHoursDay5) {
		this.frenchHoursDay5 = frenchHoursDay5;
	}

	public String getFrenchHoursDay6() {
		return frenchHoursDay6;
	}

	public void setFrenchHoursDay6(String frenchHoursDay6) {
		this.frenchHoursDay6 = frenchHoursDay6;
	}

	public String getFrenchHoursDay7() {
		return frenchHoursDay7;
	}

	public void setFrenchHoursDay7(String frenchHoursDay7) {
		this.frenchHoursDay7 = frenchHoursDay7;
	}

	public Integer getIsAllowWalkingMeals() {
		return isAllowWalkingMeals;
	}

	public void setIsAllowWalkingMeals(Integer isAllowWalkingMeals) {
		this.isAllowWalkingMeals = isAllowWalkingMeals;
	}

	public Integer getIsSuppressRegPay() {
		return isSuppressRegPay;
	}

	public void setIsSuppressRegPay(Integer isSuppressRegPay) {
		this.isSuppressRegPay = isSuppressRegPay;
	}

	public String getDefaultWorkZone() {
		return defaultWorkZone;
	}

	public void setDefaultWorkZone(String defaultWorkZone) {
		this.defaultWorkZone = defaultWorkZone;
	}

	public Integer getIsTravelAtOTPremRate() {
		return isTravelAtOTPremRate;
	}

	public void setIsTravelAtOTPremRate(Integer isTravelAtOTPremRate) {
		this.isTravelAtOTPremRate = isTravelAtOTPremRate;
	}

	public Integer getIsDefaultOnProd() {
		return isDefaultOnProd;
	}

	public void setIsDefaultOnProd(Integer isDefaultOnProd) {
		this.isDefaultOnProd = isDefaultOnProd;
	}

	public Integer getIsWaiveMp() {
		return isWaiveMp;
	}

	public void setIsWaiveMp(Integer isWaiveMp) {
		this.isWaiveMp = isWaiveMp;
	}

	public Integer getIsIgnorePremiumOT() {
		return isIgnorePremiumOT;
	}

	public void setIsIgnorePremiumOT(Integer isIgnorePremiumOT) {
		this.isIgnorePremiumOT = isIgnorePremiumOT;
	}

	public Integer getIsAllowPremiumOT() {
		return isAllowPremiumOT;
	}

	public void setIsAllowPremiumOT(Integer isAllowPremiumOT) {
		this.isAllowPremiumOT = isAllowPremiumOT;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getDueDate() {
		return dueDate;
	}

	public void setDueDate(String dueDate) {
		this.dueDate = dueDate;
	}

	public String getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(String startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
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

	public String getAmDepartment() {
		return amDepartment;
	}

	public void setAmDepartment(String amDepartment) {
		this.amDepartment = amDepartment;
	}

	public String getBudget() {
		return budget;
	}

	public void setBudget(String budget) {
		this.budget = budget;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getIsOptionToWaiveMp() {
		return isOptionToWaiveMp;
	}

	public void setIsOptionToWaiveMp(Integer isOptionToWaiveMp) {
		this.isOptionToWaiveMp = isOptionToWaiveMp;
	}

	public Integer getIsForceToZeroScale() {
		return isForceToZeroScale;
	}

	public void setIsForceToZeroScale(Integer isForceToZeroScale) {
		this.isForceToZeroScale = isForceToZeroScale;
	}

	public Integer getIsClientFringesCalculated() {
		return isClientFringesCalculated;
	}

	public void setIsClientFringesCalculated(Integer isClientFringesCalculated) {
		this.isClientFringesCalculated = isClientFringesCalculated;
	}

	public Integer getIsClientTaxCalculated() {
		return isClientTaxCalculated;
	}

	public void setIsClientTaxCalculated(Integer isClientTaxCalculated) {
		this.isClientTaxCalculated = isClientTaxCalculated;
	}

	public Integer getIsUnlockCommOccPayRates() {
		return isUnlockCommOccPayRates;
	}

	public void setIsUnlockCommOccPayRates(Integer isUnlockCommOccPayRates) {
		this.isUnlockCommOccPayRates = isUnlockCommOccPayRates;
	}

	public String getTimecardSOW() {
		return timecardSOW;
	}

	public void setTimecardSOW(String timecardSOW) {
		this.timecardSOW = timecardSOW;
	}

	public Integer getUseCostcodeMapping() {
		return useCostcodeMapping;
	}

	public void setUseCostcodeMapping(Integer useCostcodeMapping) {
		this.useCostcodeMapping = useCostcodeMapping;
	}

	public Integer getPayPremiumOtType() {
		return payPremiumOtType;
	}

	public void setPayPremiumOtType(Integer payPremiumOtType) {
		this.payPremiumOtType = payPremiumOtType;
	}

	public Integer getIsAutoTimecardRefresh() {
		return isAutoTimecardRefresh;
	}

	public void setIsAutoTimecardRefresh(Integer isAutoTimecardRefresh) {
		this.isAutoTimecardRefresh = isAutoTimecardRefresh;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public String getWorkLocation() {
		return workLocation;
	}

	public void setWorkLocation(String workLocation) {
		this.workLocation = workLocation;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public Integer getIsProducersWeek() {
		return isProducersWeek;
	}

	public void setIsProducersWeek(Integer isProducersWeek) {
		this.isProducersWeek = isProducersWeek;
	}

	public Integer getIsEtcBatch() {
		return isEtcBatch;
	}

	public void setIsEtcBatch(Integer isEtcBatch) {
		this.isEtcBatch = isEtcBatch;
	}

	public Integer getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(Integer isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public List<TimecardDayDto> getTimecardDayList() {
		return timecardDayList;
	}

	public void setTimecardDayList(List<TimecardDayDto> timecardDayList) {
		this.timecardDayList = timecardDayList;
	}
	
	

}
