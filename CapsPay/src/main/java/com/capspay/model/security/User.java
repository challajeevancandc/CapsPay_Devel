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
@Table(name = "sys_security_user")
public class User implements Serializable {

	private static final long serialVersionUID = 1121568341929974081L;

	public static String GET_CLIENT_COORDINATOR_COMBO_LIST = "User.getClientCoordinatorComboList";
	public static final String GET_USER_BY_USER_NAME = "User.getUserByUserName";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSecurity_user")
	private Long securityUserId;

	@Column(name = "idOffice")
	private Long officeId;

	@Column(name = "idClient")
	private Long clientId;

	@Column(name = "idProject")
	private Long projectId;

	@Column(name = "user_id")
	private String userId;

	@Column(name = "first_name")
	private String firstName;

	@Column(name = "last_name")
	private String lastName;

	@Column(name = "email")
	private String email;

	@Column(name = "phone")
	private String phone;

	@Column(name = "is_supervisor_flag")
	private Integer isSupervisorFlag;

	@Column(name = "is_client_coordinator")
	private Integer isClientCoordinator;

	@Column(name = "supervisor_user_key")
	private Integer supervisorUserKey;

	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "is_enforce_password_expire")
	private Integer isEnforcePasswordExpire;

	@Column(name = "is_internal_ops")
	private Integer isInternalOps;

	@Column(name = "is_locked")
	private Integer isLocked;

	@Column(name = "last_pwd_updated_date")
	private Date lastPasswordUpdatedDate;

	@Column(name = "num_of_failed_attempts")
	private Integer numOfFailedAttempts;

	@Column(name = "password_expiry_date")
	private Date passwordExpiryDate;

	@Column(name = "salt")
	private String salt;

	@Column(name = "password_hash")
	private String passwordHash;

	@Column(name = "Security_question_1_id")
	private Integer securityQuestionId1;

	@Column(name = "Security_question_2_id")
	private Integer securityQuestionId2;

	@Column(name = "Security_question_3_id")
	private Integer securityQuestionId3;

	@Column(name = "Security_answer_salt")
	private String securityAnswerSalt;

	@Column(name = "Security_answer_1_hash")
	private String securityAnswer1;

	@Column(name = "Security_answer_2_hash")
	private String securityAnswer2;

	@Column(name = "Security_answer_3_hash")
	private String securityAnswer3;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	@OneToMany(fetch = FetchType.LAZY)
	@JoinColumn(name = "idSecurity_user")
	List<UserRolesMapping> userRoleMappingList;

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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public List<UserRolesMapping> getUserRoleMappingList() {
		return userRoleMappingList;
	}

	public void setUserRoleMappingList(List<UserRolesMapping> userRoleMappingList) {
		this.userRoleMappingList = userRoleMappingList;
	}

}
