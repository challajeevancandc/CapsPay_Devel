package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class SecurityUserDto implements Serializable {

	private static final long serialVersionUID = 389729267627363674L;
	
	private Long securityUserId;// userId
	private Long officeId;
	private Long clientId;
	private String clientName;
	private Long projectId;
	private String projectName;
	private String userId; // userName
	private String firstName;
	private String lastName;
	private String email;
	private String phone;
	private Integer isSupervisorFlag;
	private Integer isClientCoordinator;
	private Integer supervisorUserKey;
	private Integer isActive;
	private Integer isEnforcePasswordExpire;
	private Integer isInternalOps;
	private Integer isLocked;
	private Date lastPasswordUpdatedDate;
	private Integer numOfFailedAttempts;
	private Date passwordExpiryDate;
	private Integer lastPwdChangedDays;
	private Integer passwordResetTime;
	private Integer passwordLockedTime;
	private String salt;
	private String passwordHash;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;
	private Integer isResetPassword;
	
	public List<UserRolesMappingDto> userRolesMappingDtoList;
	
	private String message = ""; 

	public Long getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Long securityUserId) {
		this.securityUserId = securityUserId;
	}

	public Long getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Long officeId) {
		this.officeId = officeId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getPhone() {
		return phone;
	}

	public void setPhone(String phone) {
		this.phone = phone;
	}

	public Integer getIsSupervisorFlag() {
		return isSupervisorFlag;
	}

	public void setIsSupervisorFlag(Integer isSupervisorFlag) {
		this.isSupervisorFlag = isSupervisorFlag;
	}

	public Integer getIsClientCoordinator() {
		return isClientCoordinator;
	}

	public void setIsClientCoordinator(Integer isClientCoordinator) {
		this.isClientCoordinator = isClientCoordinator;
	}

	public Integer getSupervisorUserKey() {
		return supervisorUserKey;
	}

	public void setSupervisorUserKey(Integer supervisorUserKey) {
		this.supervisorUserKey = supervisorUserKey;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getIsEnforcePasswordExpire() {
		return isEnforcePasswordExpire;
	}

	public void setIsEnforcePasswordExpire(Integer isEnforcePasswordExpire) {
		this.isEnforcePasswordExpire = isEnforcePasswordExpire;
	}

	public Integer getIsInternalOps() {
		return isInternalOps;
	}

	public void setIsInternalOps(Integer isInternalOps) {
		this.isInternalOps = isInternalOps;
	}

	public Integer getIsLocked() {
		return isLocked;
	}

	public void setIsLocked(Integer isLocked) {
		this.isLocked = isLocked;
	}

	public Date getLastPasswordUpdatedDate() {
		return lastPasswordUpdatedDate;
	}

	public void setLastPasswordUpdatedDate(Date lastPasswordUpdatedDate) {
		this.lastPasswordUpdatedDate = lastPasswordUpdatedDate;
	}

	public Integer getNumOfFailedAttempts() {
		return numOfFailedAttempts;
	}

	public void setNumOfFailedAttempts(Integer numOfFailedAttempts) {
		this.numOfFailedAttempts = numOfFailedAttempts;
	}

	public Date getPasswordExpiryDate() {
		return passwordExpiryDate;
	}

	public void setPasswordExpiryDate(Date passwordExpiryDate) {
		this.passwordExpiryDate = passwordExpiryDate;
	}

	public Integer getLastPwdChangedDays() {
		return lastPwdChangedDays;
	}

	public void setLastPwdChangedDays(Integer lastPwdChangedDays) {
		this.lastPwdChangedDays = lastPwdChangedDays;
	}

	public Integer getPasswordResetTime() {
		return passwordResetTime;
	}

	public void setPasswordResetTime(Integer passwordResetTime) {
		this.passwordResetTime = passwordResetTime;
	}

	public Integer getPasswordLockedTime() {
		return passwordLockedTime;
	}

	public void setPasswordLockedTime(Integer passwordLockedTime) {
		this.passwordLockedTime = passwordLockedTime;
	}

	public String getSalt() {
		return salt;
	}

	public void setSalt(String salt) {
		this.salt = salt;
	}

	public String getPasswordHash() {
		return passwordHash;
	}

	public void setPasswordHash(String passwordHash) {
		this.passwordHash = passwordHash;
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

	public List<UserRolesMappingDto> getUserRolesMappingDtoList() {
		return userRolesMappingDtoList;
	}

	public void setUserRolesMappingDtoList(List<UserRolesMappingDto> userRolesMappingDtoList) {
		this.userRolesMappingDtoList = userRolesMappingDtoList;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Integer getIsResetPassword() {
		return isResetPassword;
	}

	public void setIsResetPassword(Integer isResetPassword) {
		this.isResetPassword = isResetPassword;
	}
	
}
