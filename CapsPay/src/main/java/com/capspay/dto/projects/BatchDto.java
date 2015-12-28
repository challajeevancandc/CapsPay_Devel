package com.capspay.dto.projects;

import java.io.Serializable;
import java.util.Date;

/**
 * Batch dto
 * @author kshahu
 *
 */

public class BatchDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long batchId;
	private Integer projectId;
	private Integer officeId;
	private Integer officeInvoiceId;
	private Integer locationId;
	private Integer projectLocationId;
	private Integer clientProdJobNumId;
	private Integer invoiceId;
	private Integer invoiceGroupId;
	private String signatoryNumber;
	private String signatoryAccount;
	private String batchType;
	private String batchDescription;
	private String batchStatus;
	private String preConsolStatus;
	private Date payDate;
	private Date dueDate;
	private Date workStartDate;
	private Integer useFrenchHours;
	private Integer allowWalkingMeals;
	private Integer waiveMp;
	private Integer ignorePremiumOt;
	private Integer payPremiumOt;
	private Integer travelAtOtPremRate;
	private Integer ignoreProducersWeek;
	private String amTransactionNum;
	private Date frenchHoursDay1;
	private Date frenchHoursDay2;
	private Date frenchHoursDay3;
	private Date frenchHoursDay4;
	private Date frenchHoursDay5;
	private Date frenchHoursDay6;
	private Date frenchHoursDay7;
	private String projectSpecialRule;
	private Integer suppressRegPay;
	private String workZone;
	private Integer defaultOnProd;
	private String processStatus;
	private String checkMemo;
	private String checkPayPeriodOverride;
	private Integer isInternalUse;
	private Integer isRxdFromClient;
	private Integer isEtcBatch;
	private Integer isReviewed;
	private Integer isCfwtExempt;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;
	private Integer projectSpecialRuleId;
	
	private BatchDefaultsDto batchDefaultsDto;

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public Integer getOfficeInvoiceId() {
		return officeInvoiceId;
	}

	public void setOfficeInvoiceId(Integer officeInvoiceId) {
		this.officeInvoiceId = officeInvoiceId;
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

	public Integer getClientProdJobNumId() {
		return clientProdJobNumId;
	}

	public void setClientProdJobNumId(Integer clientProdJobNumId) {
		this.clientProdJobNumId = clientProdJobNumId;
	}

	public Integer getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Integer invoiceId) {
		this.invoiceId = invoiceId;
	}

	public Integer getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Integer invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getSignatoryNumber() {
		return signatoryNumber;
	}

	public void setSignatoryNumber(String signatoryNumber) {
		this.signatoryNumber = signatoryNumber;
	}

	public String getSignatoryAccount() {
		return signatoryAccount;
	}

	public void setSignatoryAccount(String signatoryAccount) {
		this.signatoryAccount = signatoryAccount;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public String getBatchDescription() {
		return batchDescription;
	}

	public void setBatchDescription(String batchDescription) {
		this.batchDescription = batchDescription;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getPreConsolStatus() {
		return preConsolStatus;
	}

	public void setPreConsolStatus(String preConsolStatus) {
		this.preConsolStatus = preConsolStatus;
	}

	public Date getPayDate() {
		return payDate;
	}

	public void setPayDate(Date payDate) {
		this.payDate = payDate;
	}

	public Date getDueDate() {
		return dueDate;
	}

	public void setDueDate(Date dueDate) {
		this.dueDate = dueDate;
	}

	public Date getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(Date workStartDate) {
		this.workStartDate = workStartDate;
	}

	public Integer getUseFrenchHours() {
		return useFrenchHours;
	}

	public void setUseFrenchHours(Integer useFrenchHours) {
		this.useFrenchHours = useFrenchHours;
	}

	public Integer getAllowWalkingMeals() {
		return allowWalkingMeals;
	}

	public void setAllowWalkingMeals(Integer allowWalkingMeals) {
		this.allowWalkingMeals = allowWalkingMeals;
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

	public Integer getPayPremiumOt() {
		return payPremiumOt;
	}

	public void setPayPremiumOt(Integer payPremiumOt) {
		this.payPremiumOt = payPremiumOt;
	}

	public Integer getTravelAtOtPremRate() {
		return travelAtOtPremRate;
	}

	public void setTravelAtOtPremRate(Integer travelAtOtPremRate) {
		this.travelAtOtPremRate = travelAtOtPremRate;
	}

	public Integer getIgnoreProducersWeek() {
		return ignoreProducersWeek;
	}

	public void setIgnoreProducersWeek(Integer ignoreProducersWeek) {
		this.ignoreProducersWeek = ignoreProducersWeek;
	}

	public String getAmTransactionNum() {
		return amTransactionNum;
	}

	public void setAmTransactionNum(String amTransactionNum) {
		this.amTransactionNum = amTransactionNum;
	}

	public Date getFrenchHoursDay1() {
		return frenchHoursDay1;
	}

	public void setFrenchHoursDay1(Date frenchHoursDay1) {
		this.frenchHoursDay1 = frenchHoursDay1;
	}

	public Date getFrenchHoursDay2() {
		return frenchHoursDay2;
	}

	public void setFrenchHoursDay2(Date frenchHoursDay2) {
		this.frenchHoursDay2 = frenchHoursDay2;
	}

	public Date getFrenchHoursDay3() {
		return frenchHoursDay3;
	}

	public void setFrenchHoursDay3(Date frenchHoursDay3) {
		this.frenchHoursDay3 = frenchHoursDay3;
	}

	public Date getFrenchHoursDay4() {
		return frenchHoursDay4;
	}

	public void setFrenchHoursDay4(Date frenchHoursDay4) {
		this.frenchHoursDay4 = frenchHoursDay4;
	}

	public Date getFrenchHoursDay5() {
		return frenchHoursDay5;
	}

	public void setFrenchHoursDay5(Date frenchHoursDay5) {
		this.frenchHoursDay5 = frenchHoursDay5;
	}

	public Date getFrenchHoursDay6() {
		return frenchHoursDay6;
	}

	public void setFrenchHoursDay6(Date frenchHoursDay6) {
		this.frenchHoursDay6 = frenchHoursDay6;
	}

	public Date getFrenchHoursDay7() {
		return frenchHoursDay7;
	}

	public void setFrenchHoursDay7(Date frenchHoursDay7) {
		this.frenchHoursDay7 = frenchHoursDay7;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public Integer getSuppressRegPay() {
		return suppressRegPay;
	}

	public void setSuppressRegPay(Integer suppressRegPay) {
		this.suppressRegPay = suppressRegPay;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public Integer getDefaultOnProd() {
		return defaultOnProd;
	}

	public void setDefaultOnProd(Integer defaultOnProd) {
		this.defaultOnProd = defaultOnProd;
	}

	public String getProcessStatus() {
		return processStatus;
	}

	public void setProcessStatus(String processStatus) {
		this.processStatus = processStatus;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
	}

	public String getCheckPayPeriodOverride() {
		return checkPayPeriodOverride;
	}

	public void setCheckPayPeriodOverride(String checkPayPeriodOverride) {
		this.checkPayPeriodOverride = checkPayPeriodOverride;
	}

	public Integer getIsInternalUse() {
		return isInternalUse;
	}

	public void setIsInternalUse(Integer isInternalUse) {
		this.isInternalUse = isInternalUse;
	}

	public Integer getIsRxdFromClient() {
		return isRxdFromClient;
	}

	public void setIsRxdFromClient(Integer isRxdFromClient) {
		this.isRxdFromClient = isRxdFromClient;
	}

	public Integer getIsEtcBatch() {
		return isEtcBatch;
	}

	public void setIsEtcBatch(Integer isEtcBatch) {
		this.isEtcBatch = isEtcBatch;
	}

	public Integer getIsReviewed() {
		return isReviewed;
	}

	public void setIsReviewed(Integer isReviewed) {
		this.isReviewed = isReviewed;
	}

	public Integer getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(Integer isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public BatchDefaultsDto getBatchDefaultsDto() {
		return batchDefaultsDto;
	}

	public void setBatchDefaultsDto(BatchDefaultsDto batchDefaultsDto) {
		this.batchDefaultsDto = batchDefaultsDto;
	}

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
	}

}
