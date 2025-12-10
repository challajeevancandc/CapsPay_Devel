package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class WorkListDto implements Serializable {

	private static final long serialVersionUID = 9173204374844338124L;

	Integer eorId;
	Integer clientId;
	String clientName;
	Integer projectId;
	String projectName;
	Integer batchId;
	Integer officeId;
	String officeName;
	Integer coordinatorUserId;
	String coordinatorName;
	String dueDate;
	String batchArrivalDate;
	String workStartDate;
	Integer numberOfTimecards;
	Integer isMasterfiled;
	Integer masterfiledUpdatedBy;
	String masterfiledUpdatedUser;
	Integer isKeyed;
	Integer keyedUpdatedBy;
	String keyedUpdatedUser;
	Integer isAuditSent;
	String auditSent;
	Integer isFollowedUp;
	String followedUp;
	String batchStatus;
	String notes;
	Integer isQCQA;
	Integer qcqaUpdatedBy;
	String qcqaUpdatedUser;
	Integer totalBatches;
	BigDecimal batchTotalGross;
	String detailType;
	List<WorkListHistoryDto> workListHistoryDto;
	String masterfiledUpdatedOn;
	String keyedUpdatedOn;
	String auditSentUpdatedOn;
	String followedUpUpdatedOn;
	String notesUpdatedOn;
	String qcqaUpdatedOn;
	int isMasterfiledModified;
	int isKeyedModified;
	int isAuditSentModified;
	int isFollowedUpModified;
	int isNotesModified;
	int isQCQAModified;
	Integer updateUser;
	String userId;
	Integer isClientApproved;
	String clientApprovedOn;
	String clientApprovedUpdatedOn;
	int isClientApprovedModified;
	String approvalStatus;
	String checkPrintDate;
	String auditSentTime;
	int isAuditSentTimeModified;
	private String amCustomerNum;
	private String batchSource;
	private String batchDescription;

	private String clientCoordinatorName;

	private String clientReqCheckDate;
	private Integer isToIncludeAdditional;

	private String additionalCoordinatorName;

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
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

	public Integer getBatchId() {
		return batchId;
	}

	public void setBatchId(Integer batchId) {
		this.batchId = batchId;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public String getOfficeName() {
		return officeName;
	}

	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}

	public Integer getCoordinatorUserId() {
		return coordinatorUserId;
	}

	public void setCoordinatorUserId(Integer coordinatorUserId) {
		this.coordinatorUserId = coordinatorUserId;
	}

	public String getCoordinatorName() {
		return coordinatorName;
	}

	public void setCoordinatorName(String coordinatorName) {
		this.coordinatorName = coordinatorName;
	}

	public String getDueDate() {
		return dueDate;
	}

	public void setDueDate(String dueDate) {
		this.dueDate = dueDate;
	}

	public String getBatchArrivalDate() {
		return batchArrivalDate;
	}

	public void setBatchArrivalDate(String batchArrivalDate) {
		this.batchArrivalDate = batchArrivalDate;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public Integer getNumberOfTimecards() {
		return numberOfTimecards;
	}

	public void setNumberOfTimecards(Integer numberOfTimecards) {
		this.numberOfTimecards = numberOfTimecards;
	}

	public Integer getIsMasterfiled() {
		return isMasterfiled;
	}

	public void setIsMasterfiled(Integer isMasterfiled) {
		this.isMasterfiled = isMasterfiled;
	}

	public Integer getMasterfiledUpdatedBy() {
		return masterfiledUpdatedBy;
	}

	public void setMasterfiledUpdatedBy(Integer masterfiledUpdatedBy) {
		this.masterfiledUpdatedBy = masterfiledUpdatedBy;
	}

	public String getMasterfiledUpdatedUser() {
		return masterfiledUpdatedUser;
	}

	public void setMasterfiledUpdatedUser(String masterfiledUpdatedUser) {
		this.masterfiledUpdatedUser = masterfiledUpdatedUser;
	}

	public Integer getIsKeyed() {
		return isKeyed;
	}

	public void setIsKeyed(Integer isKeyed) {
		this.isKeyed = isKeyed;
	}

	public Integer getKeyedUpdatedBy() {
		return keyedUpdatedBy;
	}

	public void setKeyedUpdatedBy(Integer keyedUpdatedBy) {
		this.keyedUpdatedBy = keyedUpdatedBy;
	}

	public String getKeyedUpdatedUser() {
		return keyedUpdatedUser;
	}

	public void setKeyedUpdatedUser(String keyedUpdatedUser) {
		this.keyedUpdatedUser = keyedUpdatedUser;
	}

	public Integer getIsAuditSent() {
		return isAuditSent;
	}

	public void setIsAuditSent(Integer isAuditSent) {
		this.isAuditSent = isAuditSent;
	}

	public String getAuditSent() {
		return auditSent;
	}

	public void setAuditSent(String auditSent) {
		this.auditSent = auditSent;
	}

	public Integer getIsFollowedUp() {
		return isFollowedUp;
	}

	public void setIsFollowedUp(Integer isFollowedUp) {
		this.isFollowedUp = isFollowedUp;
	}

	public String getFollowedUp() {
		return followedUp;
	}

	public void setFollowedUp(String followedUp) {
		this.followedUp = followedUp;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public Integer getIsQCQA() {
		return isQCQA;
	}

	public void setIsQCQA(Integer isQCQA) {
		this.isQCQA = isQCQA;
	}

	public Integer getQcqaUpdatedBy() {
		return qcqaUpdatedBy;
	}

	public void setQcqaUpdatedBy(Integer qcqaUpdatedBy) {
		this.qcqaUpdatedBy = qcqaUpdatedBy;
	}

	public String getQcqaUpdatedUser() {
		return qcqaUpdatedUser;
	}

	public void setQcqaUpdatedUser(String qcqaUpdatedUser) {
		this.qcqaUpdatedUser = qcqaUpdatedUser;
	}

	public Integer getTotalBatches() {
		return totalBatches;
	}

	public void setTotalBatches(Integer totalBatches) {
		this.totalBatches = totalBatches;
	}

	public BigDecimal getBatchTotalGross() {
		return batchTotalGross;
	}

	public void setBatchTotalGross(BigDecimal batchTotalGross) {
		this.batchTotalGross = batchTotalGross;
	}

	public String getDetailType() {
		return detailType;
	}

	public void setDetailType(String detailType) {
		this.detailType = detailType;
	}

	public List<WorkListHistoryDto> getWorkListHistoryDto() {
		return workListHistoryDto;
	}

	public void setWorkListHistoryDto(List<WorkListHistoryDto> workListHistoryDto) {
		this.workListHistoryDto = workListHistoryDto;
	}

	public String getMasterfiledUpdatedOn() {
		return masterfiledUpdatedOn;
	}

	public void setMasterfiledUpdatedOn(String masterfiledUpdatedOn) {
		this.masterfiledUpdatedOn = masterfiledUpdatedOn;
	}

	public String getKeyedUpdatedOn() {
		return keyedUpdatedOn;
	}

	public void setKeyedUpdatedOn(String keyedUpdatedOn) {
		this.keyedUpdatedOn = keyedUpdatedOn;
	}

	public String getAuditSentUpdatedOn() {
		return auditSentUpdatedOn;
	}

	public void setAuditSentUpdatedOn(String auditSentUpdatedOn) {
		this.auditSentUpdatedOn = auditSentUpdatedOn;
	}

	public String getFollowedUpUpdatedOn() {
		return followedUpUpdatedOn;
	}

	public void setFollowedUpUpdatedOn(String followedUpUpdatedOn) {
		this.followedUpUpdatedOn = followedUpUpdatedOn;
	}

	public String getNotesUpdatedOn() {
		return notesUpdatedOn;
	}

	public void setNotesUpdatedOn(String notesUpdatedOn) {
		this.notesUpdatedOn = notesUpdatedOn;
	}

	public String getQcqaUpdatedOn() {
		return qcqaUpdatedOn;
	}

	public void setQcqaUpdatedOn(String qcqaUpdatedOn) {
		this.qcqaUpdatedOn = qcqaUpdatedOn;
	}

	public int getIsMasterfiledModified() {
		return isMasterfiledModified;
	}

	public void setIsMasterfiledModified(int isMasterfiledModified) {
		this.isMasterfiledModified = isMasterfiledModified;
	}

	public int getIsKeyedModified() {
		return isKeyedModified;
	}

	public void setIsKeyedModified(int isKeyedModified) {
		this.isKeyedModified = isKeyedModified;
	}

	public int getIsAuditSentModified() {
		return isAuditSentModified;
	}

	public void setIsAuditSentModified(int isAuditSentModified) {
		this.isAuditSentModified = isAuditSentModified;
	}

	public int getIsFollowedUpModified() {
		return isFollowedUpModified;
	}

	public void setIsFollowedUpModified(int isFollowedUpModified) {
		this.isFollowedUpModified = isFollowedUpModified;
	}

	public int getIsNotesModified() {
		return isNotesModified;
	}

	public void setIsNotesModified(int isNotesModified) {
		this.isNotesModified = isNotesModified;
	}

	public int getIsQCQAModified() {
		return isQCQAModified;
	}

	public void setIsQCQAModified(int isQCQAModified) {
		this.isQCQAModified = isQCQAModified;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getIsClientApproved() {
		return isClientApproved;
	}

	public void setIsClientApproved(Integer isClientApproved) {
		this.isClientApproved = isClientApproved;
	}

	public String getClientApprovedOn() {
		return clientApprovedOn;
	}

	public void setClientApprovedOn(String clientApprovedOn) {
		this.clientApprovedOn = clientApprovedOn;
	}

	public String getClientApprovedUpdatedOn() {
		return clientApprovedUpdatedOn;
	}

	public void setClientApprovedUpdatedOn(String clientApprovedUpdatedOn) {
		this.clientApprovedUpdatedOn = clientApprovedUpdatedOn;
	}

	public int getIsClientApprovedModified() {
		return isClientApprovedModified;
	}

	public void setIsClientApprovedModified(int isClientApprovedModified) {
		this.isClientApprovedModified = isClientApprovedModified;
	}

	public String getApprovalStatus() {
		return approvalStatus;
	}

	public void setApprovalStatus(String approvalStatus) {
		this.approvalStatus = approvalStatus;
	}

	public String getCheckPrintDate() {
		return checkPrintDate;
	}

	public void setCheckPrintDate(String checkPrintDate) {
		this.checkPrintDate = checkPrintDate;
	}

	public String getAuditSentTime() {
		return auditSentTime;
	}

	public void setAuditSentTime(String auditSentTime) {
		this.auditSentTime = auditSentTime;
	}

	public int getIsAuditSentTimeModified() {
		return isAuditSentTimeModified;
	}

	public void setIsAuditSentTimeModified(int isAuditSentTimeModified) {
		this.isAuditSentTimeModified = isAuditSentTimeModified;
	}

	public String getAmCustomerNum() {
		return amCustomerNum;
	}

	public void setAmCustomerNum(String amCustomerNum) {
		this.amCustomerNum = amCustomerNum;
	}

	public String getBatchSource() {
		return batchSource;
	}

	public void setBatchSource(String batchSource) {
		this.batchSource = batchSource;
	}

	public String getBatchDescription() {
		return batchDescription;
	}

	public void setBatchDescription(String batchDescription) {
		this.batchDescription = batchDescription;
	}

	public String getClientCoordinatorName() {
		return clientCoordinatorName;
	}

	public void setClientCoordinatorName(String clientCoordinatorName) {
		this.clientCoordinatorName = clientCoordinatorName;
	}

	public String getClientReqCheckDate() {
		return clientReqCheckDate;
	}

	public void setClientReqCheckDate(String clientReqCheckDate) {
		this.clientReqCheckDate = clientReqCheckDate;
	}

	public Integer getIsToIncludeAdditional() {
		return isToIncludeAdditional;
	}

	public void setIsToIncludeAdditional(Integer isToIncludeAdditional) {
		this.isToIncludeAdditional = isToIncludeAdditional;
	}
	public String getAdditionalCoordinatorName() {
		return additionalCoordinatorName;
	}

	public void setAdditionalCoordinatorName(String additionalCoordinatorName) {
		this.additionalCoordinatorName = additionalCoordinatorName;
	}
}