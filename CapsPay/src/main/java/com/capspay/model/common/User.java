package com.capspay.model.common;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


@Entity
@Table(name = "sys_security_user")
public class User implements Serializable {

	private static final long serialVersionUID = 1121568341929974081L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSecurity_user")
	private Long userId;
	
	@Column(name = "user_id")
	private String userName;
	
	@Column(name = "first_name")
	private String firstName;
	
	@Column(name = "last_name")
	private String lastName;
	
	@Column(name = "idOffice")
	private Long idOffice;
	
	@Column(name = "idClient")
	private Long idClient;
	
	@Column(name = "idProject")
	private Long idProject;
	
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
	
	@Column(name = "Deleted")
	private Integer deleted;
	
	@Column(name = "update_count")
	private Integer updateCount;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@Column(name = "is_enforce_password_expire")
	private Integer isEnforcePasswordExpire;
	
	@Column(name = "is_internal_ops")
	private Integer isInternalOps;
	
	@Column(name = "is_locked")
	private Integer isLocked;
	
	@Column(name = "last_pwd_updated_date")
	private Date lastPwdUpdatedDate;
	
	@Column(name = "num_of_failed_attempts")
	private Integer numOfFailedAttempts;
	
	@Column(name = "password_expiry_date")
	private Date pwdExpiryDate;
	
	@Column(name = "salt")
	private String salt;
	
	@Column(name = "password_hash")
	private String passwordHash;

	public Long getUserId() {
		return userId;
	}

	public void setUserId(Long userId) {
		this.userId = userId;
	}

	public String getUserName() {
		return userName;
	}

	public void setUserName(String userName) {
		this.userName = userName;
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

	public Long getIdOffice() {
		return idOffice;
	}

	public void setIdOffice(Long idOffice) {
		this.idOffice = idOffice;
	}

	public Long getIdClient() {
		return idClient;
	}

	public void setIdClient(Long idClient) {
		this.idClient = idClient;
	}

	public Long getIdProject() {
		return idProject;
	}

	public void setIdProject(Long idProject) {
		this.idProject = idProject;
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

	public Date getLastPwdUpdatedDate() {
		return lastPwdUpdatedDate;
	}

	public void setLastPwdUpdatedDate(Date lastPwdUpdatedDate) {
		this.lastPwdUpdatedDate = lastPwdUpdatedDate;
	}

	public Integer getNumOfFailedAttempts() {
		return numOfFailedAttempts;
	}

	public void setNumOfFailedAttempts(Integer numOfFailedAttempts) {
		this.numOfFailedAttempts = numOfFailedAttempts;
	}

	public Date getPwdExpiryDate() {
		return pwdExpiryDate;
	}

	public void setPwdExpiryDate(Date pwdExpiryDate) {
		this.pwdExpiryDate = pwdExpiryDate;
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
}
