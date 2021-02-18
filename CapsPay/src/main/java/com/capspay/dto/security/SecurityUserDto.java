package com.capspay.dto.security;

import java.io.IOException;
import java.io.Serializable;
import java.security.InvalidKeyException;
import java.security.NoSuchAlgorithmException;
import java.util.Arrays;
import java.util.Date;
import java.util.List;

import javax.crypto.Cipher;
import javax.crypto.IllegalBlockSizeException;
import javax.crypto.KeyGenerator;
import javax.crypto.NoSuchPaddingException;
import javax.crypto.SealedObject;
import javax.crypto.SecretKey;

import com.capspay.utils.ApplicationConstants;

public class SecurityUserDto implements Serializable {

	private static final long serialVersionUID = 389729267627363674L;
	
	private Integer securityUserId;// userId
	private Integer officeId;
	private Integer clientId;
	private String clientName;
	private Integer projectId;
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
	private SealedObject passwordResetTime;
	private SealedObject passwordLockedTime;
	private String salt;
	private SealedObject passwordHash;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private Integer isResetPwrd;
	
	private String securityAnswerSalt;
	private Integer securityQuestionId1;
	private Integer securityQuestionId2;
	private Integer securityQuestionId3;
	private String securityAnswer1;
	private String securityAnswer2;
	private String securityAnswer3;

	private boolean loginSuccess;
	private String errorMessage;
	private boolean isPasswordChange;
	private boolean isSetupSecurityQuestions;
	private String systemMessage;
	private boolean isSystemDown;
	private boolean isAdmin;
	private String securedToken;
	private Integer totalCount;
	private Integer isOktaExternal = 0;
	
	private String updatedUserId;
	
	private int isExternalUser = 0;
	List<String> userRoles;
	List<String> userSecurables;
	List<Integer> securables;
	
	
	
	public List<UserRolesMappingDto> userRolesMappingDtoList;
	
	private String message = ""; 
	private Integer isForgotPwdLinkExpired;
	private boolean isInvPushToFMS;
	private boolean isQueueEnabled;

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

	public SealedObject getPasswordResetTime() {
		return passwordResetTime;
	}
	
	public void setPasswordResetTime(Character[] input) {
		Cipher c;
		List<Character> characterList = Arrays.asList(input);
		try {
			KeyGenerator kgen = KeyGenerator.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			kgen.init(128);
			SecretKey key = kgen.generateKey();
			c = Cipher.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			c.init(Cipher.ENCRYPT_MODE, key);
			passwordResetTime = new SealedObject((Serializable) characterList, c);
		} catch (NoSuchAlgorithmException | NoSuchPaddingException | InvalidKeyException | IllegalBlockSizeException | IOException e) {
			e.printStackTrace();
		}
		Arrays.fill(input, '\0'); 
	}

	public SealedObject getPasswordLockedTime() {
		return passwordLockedTime;
	}
	
	public void setPasswordLockedTime(Character[] input) {
		Cipher c;
		List<Character> characterList = Arrays.asList(input);
		try {
			KeyGenerator kgen = KeyGenerator.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			kgen.init(128);
			SecretKey key = kgen.generateKey();
			c = Cipher.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			c.init(Cipher.ENCRYPT_MODE, key);
			passwordLockedTime = new SealedObject((Serializable) characterList, c);
		} catch (NoSuchAlgorithmException | NoSuchPaddingException | InvalidKeyException | IllegalBlockSizeException | IOException e) {
			e.printStackTrace();
		}
		Arrays.fill(input, '\0'); 
	}

	public String getSalt() {
		return salt;
	}

	public void setSalt(String salt) {
		this.salt = salt;
	}
    
	public SealedObject getPasswordHash() {
		return passwordHash;
	}

	public void setPasswordHash(Character[] input) {
		Cipher c;
		List<Character> characterList = Arrays.asList(input);
		try {
			KeyGenerator kgen = KeyGenerator.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			kgen.init(128);
			SecretKey key = kgen.generateKey();
			c = Cipher.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			c.init(Cipher.ENCRYPT_MODE, key);
			passwordHash = new SealedObject((Serializable) characterList, c);
		} catch (NoSuchAlgorithmException | NoSuchPaddingException | InvalidKeyException | IllegalBlockSizeException | IOException e) {
			e.printStackTrace();
		}
		Arrays.fill(input, '\0'); 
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
	
	public Integer getIsResetPwrd() {
		return isResetPwrd;
	}

	public void setIsResetPwrd(Integer isResetPwrd) {
		this.isResetPwrd = isResetPwrd;
	}

	public String getSecurityAnswerSalt() {
		return securityAnswerSalt;
	}

	public void setSecurityAnswerSalt(String securityAnswerSalt) {
		this.securityAnswerSalt = securityAnswerSalt;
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

	public boolean isLoginSuccess() {
		return loginSuccess;
	}

	public void setLoginSuccess(boolean loginSuccess) {
		this.loginSuccess = loginSuccess;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public boolean isPasswordChange() {
		return isPasswordChange;
	}

	public void setPasswordChange(boolean isPasswordChange) {
		this.isPasswordChange = isPasswordChange;
	}

	public boolean isSetupSecurityQuestions() {
		return isSetupSecurityQuestions;
	}

	public void setSetupSecurityQuestions(boolean isSetupSecurityQuestions) {
		this.isSetupSecurityQuestions = isSetupSecurityQuestions;
	}

	public String getSystemMessage() {
		return systemMessage;
	}

	public void setSystemMessage(String systemMessage) {
		this.systemMessage = systemMessage;
	}

	public boolean isSystemDown() {
		return isSystemDown;
	}

	public void setSystemDown(boolean isSystemDown) {
		this.isSystemDown = isSystemDown;
	}

	public boolean isAdmin() {
		return isAdmin;
	}

	public void setAdmin(boolean isAdmin) {
		this.isAdmin = isAdmin;
	}

	public List<String> getUserRoles() {
		return userRoles;
	}

	public void setUserRoles(List<String> userRoles) {
		this.userRoles = userRoles;
	}

	public List<String> getUserSecurables() {
		return userSecurables;
	}

	public void setUserSecurables(List<String> userSecurables) {
		this.userSecurables = userSecurables;
	}

	public String getSecuredToken() {
		return securedToken;
	}

	public void setSecuredToken(String securedToken) {
		this.securedToken = securedToken;
	}

	public String getUpdatedUserId() {
		return updatedUserId;
	}

	public void setUpdatedUserId(String updatedUserId) {
		this.updatedUserId = updatedUserId;
	}

	public int getIsExternalUser() {
		return isExternalUser;
	}

	public void setIsExternalUser(int isExternalUser) {
		this.isExternalUser = isExternalUser;
	}

	public Integer getTotalCount() {
		return totalCount;
	}

	public void setTotalCount(Integer totalCount) {
		this.totalCount = totalCount;
	}

	public Integer getIsOktaExternal() {
		return isOktaExternal;
	}

	public void setIsOktaExternal(Integer isOktaExternal) {
		this.isOktaExternal = isOktaExternal;
	}

	public List<Integer> getSecurables() {
		return securables;
	}

	public void setSecurables(List<Integer> securables) {
		this.securables = securables;
	}

	public Integer getIsForgotPwdLinkExpired() {
		return isForgotPwdLinkExpired;
	}

	public void setIsForgotPwdLinkExpired(Integer isForgotPwdLinkExpired) {
		this.isForgotPwdLinkExpired = isForgotPwdLinkExpired;
	}

	public boolean isInvPushToFMS() {
		return isInvPushToFMS;
	}

	public void setInvPushToFMS(boolean isInvPushToFMS) {
		this.isInvPushToFMS = isInvPushToFMS;
	}

	public boolean isQueueEnabled() {
		return isQueueEnabled;
	}

	public void setQueueEnabled(boolean isQueueEnabled) {
		this.isQueueEnabled = isQueueEnabled;
	}

}
