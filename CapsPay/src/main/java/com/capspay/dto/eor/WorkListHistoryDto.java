package com.capspay.dto.eor;

import java.io.Serializable;

public class WorkListHistoryDto implements Serializable {

	private static final long serialVersionUID = -2611875976369845099L;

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
	String notes;
	Integer isQCQA;
	Integer qcqaUpdatedBy;
	String qcqaUpdatedUser;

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

}