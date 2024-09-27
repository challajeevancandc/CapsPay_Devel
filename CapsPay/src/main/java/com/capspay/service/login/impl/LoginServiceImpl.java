package com.capspay.service.login.impl;


import java.security.SecureRandom;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.ResourceBundle;

import com.capspay.controller.login.LoginController;
import com.capspay.dao.common.CommonDao;
import org.apache.commons.lang3.RandomStringUtils;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.login.LoginDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dto.login.ForgotPasswordDto;
import com.capspay.dto.login.PasswordHistoryDto;
import com.capspay.dto.login.ResetPasswordDto;
import com.capspay.dto.login.SystemMessageDto;
import com.capspay.dto.login.SystemSecurityQuestionDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.UserSecurablesDto;
import com.capspay.model.security.SecurityUserHistory;
import com.capspay.model.security.User;
import com.capspay.service.login.LoginService;
import com.capspay.service.security.UserService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CapsPayCache;
import com.capspay.utils.CapsPayOktaCache;
import com.capspay.utils.PasswordEncryptionService;
import com.okta.jwt.AccessTokenVerifier;
import com.okta.jwt.Jwt;
import com.okta.jwt.JwtVerifiers;

@Service(value = "loginService")
@Transactional
@PropertySource("file:///var/capspay/login.properties")
public class LoginServiceImpl implements LoginService {

	private static final Logger logger = LoggerFactory.getLogger(LoginServiceImpl.class);
	
	@Autowired
	LoginDao loginDao;
	
	@Autowired
	UserDao userDao;
	
	@Autowired
	UserService userService;
	
	@Autowired
	Environment environment;

	public static String oktaExpireDate;

	@Autowired
	CommonDao commonDao;

	@Autowired
	LoginController loginController;

	@Override
	public UserDto verifyUserCredentials(final String userName, final String password) throws Exception {
		UserDto userDto = loginDao.getUserByUserName(userName, null);
		
		if (userDto != null) {
			
			// Check whether user is allowed to login to this server;
			
			// validate user credentials
			userDto = validateUser(userDto, password, false);
			
			boolean isPasswordChange = userDto.isPasswordChange();
			if (userDto.isLoginSuccess() && !userDto.isSystemDown()) {
				// Assign roles, securables and create user session
				assignRoles(userDto);
			}
			else{
				userDto = new UserDto();
				userDto.setLoginSuccess(false);
				userDto.setErrorMessage(ApplicationConstants.INVALID_CREDENTIALS);
				if (isPasswordChange) {
					userDto.setPasswordChange(isPasswordChange);
					userDto.setErrorMessage(ApplicationConstants.PWD_EXPIRED);
				}
				return userDto;
			}
		} else {
			userDto = new UserDto();
			userDto.setLoginSuccess(false);
			userDto.setErrorMessage(ApplicationConstants.INVALID_CREDENTIALS);
			return userDto;
		}
		
		userDto.setPwrdHash(ApplicationConstants.EMPTY_STRING);
		userDto.setSalt(ApplicationConstants.EMPTY_STRING);
		if (StringUtils.isBlank(userDto.getSystemMessage())) {
			userDto.setSystemMessage(ApplicationConstants.EMPTY_STRING);
		}
		
		if (userDto.isLoginSuccess() && !userDto.isSystemDown()) 
			{
		//filter response
		userDto.setFirstName(ApplicationConstants.EMPTY_STRING);
		userDto.setLastName(ApplicationConstants.EMPTY_STRING);
		//userDto.setEmail(ApplicationConstants.EMPTY_STRING);
		userDto.setPhone(ApplicationConstants.EMPTY_STRING);
		userDto.setSecurityAnswer1(ApplicationConstants.EMPTY_STRING);
		userDto.setSecurityAnswer2(ApplicationConstants.EMPTY_STRING);
		userDto.setSecurityAnswer3(ApplicationConstants.EMPTY_STRING);
		userDto.setSecurityQuestionId1(0);
		userDto.setSecurityQuestionId2(0);
		userDto.setSecurityQuestionId3(0);
			}
		
		return userDto;
	}


	public List<UserDto> verifyUserOktaCredentials(String acessToken) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
		logger.info("loginServiceImpl -> verifyUserOktaCredentials");
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String issuer = resource.getString("issuer");
		//CapsPayCache.securedTokenCache.clear();
        CapsPayOktaCache.securedTokenCache.put(acessToken, new Date().getTime()); 
        AccessTokenVerifier jwtVerifier = JwtVerifiers.accessTokenVerifierBuilder()
        		.setIssuer(issuer).setAudience("api://capspay")
        		.setConnectionTimeout(Duration.ofSeconds(1)) // defaults to 1000ms
        		.setRetryMaxElapsed(Duration.ofSeconds(1)) // defaults to 1000ms
        		.build();
        Jwt jwt = jwtVerifier.decode(acessToken);
        oktaExpireDate = jwt.getExpiresAt().toString();
        logger.info("oktaExpireDate in verifyUserOktaCredentials : " + oktaExpireDate );
        String oktaUserId = (String) jwt.getClaims().get("sub");
		commonDao.saveAPILog(methodName, "verifyUserOktaCredentials", "Verifying oktaUserid  : " + oktaUserId, null);
        List<String> usersList = loginDao.getCapsPayUserId(oktaUserId);
        List<UserDto> usersdataList = new ArrayList<UserDto>();
        UserDto userDto = new UserDto();
        int errorCount = 0;
        Boolean isInvoiceDataToFMS = environment.getProperty("INVOICE_SEND_TO_FMS") == null ? false: Boolean.parseBoolean(environment.getProperty("INVOICE_SEND_TO_FMS"));
        boolean queueStatus = environment.getProperty("QUEUE_ENABLED") == null ? false : Boolean.parseBoolean(environment.getProperty("QUEUE_ENABLED"));

		if(usersList!=null && usersList.size()>0) {
        	for (String ut : usersList) {
				userDto = loginDao.getUserByUserName(ut,oktaUserId);
			
			if (userDto == null) {
				errorCount = errorCount + 1;
				if (usersList.size() == errorCount) {
					throw new Exception("User not found");
				}
				continue;
			}
			userDto.setLoginSuccess(true);
    	
			SystemMessageDto systemMessageDto = loginDao.getSystemMessage();
		
			if (systemMessageDto != null && !systemMessageDto.getSystemMessage().isEmpty()) {
				userDto.setSystemMessage(systemMessageDto.getSystemMessage());
				userDto.setSystemDown(systemMessageDto.isSystemDown());
			}

			if (userDto.isSystemDown()) {
				userDto.setLoginSuccess(false);
			}

		// Assign roles, securables and create user session
			oktaAssignRoles(userDto);
			userDto.setSecuredToken(acessToken);
			userDto.setInvPushToFMS(isInvoiceDataToFMS);
			userDto.setQueueEnabled(queueStatus);
			usersdataList.add(userDto);
        	}
        }
        
        return usersdataList;
		
		}
		catch (Exception e) {
			commonDao.saveAPILog(methodName, "verifyUserOktaCredentials", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage(), null);
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public UserDto changePassword(ResetPasswordDto resetPasswordDetails) throws Exception {
		UserDto userDto = loginDao.getUserByUserName(resetPasswordDetails.getUserId(), null);
		
		if (userDto != null) {
			// Verify authentication- compare encrypted password with DB's encrypted password.
			userDto = validateUser(userDto, resetPasswordDetails.getCurrentPwrd(), true);
			
			if (userDto.isLoginSuccess() && !userDto.isSystemDown()) {
				
				if (resetPasswordDetails.isChangePwrd()) {
					// Check for history password. Password can't be same as last 10 passwords.					
					List<PasswordHistoryDto> pwrdHistoryList = userDao.getLoginPasswordHistory(userDto.getSecurityUserId());
					
					if (pwrdHistoryList != null
							&& !pwrdHistoryList.isEmpty()) {
						for (PasswordHistoryDto passwordHistoryDto : pwrdHistoryList) {
							if (passwordHistoryDto.getPwrdHash().equals(
									PasswordEncryptionService.getSHA512SecurePassword(resetPasswordDetails.getNewPwrd(), passwordHistoryDto.getSalt()))) {
								userDto.setLoginSuccess(false);
								userDto.setErrorMessage(ApplicationConstants.PWD_HISTORY_ERROR);
								break;
							}
						}
					}
				}
				
				if (userDto.isLoginSuccess()) {
					// Change password and set security questions if any
					
					User user = userDao.loadUserById(userDto.getSecurityUserId());
					
					// Change password
					if (resetPasswordDetails.isChangePwrd()) {
						user.setSalt(PasswordEncryptionService.getSalt());
						user.setPwrdHash(PasswordEncryptionService.getSHA512SecurePassword(resetPasswordDetails.getNewPwrd(), user.getSalt()));
					}
					
					// Change Security Questions
					if (resetPasswordDetails.isChangeSecurityQuestions()) {
						user.setSecurityAnswerSalt(PasswordEncryptionService.getSalt());
						user.setSecurityAnswer1(PasswordEncryptionService.getSHA512SecurePassword(resetPasswordDetails.getSecurityAnswer1(), user.getSecurityAnswerSalt()));
						user.setSecurityAnswer2(PasswordEncryptionService.getSHA512SecurePassword(resetPasswordDetails.getSecurityAnswer2(), user.getSecurityAnswerSalt()));
						user.setSecurityAnswer3(PasswordEncryptionService.getSHA512SecurePassword(resetPasswordDetails.getSecurityAnswer3(), user.getSecurityAnswerSalt()));
						user.setSecurityQuestionId1(resetPasswordDetails.getSecurityQuestionId1());
						user.setSecurityQuestionId2(resetPasswordDetails.getSecurityQuestionId2());
						user.setSecurityQuestionId3(resetPasswordDetails.getSecurityQuestionId3());
					}
					
					user.setUpdateCount(user.getUpdateCount() + 1);
					user.setUpdateDatetime(new Date());
					user.setLastPasswordUpdatedDate(new Date());
					user.setIsLocked(0);
					user.setNumOfFailedAttempts(0);
					user.setPasswordExpiryDate(null);
					user = userDao.saveOrUpdateUser(user);
					
					// Add new password to history table
					SecurityUserHistory securityUserHistory = new SecurityUserHistory();
					securityUserHistory.setSecurityUserHistoryId(null);
					securityUserHistory.setSecurityUserId(userDto.getSecurityUserId());
					securityUserHistory.setSalt(user.getSalt());
					securityUserHistory.setPwrd(user.getPwrdHash());
					securityUserHistory.setCreatedDateTime(new Date());
					userDao.saveSecurityUserHistory(securityUserHistory);
					
					// Assign roles, securables and create user session
					assignRoles(userDto);
				}
			}
		}
		return userDto;
	}
	
	@Override
	public List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() throws Exception {
		logger.info("LoginServiceImpl -> getSystemSecurityQuestionList");
		try {
			return loginDao.getSystemSecurityQuestionList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public SystemSecurityQuestionDto getSecurityQuestionsForUser(final String userId) throws Exception {
	
		logger.info("LoginServiceImpl -> getSecurityQuestionsForUser");
		try {
			// Get all 3 security questions set by user.
			List<SystemSecurityQuestionDto> userSecurityQuestionList =  loginDao.getSecurityQuestionsForUser(userId);
			
			if (userSecurityQuestionList != null && !userSecurityQuestionList.isEmpty()) {
				// if user has set the security questions, return one security questions randomly
				SecureRandom ran = new SecureRandom();
				return userSecurityQuestionList.get(ran.nextInt(3));
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return null;
	}
	
	@Override
	public boolean forgotPassword(ForgotPasswordDto forgotPasswordDto) throws Exception {
	    logger.info("LoginServiceImpl -> forgotPassword");
		UserDto userData = loginDao.forgotPassword(forgotPasswordDto.getUserId());
		User user = new User();
		
		if (userData != null) {
			// encrypt the security answer entered by user
			final String encryptedSecurityAnswer = PasswordEncryptionService.getSHA512SecurePassword(forgotPasswordDto.getSecurityAnswer(), userData.getSecurityAnswerSalt());
			Integer securityQuestion1 = forgotPasswordDto.getSecurityQuestionId();

			// compare with security answers setup by user 
			if ((userData.getSecurityQuestionId1() == securityQuestion1 && userData.getSecurityAnswer1().equals(encryptedSecurityAnswer)) || (userData.getSecurityQuestionId2() == securityQuestion1 && userData.getSecurityAnswer2().equals(encryptedSecurityAnswer)) || (userData.getSecurityQuestionId3() == securityQuestion1 && userData.getSecurityAnswer3().equals(encryptedSecurityAnswer))) {
				
				// generate one time password 
				final String otp = RandomStringUtils.random(10, true, true);
				
				// reset password using OTP
				userData.setSalt(PasswordEncryptionService.getSalt());
				userData.setPwrdHash(PasswordEncryptionService.getSHA512SecurePassword(otp, userData.getSalt()));
				userData.setDeleted(0);
				//userData.setUpdateDatetime(new Date());
				//userData.setUpdateCount(0);
				userData.setIsForgotPwdLinkExpired(1);
				org.springframework.beans.BeanUtils.copyProperties(userData, user);
				loginDao.forgetPassword(userData);
				
				// send one time password to user's email
				userService.sendResetPassword(user.getEmail(), ApplicationConstants.EMPTY_STRING, user.getUserId(), otp, user.getClientId(), forgotPasswordDto.getIsOktaExternal());
				// Deleting the crypto details by user
				try {
					userDao.deleteSysUserCryptoDetils(userData.getSecurityUserId());
				} catch (Exception e) {
					logger.error("delete crypto details failed");
				}
				return true;
			}
		}
		return false;
	}
	private UserDto validateUser(UserDto userDto, final String password, boolean isChangePassword) throws Exception {
		
		String userLoginType = environment.getProperty("USER_LOGIN_TYPE");
		
		if (StringUtils.isNotBlank(userLoginType) && (userDto.getClientId() != 0 && userLoginType.equals("1")) || (userDto.getClientId() == 0 && userLoginType.equals("2"))) {
			userDto.setErrorMessage(ApplicationConstants.INVALID_SERVER_LOGIN);
			return userDto;
		} 
		
		// Verify authentication- compare encrypted password with DB's encrypted password.
		if (userDto.getPwrdHash().equals(PasswordEncryptionService.getSHA512SecurePassword(password, userDto.getSalt()))) {
			userDto.setLoginSuccess(true);
			if (userDto.getIsLocked() == 1
					&& userDto.getPwrdLockedTime() < 30) {
				userDto.setLoginSuccess(false);
				userDto.setErrorMessage(ApplicationConstants.ACCOUNT_LOCKED);
			} else if (userDto.getPwrdResetTime() >= 4320) {
				// Password reset time is 3 day = 4320 minutes
				userDto.setLoginSuccess(false);
				userDto.setErrorMessage(ApplicationConstants.OTP_EXPIRED);
			} else if (!isChangePassword && (userDto.getLastPasswordUpdatedDate() == null
					|| userDto.getPasswordExpiryDate() != null
					|| (userDto.getIsEnforcePasswordExpire() == 1 && userDto.getLastPwdChangedDays() > 90))) {
				// all internal users are enforced to change the password every 90 days.
				userDto.setLoginSuccess(false);
				userDto.setPasswordChange(true);
				userDto.setErrorMessage(ApplicationConstants.PWD_EXPIRED);
				// If security questions are not set. Enforce users to set all 3 security questions.
				if (userDto.getSecurityQuestionId1() == 0
						|| userDto.getSecurityQuestionId2() == 0
						|| userDto.getSecurityQuestionId3() == 0) {
					userDto.setSetupSecurityQuestions(true);
				}
			} 
			
			SystemMessageDto systemMessageDto = loginDao.getSystemMessage();
			
			if (systemMessageDto != null && !systemMessageDto.getSystemMessage().isEmpty()) {
				userDto.setSystemMessage(systemMessageDto.getSystemMessage());
				userDto.setSystemDown(systemMessageDto.isSystemDown());
			}
			//loginDao.updateFailedAttempt(userDto.getUserId(), 0, userDto.getIsLocked());

		}  else {
			userDto.setLoginSuccess(false);
			userDto.setNumOfFailedAttempts(userDto.getNumOfFailedAttempts() + 1);
			if (userDto.getNumOfFailedAttempts() >= 5) {
				userDto.setIsLocked(1);
				userDto.setErrorMessage(ApplicationConstants.ACCOUNT_LOCKED);
			} else {
				userDto.setErrorMessage(ApplicationConstants.INVALID_CREDENTIALS);
			}
			loginDao.updateFailedAttempt(userDto.getUserId(), userDto.getNumOfFailedAttempts(), userDto.getIsLocked());
		}
		
		
		// clear password information
		userDto.setPwrdHash(ApplicationConstants.EMPTY_STRING);
		userDto.setSalt(ApplicationConstants.EMPTY_STRING);
		if (userDto.getSystemMessage() == null || StringUtils.isEmpty(userDto.getSystemMessage())) {
			userDto.setSystemMessage(ApplicationConstants.EMPTY_STRING);
		}	
		
		return userDto;
	}
	
	void assignRoles(UserDto userDto) throws Exception {
		List<Integer> securables = new ArrayList<Integer>();
		// Get Roles
		userDto.setUserRoles(loginDao.getRolesByUserName(userDto.getUserId()));
		
		if (userDto.getUserRoles() != null && !userDto.getUserRoles().isEmpty()) {
			userDto.setAdmin(userDto.getUserRoles().contains(ApplicationConstants.ADMIN));
		}
		List<UserSecurablesDto> userSecurables = loginDao.getSecurablesByUserName(userDto.getUserId());
		for(UserSecurablesDto userSecurablesDto: userSecurables) {
			securables.add(userSecurablesDto.getSecurableId());
		}
		// Get Securables
		userDto.setUserSecurables(userSecurables);
		userDto.setSecurables(securables);
		userDto.setSecuredToken(PasswordEncryptionService.getSHA512SecurePassword(RandomStringUtils.random(10, true, true), PasswordEncryptionService.getSalt()));
		
		CapsPayCache.securedTokenCache.put(userDto.getSecuredToken(), new Date().getTime());
	}
	
	void oktaAssignRoles(UserDto userDto) throws Exception {
		// Get Roles
		List<Integer> securables = new ArrayList<Integer>();
		List<UserSecurablesDto> userSecurables = loginDao.getSecurablesByUserName(userDto.getUserId());
		userDto.setUserRoles(loginDao.getRolesByUserName(userDto.getUserId()));
		
		for(UserSecurablesDto userSecurablesDto: userSecurables) {
			securables.add(userSecurablesDto.getSecurableId());
		}
		// Get Securables
		userDto.setUserSecurables(userSecurables);
		userDto.setSecurables(securables);
		
		if (userDto.getUserRoles() != null && !userDto.getUserRoles().isEmpty()) {
			userDto.setAdmin(userDto.getUserRoles().contains(ApplicationConstants.ADMIN));
		}
		// Get Securables
		userDto.setUserSecurables(loginDao.getSecurablesByUserName(userDto.getUserId()));
	}


	@Override
	public UserDto getUserByUserName(String userId, String email) {
		UserDto userDto = loginDao.getUserByUserName(userId, email);
		return userDto;
	}
	
	@Override
	public List<Integer> getUserSecurables(String userId) {
		List<Integer> securables = new ArrayList<>();
		List<UserSecurablesDto> userSecurables = loginDao.getSecurablesByUserName(userId);
		for(UserSecurablesDto userSecurablesDto: userSecurables) {
			securables.add(userSecurablesDto.getSecurableId());
		}
		return securables;
	}

	@Override
	public void updateLastLoginTime(Integer securityUserId) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		logger.info("LoginServiceImpl -> updateLastLoginTime");
		commonDao.saveAPILog(methodName, "Updating Last Login DateTime", "LoginServiceImpl -> updateLastLoginTime for User - " +securityUserId,securityUserId+"1");
		User user = commonDao.getEntityById(User.class,securityUserId);
		user.setLastLoginTime(new Date());
		userDao.saveOrUpdateUser(user);
		commonDao.saveAPILog(methodName, "Updating Last Login DateTime", "LoginServiceImpl -> updateLastLoginTime for User - " +securityUserId,securityUserId+"2");
	}
}
