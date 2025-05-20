package com.capspay.dto.combo;

import java.io.Serializable;

public class BatchHeaderComboDto implements Serializable {

	private static final long serialVersionUID = 8969082386938297837L;

	private Long batchId;
	private Integer projectId;
	private String batchType;
	private String batchDescription;
	private String batchStatus;
	private Integer clientId;
	private String clientName;
	private Integer eorId;
	private Integer isEtcBatch;
	private Integer isInternalUse;
	private Integer isIgnorePremiumOT;
	private Integer locationId;
	private Integer projectLocationId;
	private Integer isTimecardReview;
	private Integer enableTCReviewLog;
	private Integer enableUploadButton;
	private String arrivalDate;
	private Integer isEnabledForAutomation;
	private Integer isClientOnboardedToStudioPlus;
	private Integer isWhiteListedForVerification;

	private Integer isPaySheetPerTimecard;
	private Integer payrollSourceId;
	private String batchErrors;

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

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getIsEtcBatch() {
		return isEtcBatch;
	}

	public void setIsEtcBatch(Integer isEtcBatch) {
		this.isEtcBatch = isEtcBatch;
	}

	public Integer getIsInternalUse() {
		return isInternalUse;
	}

	public void setIsInternalUse(Integer isInternalUse) {
		this.isInternalUse = isInternalUse;
	}

	public Integer getIsIgnorePremiumOT() {
		return isIgnorePremiumOT;
	}

	public void setIsIgnorePremiumOT(Integer isIgnorePremiumOT) {
		this.isIgnorePremiumOT = isIgnorePremiumOT;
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

	public Integer getIsTimecardReview() {
		return isTimecardReview;
	}

	public void setIsTimecardReview(Integer isTimecardReview) {
		this.isTimecardReview = isTimecardReview;
	}

	public Integer getEnableTCReviewLog() {
		return enableTCReviewLog;
	}

	public void setEnableTCReviewLog(Integer enableTCReviewLog) {
		this.enableTCReviewLog = enableTCReviewLog;
	}

	public Integer getEnableUploadButton() {
		return enableUploadButton;
	}

	public void setEnableUploadButton(Integer enableUploadButton) {
		this.enableUploadButton = enableUploadButton;
	}

	public String getArrivalDate() {
		return arrivalDate;
	}

	public void setArrivalDate(String arrivalDate) {
		this.arrivalDate = arrivalDate;
	}

	public Integer getIsEnabledForAutomation() {
		return isEnabledForAutomation;
	}

	public void setIsEnabledForAutomation(Integer isEnabledForAutomation) {
		this.isEnabledForAutomation = isEnabledForAutomation;
	}

	public Integer getIsClientOnboardedToStudioPlus() {
		return isClientOnboardedToStudioPlus;
	}

	public void setIsClientOnboardedToStudioPlus(Integer isClientOnboardedToStudioPlus) {
		this.isClientOnboardedToStudioPlus = isClientOnboardedToStudioPlus;
	}

	public Integer getIsWhiteListedForVerification() {
		return isWhiteListedForVerification;
	}

	public void setIsWhiteListedForVerification(Integer isWhiteListedForVerification) {
		this.isWhiteListedForVerification = isWhiteListedForVerification;
	}

	public Integer getIsPaySheetPerTimecard() {
		return isPaySheetPerTimecard;
	}

	public void setIsPaySheetPerTimecard(Integer isPaySheetPerTimecard) {
		this.isPaySheetPerTimecard = isPaySheetPerTimecard;
	}

	public Integer getPayrollSourceId() {
		return payrollSourceId;
	}

	public void setPayrollSourceId(Integer payrollSourceId) {
		this.payrollSourceId = payrollSourceId;
	}

	public String getBatchErrors() {
		return batchErrors;
	}

	public void setBatchErrors(String batchErrors) {
		this.batchErrors = batchErrors;
	}
}
