package com.capspay.service.login.impl;


import java.util.Date;

import org.springframework.transaction.annotation.Transactional;

import org.apache.commons.lang.RandomStringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import com.capspay.dao.login.LoginDao;
import com.capspay.dto.login.SystemMessageDto;
import com.capspay.dto.security.UserDto;
import com.capspay.service.login.LoginService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CapsPayCache;
import com.capspay.utils.PasswordEncryptionService;

@Service(value = "loginService")
@Transactional
public class LoginServiceImpl implements LoginService {

	@Autowired
	LoginDao loginDao;
	
	@Override
	public UserDto verifyUserCredentials(final String userName, final String password) throws Exception {
		UserDto userDto = loginDao.getUserByUserName(userName);
		
		if (userDto != null) {
			// Verify authentication- compare encrypted password with DB's encrypted password.
			if (userDto.getPasswordHash().equals(PasswordEncryptionService.getSHA512SecurePassword(password, userDto.getSalt()))) {
				userDto.setLoginSuccess(true);
				if (userDto.getIsLocked() == 1
						&& userDto.getPasswordLockedTime() < 30) {
					userDto.setLoginSuccess(false);
					userDto.setErrorMessage("Your account has been locked.  Please contact a system administrator, or the account will automatically unlock in 30 minutes");
				} else if (userDto.getPasswordResetTime() >= 4320) {
					// Password reset time is 3 day = 4320 minutes
					userDto.setLoginSuccess(false);
					userDto.setErrorMessage("Your one time password is expired. Please contact system administrator.");
				} else if (userDto.getLastPasswordUpdatedDate() == null
						|| userDto.getPasswordExpiryDate() != null
						|| (userDto.getIsEnforcePasswordExpire() == 1 && userDto.getLastPwdChangedDays() > 90)) {
					// all internal users are enforced to change the password every 90 days.
					userDto.setLoginSuccess(false);
					userDto.setPasswordChange(true);
					userDto.setErrorMessage("Your Passowrd is expired. Please change the password.");
					// If security questions are not set. Enforce users to set all 3 security questions.
					if (userDto.getSecurityQuestionId1() == 0
							|| userDto.getSecurityQuestionId2() == 0
							|| userDto.getSecurityQuestionId3() == 0) {
						userDto.setSetupSecurityQuestions(true);
					}
				} 

			} else {
				userDto.setLoginSuccess(false);
				userDto.setNumOfFailedAttempts(userDto.getNumOfFailedAttempts() + 1);
				if (userDto.getNumOfFailedAttempts() >= 5) {
					userDto.setIsLocked(1);
					userDto.setErrorMessage("Your account has been locked.  Please contact a system administrator, or the account will automatically unlock in 30 minutes");
				} else {
					userDto.setErrorMessage("Invalid username or password");
				}
				loginDao.updateFailedAttempt(userName, userDto.getNumOfFailedAttempts(), userDto.getIsLocked());
			}
			
			if (userDto.isLoginSuccess()) {
				SystemMessageDto systemMessageDto = loginDao.getSystemMessage();
				
				if (systemMessageDto != null && !systemMessageDto.getSystemMessage().isEmpty()) {
					userDto.setSystemMessage(systemMessageDto.getSystemMessage());
					userDto.setSystemDown(systemMessageDto.isSystemDown());
				}
				
				
				
				if (!userDto.isSystemDown()) {
					// Get Roles
					userDto.setUserRoles(loginDao.getRolesByUserName(userName));
					
					if (userDto.getUserRoles() != null && !userDto.getUserRoles().isEmpty()) {
						userDto.setAdmin(userDto.getUserRoles().contains("Admin"));
					}
					// Get Securables
					userDto.setUserSecurables(loginDao.getSecurablesByUserName(userName));
					userDto.setSecuredToken(PasswordEncryptionService.getSHA512SecurePassword(RandomStringUtils.random(10, true, true), PasswordEncryptionService.getSalt()));
					
					CapsPayCache.securedTokenCache.put(userDto.getSecuredToken(), new Date().getTime());
				}
				
			}
		} else {
			userDto = new UserDto();
			userDto.setLoginSuccess(false);
			userDto.setErrorMessage("Invalid username or password");
		}
		
		userDto.setPasswordHash(ApplicationConstants.EMPTY_STRING);
		userDto.setSalt(ApplicationConstants.EMPTY_STRING);
		if (userDto.getSystemMessage() == null || StringUtils.isEmpty(userDto.getSystemMessage())) {
			userDto.setSystemMessage(ApplicationConstants.EMPTY_STRING);
		}			
		return userDto;
	}	
}
