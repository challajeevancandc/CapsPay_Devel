package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientsDto implements Serializable {

	private static final long serialVersionUID = -2803278282604964047L;

	private Long id;
	private String clientName;
	private String clientType;
	private Integer idTrackingKeySet;
	private String wcompTypeCode;
	private String amDept;
	private String userIdPrefix;
	private String timeCardSOW;
	private String producersWeekSow;
	private String clientCoordinatorEmail;
	private Long capsCoordinatorEmail1; // capsCoordinatorEmail
	private Long capsCoordinatorEmail2;
	private String amCustomerNum;
	private Integer waiveMp;
	private Integer ignorePremiumOt;
	private Integer inclGoldHrsInWeeklyGty;

	private Integer calcFringes;
	private Integer calcTaxes;
	private Integer useCostcodeMapping;
	private Integer allowClientUse;
	private String projectSpecialRule;
	private Integer hideGrossFromProjectUser;
	private Date startOfProducersWeek;
	private Date startOfWorkPeriod;
	private Integer unlockCommOccPayRates;
	private Integer isAutoTimecardRefresh;
	private Integer isEmployeePunches;
	private Integer isForceSuiOnRes;
	private Integer isForceWcOnRes;
	private Integer isForceNoFringeCalc;
	private Integer isNoBillingCutoffs;
	private Integer isNoBillFutaCr;
	private Integer isSendCheckToClient;
	private String checkStubDetail;
	private String creditTerms;
	private String creditLimit;
	private Long ideor;
	private Long idclientParent;

	private Integer isUseShowMaint;
	private Integer isCalcFlatPercent;
	private Integer isActive;
	private Long idreportGroup;
	private Long iddiskFormat;
	private Long idcostGroup;
	private Long idproductLine;
	private Long idwcGroup;

	private String homeVenue;
	private String externalClientId;
	private Integer externalClientIdLen;
	private Long idClientBillingPool;

	private Date createDate;

	private Integer wageBasePerClient;
	private String feinNumber;
	private Integer isSickTimeAccrual;

	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public Integer getIdTrackingKeySet() {
		return idTrackingKeySet;
	}

	public void setIdTrackingKeySet(Integer idTrackingKeySet) {
		this.idTrackingKeySet = idTrackingKeySet;
	}

	public String getWcompTypeCode() {
		return wcompTypeCode;
	}

	public void setWcompTypeCode(String wcompTypeCode) {
		this.wcompTypeCode = wcompTypeCode;
	}

	public String getAmDept() {
		return amDept;
	}

	public void setAmDept(String amDept) {
		this.amDept = amDept;
	}

	public String getUserIdPrefix() {
		return userIdPrefix;
	}

	public void setUserIdPrefix(String userIdPrefix) {
		this.userIdPrefix = userIdPrefix;
	}

	public String getTimeCardSOW() {
		return timeCardSOW;
	}

	public void setTimeCardSOW(String timeCardSOW) {
		this.timeCardSOW = timeCardSOW;
	}

	public String getProducersWeekSow() {
		return producersWeekSow;
	}

	public void setProducersWeekSow(String producersWeekSow) {
		this.producersWeekSow = producersWeekSow;
	}

	public String getClientCoordinatorEmail() {
		return clientCoordinatorEmail;
	}

	public void setClientCoordinatorEmail(String clientCoordinatorEmail) {
		this.clientCoordinatorEmail = clientCoordinatorEmail;
	}

	public Long getCapsCoordinatorEmail1() {
		return capsCoordinatorEmail1;
	}

	public void setCapsCoordinatorEmail1(Long capsCoordinatorEmail1) {
		this.capsCoordinatorEmail1 = capsCoordinatorEmail1;
	}

	public Long getCapsCoordinatorEmail2() {
		return capsCoordinatorEmail2;
	}

	public void setCapsCoordinatorEmail2(Long capsCoordinatorEmail2) {
		this.capsCoordinatorEmail2 = capsCoordinatorEmail2;
	}

	public String getAmCustomerNum() {
		return amCustomerNum;
	}

	public void setAmCustomerNum(String amCustomerNum) {
		this.amCustomerNum = amCustomerNum;
	}

	public Integer getWaiveMp() {
		return waiveMp;
	}

	public void setWaiveMp(Integer waiveMp) {
		this.waiveMp = waiveMp;
	}

	public Integer getIgnorePremiumOt() {
		return ignorePremiumOt;
	}

	public void setIgnorePremiumOt(Integer ignorePremiumOt) {
		this.ignorePremiumOt = ignorePremiumOt;
	}

	public Integer getInclGoldHrsInWeeklyGty() {
		return inclGoldHrsInWeeklyGty;
	}

	public void setInclGoldHrsInWeeklyGty(Integer inclGoldHrsInWeeklyGty) {
		this.inclGoldHrsInWeeklyGty = inclGoldHrsInWeeklyGty;
	}

	public Integer getCalcFringes() {
		return calcFringes;
	}

	public void setCalcFringes(Integer calcFringes) {
		this.calcFringes = calcFringes;
	}

	public Integer getCalcTaxes() {
		return calcTaxes;
	}

	public void setCalcTaxes(Integer calcTaxes) {
		this.calcTaxes = calcTaxes;
	}

	public Integer getUseCostcodeMapping() {
		return useCostcodeMapping;
	}

	public void setUseCostcodeMapping(Integer useCostcodeMapping) {
		this.useCostcodeMapping = useCostcodeMapping;
	}

	public Integer getAllowClientUse() {
		return allowClientUse;
	}

	public void setAllowClientUse(Integer allowClientUse) {
		this.allowClientUse = allowClientUse;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public Integer getHideGrossFromProjectUser() {
		return hideGrossFromProjectUser;
	}

	public void setHideGrossFromProjectUser(Integer hideGrossFromProjectUser) {
		this.hideGrossFromProjectUser = hideGrossFromProjectUser;
	}

	public Date getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(Date startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public Date getStartOfWorkPeriod() {
		return startOfWorkPeriod;
	}

	public void setStartOfWorkPeriod(Date startOfWorkPeriod) {
		this.startOfWorkPeriod = startOfWorkPeriod;
	}

	public Integer getUnlockCommOccPayRates() {
		return unlockCommOccPayRates;
	}

	public void setUnlockCommOccPayRates(Integer unlockCommOccPayRates) {
		this.unlockCommOccPayRates = unlockCommOccPayRates;
	}

	public Integer getIsAutoTimecardRefresh() {
		return isAutoTimecardRefresh;
	}

	public void setIsAutoTimecardRefresh(Integer isAutoTimecardRefresh) {
		this.isAutoTimecardRefresh = isAutoTimecardRefresh;
	}

	public Integer getIsEmployeePunches() {
		return isEmployeePunches;
	}

	public void setIsEmployeePunches(Integer isEmployeePunches) {
		this.isEmployeePunches = isEmployeePunches;
	}

	public Integer getIsForceSuiOnRes() {
		return isForceSuiOnRes;
	}

	public void setIsForceSuiOnRes(Integer isForceSuiOnRes) {
		this.isForceSuiOnRes = isForceSuiOnRes;
	}

	public Integer getIsForceWcOnRes() {
		return isForceWcOnRes;
	}

	public void setIsForceWcOnRes(Integer isForceWcOnRes) {
		this.isForceWcOnRes = isForceWcOnRes;
	}

	public Integer getIsForceNoFringeCalc() {
		return isForceNoFringeCalc;
	}

	public void setIsForceNoFringeCalc(Integer isForceNoFringeCalc) {
		this.isForceNoFringeCalc = isForceNoFringeCalc;
	}

	public Integer getIsNoBillingCutoffs() {
		return isNoBillingCutoffs;
	}

	public void setIsNoBillingCutoffs(Integer isNoBillingCutoffs) {
		this.isNoBillingCutoffs = isNoBillingCutoffs;
	}

	public Integer getIsNoBillFutaCr() {
		return isNoBillFutaCr;
	}

	public void setIsNoBillFutaCr(Integer isNoBillFutaCr) {
		this.isNoBillFutaCr = isNoBillFutaCr;
	}

	public Integer getIsSendCheckToClient() {
		return isSendCheckToClient;
	}

	public void setIsSendCheckToClient(Integer isSendCheckToClient) {
		this.isSendCheckToClient = isSendCheckToClient;
	}

	public String getCheckStubDetail() {
		return checkStubDetail;
	}

	public void setCheckStubDetail(String checkStubDetail) {
		this.checkStubDetail = checkStubDetail;
	}

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public String getCreditLimit() {
		return creditLimit;
	}

	public void setCreditLimit(String creditLimit) {
		this.creditLimit = creditLimit;
	}

	public Long getIdeor() {
		return ideor;
	}

	public void setIdeor(Long ideor) {
		this.ideor = ideor;
	}

	public Long getIdclientParent() {
		return idclientParent;
	}

	public void setIdclientParent(Long idclientParent) {
		this.idclientParent = idclientParent;
	}

	public Integer getIsUseShowMaint() {
		return isUseShowMaint;
	}

	public void setIsUseShowMaint(Integer isUseShowMaint) {
		this.isUseShowMaint = isUseShowMaint;
	}

	public Integer getIsCalcFlatPercent() {
		return isCalcFlatPercent;
	}

	public void setIsCalcFlatPercent(Integer isCalcFlatPercent) {
		this.isCalcFlatPercent = isCalcFlatPercent;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Long getIdreportGroup() {
		return idreportGroup;
	}

	public void setIdreportGroup(Long idreportGroup) {
		this.idreportGroup = idreportGroup;
	}

	public Long getIddiskFormat() {
		return iddiskFormat;
	}

	public void setIddiskFormat(Long iddiskFormat) {
		this.iddiskFormat = iddiskFormat;
	}

	public Long getIdcostGroup() {
		return idcostGroup;
	}

	public void setIdcostGroup(Long idcostGroup) {
		this.idcostGroup = idcostGroup;
	}

	public Long getIdproductLine() {
		return idproductLine;
	}

	public void setIdproductLine(Long idproductLine) {
		this.idproductLine = idproductLine;
	}

	public Long getIdwcGroup() {
		return idwcGroup;
	}

	public void setIdwcGroup(Long idwcGroup) {
		this.idwcGroup = idwcGroup;
	}

	public String getHomeVenue() {
		return homeVenue;
	}

	public void setHomeVenue(String homeVenue) {
		this.homeVenue = homeVenue;
	}

	public String getExternalClientId() {
		return externalClientId;
	}

	public void setExternalClientId(String externalClientId) {
		this.externalClientId = externalClientId;
	}

	public Integer getExternalClientIdLen() {
		return externalClientIdLen;
	}

	public void setExternalClientIdLen(Integer externalClientIdLen) {
		this.externalClientIdLen = externalClientIdLen;
	}

	public Long getIdClientBillingPool() {
		return idClientBillingPool;
	}

	public void setIdClientBillingPool(Long idClientBillingPool) {
		this.idClientBillingPool = idClientBillingPool;
	}

	public Date getCreateDate() {
		return createDate;
	}

	public void setCreateDate(Date createDate) {
		this.createDate = createDate;
	}

	public Integer getWageBasePerClient() {
		return wageBasePerClient;
	}

	public void setWageBasePerClient(Integer wageBasePerClient) {
		this.wageBasePerClient = wageBasePerClient;
	}

	public String getFeinNumber() {
		return feinNumber;
	}

	public void setFeinNumber(String feinNumber) {
		this.feinNumber = feinNumber;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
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

}
