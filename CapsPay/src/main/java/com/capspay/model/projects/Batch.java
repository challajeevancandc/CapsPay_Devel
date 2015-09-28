package com.capspay.model.projects;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "pa_batch")
public class Batch implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idBatch")
	private Long batchId;

	@Column(name = "idProject")
	private Long projectId;
	
	@Column(name = "idOffice")
	private Long officeId;
	
	@Column(name = "idOffice_Invoice")
	private Long officeInvoiceId;
	
	@Column(name = "idLocation")
	private Long locationId;
	
	@Column(name = "idProject_location")
	private Long projectLocationId;
	
	@Column(name = "idclient_prod_job_num")
	private Long clientProdJobNumId;
	
	@Column(name = "idInvoice")
	private Long invoiceId;
	
	@Column(name = "idInvoice_group")
	private Long invoiceGroupId;

	@Column(name = "signatory_number")
	private String signatoryNumber;
	
	@Column(name = "signatory_account")
	private String signatoryAccount;
	
	@Column(name = "Batch_Type")
	private String batchType;
	
	@Column(name = "Batch_Description")
	private String batchDescription;
	
	@Column(name = "Batch_Status")
	private String batchStatus;
	
	@Column(name = "pre_consol_status")
	private String preConsolStatus;

	@Column(name = "Pay_Date")
	private Date payDate;

	@Column(name = "due_date")
	private Date dueDate;

	@Column(name = "Work_Start_Date")
	private Date workStartDate;
	
	@Column(name = "use_french_hours")
	private Integer useFrenchHours;
	
	@Column(name = "allow_walking_meals")
	private Integer allowWalkingMeals;
	
	@Column(name = "waive_MP")
	private Integer waiveMp;
	
	@Column(name = "ignore_premium_OT")
	private Integer ignorePremiumOt;
	
	@Column(name = "allow_premium_OT")
	private Integer payPremiumOt;
	
	@Column(name = "travel_at_OT_prem_rate")
	private Integer travelAtOtPremRate;
	
	@Column(name = "ignore_producers_week")
	private Integer ignoreProducersWeek;

	@Column(name = "am_transaction_num")
	private String amTransactionNum;
	
	@Column(name = "french_hours_day_1")
	private Date frenchHoursDay1;

	@Column(name = "french_hours_day_2")
	private Date frenchHoursDay2;

	@Column(name = "french_hours_day_3")
	private Date frenchHoursDay3;

	@Column(name = "french_hours_day_4")
	private Date frenchHoursDay4;

	@Column(name = "french_hours_day_5")
	private Date frenchHoursDay5;

	@Column(name = "french_hours_day_6")
	private Date frenchHoursDay6;

	@Column(name = "french_hours_day_7")
	private Date frenchHoursDay7;

	@Column(name = "project_special_rule")
	private String projectSpecialRule;

	@Column(name = "suppress_reg_pay")
	private Integer suppressRegPay;

	@Column(name = "default_work_zone")
	private String workZone;

	@Column(name = "default_on_prod")
	private Integer defaultOnProd;

	@Column(name = "process_status")
	private String processStatus;

	@Column(name = "checkMemo")
	private String checkMemo;

	@Column(name = "checkPayPeriodOverride")
	private String checkPayPeriodOverride;

	@Column(name = "isInternalUse")
	private Integer isInternalUse;

	@Column(name = "isRxdFromClient")
	private Integer isRxdFromClient;

	@Column(name = "is_etc_batch")
	private Integer isEtcBatch;

	@Column(name = "is_reviewed")
	private Integer isReviewed;

	@Column(name = "is_cfwt_exempt")
	private Integer isCfwtExempt;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public Long getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Long officeId) {
		this.officeId = officeId;
	}

	public Long getOfficeInvoiceId() {
		return officeInvoiceId;
	}

	public void setOfficeInvoiceId(Long officeInvoiceId) {
		this.officeInvoiceId = officeInvoiceId;
	}

	public Long getLocationId() {
		return locationId;
	}

	public void setLocationId(Long locationId) {
		this.locationId = locationId;
	}

	public Long getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Long projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public Long getClientProdJobNumId() {
		return clientProdJobNumId;
	}

	public void setClientProdJobNumId(Long clientProdJobNumId) {
		this.clientProdJobNumId = clientProdJobNumId;
	}

	public Long getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Long invoiceId) {
		this.invoiceId = invoiceId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
	
}
