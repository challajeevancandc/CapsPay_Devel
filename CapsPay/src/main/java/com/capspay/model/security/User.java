package com.capspay.model.security;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToMany;
import javax.persistence.Table;

/**
 * model for User
 * 
 * @author svangara
 * 
 */

@NamedQueries({
		@NamedQuery(name = "User.getClientCoordinatorComboList", query = "SELECT u FROM User u WHERE u.deleted = 0 AND u.isClientCoordinator = 1 "),
		@NamedQuery(name = "User.getUserByUserName", query = "SELECT u FROM User u WHERE u.deleted = 0 AND u.userId = :userName ")

})
@Entity
@Table(name = "Sys_Security_User")
public class User implements Serializable {

	private static final long serialVersionUID = 1121568341929974081L;

	public static String GET_CLIENT_COORDINATOR_COMBO_LIST = "User.getClientCoordinatorComboList";
	public static final String GET_USER_BY_USER_NAME = "User.getUserByUserName";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Security_User_Id")
	private Integer securityUserId;

	@Column(name = "Office_Id")
	private Integer officeId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Project_Id")
	private Integer projectId;

	@Column(name = "User_Id")
	private String userId;

	@Column(name = "First_Name")
	private String firstName;

	@Column(name = "Last_Name")
	private String lastName;

	@Column(name = "Email")
	private String email;

	/*@Column(name = "phone")
	private String phone;*/

	@Column(name = "Is_Supervisor_Flag")
	private Integer isSupervisorFlag;

	@Column(name = "Is_Client_Coordinator")
	private Integer isClientCoordinator;

	@Column(name = "Supervisor_User_Key")
	private Integer supervisorUserKey;

	@Column(name = "Is_Active")
	private Integer isActive;

	@Column(name = "Is_Enforce_Password_Expire")
	private Integer isEnforcePasswordExpire;

	@Column(name = "Is_Internal_Ops")
	private Integer isInternalOps;

	@Column(name = "Is_Locked")
	private Integer isLocked;

	@Column(name = "Last_Pwd_Updated_Date")
	private Date lastPasswordUpdatedDate;

	@Column(name = "Num_Of_Failed_Attempts")
	private Integer numOfFailedAttempts;

	@Column(name = "Password_Expiry_Date")
	private Date passwordExpiryDate;

	@Column(name = "Salt")
	private String salt;

	@Column(name = "Password_Hash")
	private String pwrdHash;

	@Column(name = "Security_Question_1_Id")
	private Integer securityQuestionId1;

	@Column(name = "Security_Question_2_Id")
	private Integer securityQuestionId2;

	@Column(name = "Security_Question_3_Id")
	private Integer securityQuestionId3;

	@Column(name = "Security_Answer_Salt")
	private String securityAnswerSalt;

	@Column(name = "Security_Answer_1_Hash")
	private String securityAnswer1;

	@Column(name = "Security_Answer_2_Hash")
	private String securityAnswer2;

	@Column(name = "Security_Answer_3_Hash")
	private String securityAnswer3;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@OneToMany(fetch = FetchType.LAZY)
	@JoinColumn(name = "Security_User_Id")
	List<UserRolesMapping> userRoleMappingList;
	
	@Column(name="Is_Forgot_Pwd_Link_Expired")
	Integer isForgotPwdLinkExpired;

	@Column(name = "Last_Login_Time")
	private Date lastLoginTime;

	@Column(name = "Is_External_For_All_Clients")
	private Integer isExternalForAllClients;

	
	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
		this.securityUserId = securityUserId;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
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

	public String getSalt() {
		return salt;
	}

	public void setSalt(String salt) {
		this.salt = salt;
	}

	public String getPwrdHash() {
		return pwrdHash;
	}

	public void setPwrdHash(String pwrdHash) {
		this.pwrdHash = pwrdHash;
	}

	public Integer getSecurityQuestionId1() {
		return securityQuestionId1;
	}

	public void setSecurityQuestionId1(Integer securityQuestionId1) {
		this.securityQuestionId1 = securityQuestionId1;
	}

	public Integer getSecurityQuestionId2() {
		return securityQuestionId2;
	}

	public void setSecurityQuestionId2(Integer securityQuestionId2) {
		this.securityQuestionId2 = securityQuestionId2;
	}

	public Integer getSecurityQuestionId3() {
		return securityQuestionId3;
	}

	public void setSecurityQuestionId3(Integer securityQuestionId3) {
		this.securityQuestionId3 = securityQuestionId3;
	}

	public String getSecurityAnswerSalt() {
		return securityAnswerSalt;
	}

	public void setSecurityAnswerSalt(String securityAnswerSalt) {
		this.securityAnswerSalt = securityAnswerSalt;
	}

	public String getSecurityAnswer1() {
		return securityAnswer1;
	}

	public void setSecurityAnswer1(String securityAnswer1) {
		this.securityAnswer1 = securityAnswer1;
	}

	public String getSecurityAnswer2() {
		return securityAnswer2;
	}

	public void setSecurityAnswer2(String securityAnswer2) {
		this.securityAnswer2 = securityAnswer2;
	}

	public String getSecurityAnswer3() {
		return securityAnswer3;
	}

	public void setSecurityAnswer3(String securityAnswer3) {
		this.securityAnswer3 = securityAnswer3;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public List<UserRolesMapping> getUserRoleMappingList() {
		return userRoleMappingList;
	}

	public void setUserRoleMappingList(List<UserRolesMapping> userRoleMappingList) {
		this.userRoleMappingList = userRoleMappingList;
	}

	public Integer getIsForgotPwdLinkExpired() {
		return isForgotPwdLinkExpired;
	}

	public void setIsForgotPwdLinkExpired(Integer isForgotPwdLinkExpired) {
		this.isForgotPwdLinkExpired = isForgotPwdLinkExpired;
	}

	public Date getLastLoginTime() {
		return lastLoginTime;
	}

	public void setLastLoginTime(Date lastLoginTime) {
		this.lastLoginTime = lastLoginTime;
	}
	
	public Integer getIsExternalForAllClients() {
		return isExternalForAllClients;
	}

	public void setIsExternalForAllClients(Integer isExternalForAllClients) {
		this.isExternalForAllClients = isExternalForAllClients;
	}
}
