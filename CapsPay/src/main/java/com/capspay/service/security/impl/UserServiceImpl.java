package com.capspay.service.security.impl;

import java.net.URLDecoder;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.concurrent.CompletableFuture;


import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import org.apache.commons.lang3.RandomStringUtils;

import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.login.LoginDao;
import com.capspay.dao.security.RedisDAO;
import com.capspay.dao.security.SysSecurityRoleSecurableAPIURLDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dto.security.ClientUserEmailDto;
import com.capspay.dto.security.CryptoAESDetailsVO;
import com.capspay.dto.security.RoleMappingDto;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.URLInfoDTO;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.UserRolesMappingDto;
import com.capspay.dto.security.UserSecurablesDto;
import com.capspay.model.security.User;
import com.capspay.model.security.UserRolesMapping;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.security.UserService;
import com.capspay.utils.AES;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;
import com.capspay.utils.PasswordEncryptionService;

/**
 * @author apuppala
 *
 */
@Service(value = "userService")
@Transactional
public class UserServiceImpl extends ConcurrencyControllServiceUtility implements UserService {

	private static final Logger logger = LoggerFactory.getLogger(UserServiceImpl.class);

	private static final String SECRET_STRING = "test";
	
	@Autowired
	UserDao userDao;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	RedisDAO redisDao;
	
	@Autowired
	LoginDao loginDao;
	
	@Autowired
	SysSecurityRoleSecurableAPIURLDao sysSecurityRoleSecurableAPIURLDao;
	
	@Autowired
	ProjectDao projectDao;

	@Autowired
	CommonDao commonDao;
	
	/**
	 * To get User List
	 * @throws Exception
	 */
	@Override
	public List<UserDto> getUserList(Integer isShowClientUser, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filter) throws Exception {
		logger.info("UserServiceImpl -> getUserList");
		try {
			if (sortColumn == null || sortOrder.isEmpty()) {
				sortColumn = "userId";
			}
			if (sortOrder == null || sortOrder.isEmpty()) {
				sortOrder = "ASC";
			}
			if (filter != null) {
				StringBuilder filterParams = getFilterParams(filter);
				filter = filterParams.toString();
			}
			return userDao.getUserList(isShowClientUser, startIndex, pageSize, sortColumn + " " + sortOrder, filter);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * To get Role List for Users
	 * @throws Exception 
	 */
	@Override
	public List<RoleMappingDto> getUserRoleList(Integer securityUserId) throws Exception {
		logger.info("UserServiceImpl -> getUserRoleList");
		try {
			return userDao.getUserRoleList(securityUserId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	/**
	 * To save/update User with Roles 
	 * @throws Exception
	 */
	@Override
	public SecurityUserDto saveOrUpdateUserRoles(SecurityUserDto securityUserDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		logger.info("UserServiceImpl -> saveOrUpdateUserRoles for email : " + securityUserDto.getEmail());
		commonDao.saveAPILog(methodName,"User roles", "UserServiceImpl -> saveOrUpdateUserRoles for email : " + securityUserDto.getEmail(),securityUserDto.getUpdateUser()+"");
		User user = new User();
		Integer existingUser = 0;
		String otp = null;
		try {
			if (securityUserDto.getUserId().length() > 0) {
				existingUser = userDao.checkUniqueUser(securityUserDto.getUserId(), CommonUtil.nullCheck(securityUserDto.getSecurityUserId()));
				// Duplicate Check
				if (existingUser > 0 && CommonUtil.nullCheck(securityUserDto.getDeleted()) != 1 && CommonUtil.nullCheck(securityUserDto.getIsResetPwrd()) != 1) {
					securityUserDto.setMessage("The userid " + securityUserDto.getUserId() + " already exists - cannot have duplicates.");
					securityUserDto.setUpdateCount(-1);
					commonDao.saveAPILog(methodName,"duplicate check", "duplicate check for email : " + securityUserDto.getEmail(),securityUserDto.getUpdateUser()+"");
					return securityUserDto;
				}
			}
			// concurrency
			if (securityUserDto.getSecurityUserId() != null && securityUserDto.getSecurityUserId() > 0) {
				user = getEntityById(User.class, securityUserDto.getSecurityUserId());
				checkConcurrencyControl(user.getUpdateCount(), securityUserDto.getUpdateCount());
				securityUserDto.setSalt(user.getSalt());
				securityUserDto.setPwrdHash(user.getPwrdHash());
				securityUserDto.setLastPasswordUpdatedDate(user.getLastPasswordUpdatedDate());
				
				securityUserDto.setSecurityQuestionId1(user.getSecurityQuestionId1());
				securityUserDto.setSecurityQuestionId2(user.getSecurityQuestionId2());
				securityUserDto.setSecurityQuestionId3(user.getSecurityQuestionId3());
				
				securityUserDto.setSecurityAnswerSalt(user.getSecurityAnswerSalt());
				securityUserDto.setSecurityAnswer1(user.getSecurityAnswer1());
				securityUserDto.setSecurityAnswer2(user.getSecurityAnswer2());
				securityUserDto.setSecurityAnswer3(user.getSecurityAnswer3());
			}
			if (securityUserDto.getIsResetPwrd() == null) {
				securityUserDto.setIsResetPwrd(0);
			}
			if (securityUserDto.getSecurityUserId() == null || securityUserDto.getSecurityUserId() == 0 || securityUserDto.getIsResetPwrd() == 1) {
				otp = RandomStringUtils.random(10, true, true);
			}
			
			if (securityUserDto.getIsResetPwrd() == 0) {
				BeanUtils.copyProperties(securityUserDto, user);
			}
			
			user.setUpdateDatetime(new Date());
			user.setIsSupervisorFlag(0);
			user.setNumOfFailedAttempts(0);
			user.setIsInternalOps(0);
			user.setIsLocked(0);
			user.setSupervisorUserKey(0);
			
			if (user.getClientId() == null || user.getClientId() == 0) {
				user.setClientId(null);
			}
			if (user.getProjectId() == null || user.getProjectId() == 0) {
				user.setProjectId(null);
			}
			if (user.getOfficeId() == null || user.getOfficeId() == 0) {
				user.setOfficeId(null);
			}
			// reset password
			if (securityUserDto.getIsResetPwrd() == 1) {
				user.setSecurityUserId(securityUserDto.getSecurityUserId());
				user.setUpdateUser(securityUserDto.getUpdateUser());
				user.setSalt(PasswordEncryptionService.getSalt());
				user.setPasswordExpiryDate(new Date());
				user.setPwrdHash(PasswordEncryptionService.getSHA512SecurePassword(otp, user.getSalt()));
				user.setUpdateCount(securityUserDto.getUpdateCount());
				userDao.resetPassword(user);
				commonDao.saveAPILog(methodName,"reset", "after resetting passsword for email : " + securityUserDto.getEmail(),securityUserDto.getUpdateUser()+"");
			} else {
				// save/Update
				if (user.getDeleted() != 1) {
					if (securityUserDto.getSecurityUserId() == null || securityUserDto.getSecurityUserId() <= 0) {
						user.setSecurityUserId(null);
						user.setUpdateCount(0);
						// set salt and encrypted password
						user.setSalt(PasswordEncryptionService.getSalt());
						user.setPwrdHash(PasswordEncryptionService.getSHA512SecurePassword(otp, user.getSalt()));
					} else {
						user.setUpdateCount(securityUserDto.getUpdateCount() + 1);
//						userDao.updateUser(securityUserDto);
					}
					user = userDao.saveOrUpdateUser(user);
					commonDao.saveAPILog(methodName,"save", "after saving user for email : " + securityUserDto.getEmail(),securityUserDto.getUpdateUser()+"");
				}
				if (user.getDeleted() != null &&user.getDeleted() == 1) {
					userDao.deleteUserRoles(user.getSecurityUserId());
					commonDao.saveAPILog(methodName,"delete", "after deleteing Roles for email : " + securityUserDto.getEmail(),securityUserDto.getUpdateUser()+"");
				} else if (securityUserDto.getUserRolesMappingDtoList() != null && !securityUserDto.getUserRolesMappingDtoList().isEmpty()) {
					for (UserRolesMappingDto userRolesMappingDto : securityUserDto.getUserRolesMappingDtoList()) {
						UserRolesMapping userRolesMapping = new UserRolesMapping();
						BeanUtils.copyProperties(userRolesMappingDto, userRolesMapping);
						
						if (userRolesMappingDto.getSecurityUserRoleId() == null || userRolesMappingDto.getSecurityUserRoleId() < 1) {
							userRolesMapping.setSecurityUserRoleId(null);
						}
						userRolesMapping.setSecurityUserId(user.getSecurityUserId());
						userRolesMapping.setUpdateDatetime(user.getUpdateDatetime());
						userRolesMapping.setRoleDeleted(userRolesMappingDto.getDeleted());
						userRolesMapping = userDao.saveOrUpdateUserRolesMapping(userRolesMapping);
						commonDao.saveAPILog(methodName,"role mapping", "after role mapping for email : " + securityUserDto.getEmail(),securityUserDto.getUpdateUser()+"");
					}
				}
			}

			if(!securityUserDto.getIsDataMigration()){
				if (securityUserDto.getIsExternalUser() == 1  && CommonUtil.nullCheck(securityUserDto.getSecurityUserId()) == 0) {
					sendMailForExternalUser(securityUserDto.getUserId(), securityUserDto.getClientId(), securityUserDto.getProjectId(), securityUserDto.getEmail());
					commonDao.saveAPILog(methodName,"ext mail", "after sendig external email for email : " + securityUserDto.getEmail(),securityUserDto.getUpdateUser()+"");
				}
				// Sending OTP mail
				if (otp != null) {
					sendResetPassword(securityUserDto.getEmail(), ApplicationConstants.EMPTY_STRING, securityUserDto.getUserId(), otp, securityUserDto.getClientId(), securityUserDto.getIsOktaExternal());
					commonDao.saveAPILog(methodName,"otp mail", "after sendig OTP email for email : " + securityUserDto.getEmail(),securityUserDto.getUpdateUser()+"");
				}
			}

			BeanUtils.copyProperties(user, securityUserDto);
			
			return securityUserDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName,"Exception","Adding user roles failed for email : "+securityUserDto.getEmail()+" because " + ExceptionUtils.getStackTrace(e),securityUserDto.getUpdateUser()+"");
			throw e;
		}
	}
	
	
	
	private void sendMailForExternalUser(String userId, Integer clientId, Integer projectId, String ccAddresses) {
		
		logger.info("UserServiceImpl -> sendMailForExternalUser");
		ClientUserEmailDto clientEmail = new ClientUserEmailDto();
		clientEmail = userDao.getclientUserEmail(projectId);
		String toAddresses = clientEmail.getClientEmail().replace(',', ';');
		
		String subject = "CapsPay userid for Client: " + clientEmail.getClientName() + ", Job: " + clientEmail.getProjectName();
		
		String message = "Client: " + clientEmail.getClientName() + " has created a CapsPay userid for you to use for Job: " + clientEmail.getProjectName() +" \n" +
							"The userid is: " + userId +" \n" + "\n" + "You will receive one time password in a separate email.";
		
		emailService.sendEmail(toAddresses, ccAddresses, subject, message);
		
	}
	
	@Override
	public void sendMailForForgotPassword(UserDto userDto, String email, String url, String userId) throws Exception {
		logger.info("UserServiceImpl -> sendMailForForgotPassword");
		String str = userId + "#" + email + "#"+ Calendar.getInstance().getTimeInMillis() ;
		String secret = String.valueOf(AES.generateKey(128).getEncoded());
		str = AES.encrypt(str, secret);
		//str = AES.encrypt(str, AES.generateKey(128).getEncoded().toString());
		url = url.split("CapsPay")[0]+"CapsPay/forgotPassword.jsp";
		String subject = "Reset Password Link for CapsPay";
		String encodeURL = URLEncoder.encode(str, StandardCharsets.UTF_8.displayName());
		String encryptedStr = encodeURL;
		encodeURL = url+ "?"+encodeURL;
		String userName = userDto.getFirstName();
		if( userName == null || userName.isEmpty()) {
			userName = userId;
		}
		String message = "Dear "+ userName +","
				+"\n \n Please use below link to reset your password \n" +
				" \n" + encodeURL + "\n \n" +
				"Please note, the above reset password link will expire after 72 hours. For Support assistance, contact capspaysupport@capspayroll.com";
		emailService.sendEmail(email, null, subject, message);

		userDao.updateForgotPwdLinkExpired(0, userId);
		CryptoAESDetailsVO cryptoAESDetailsVO = new CryptoAESDetailsVO();
		cryptoAESDetailsVO.setKeyValue(URLDecoder.decode(encryptedStr, "UTF-8"));
		cryptoAESDetailsVO.setKeySalt(secret);
		cryptoAESDetailsVO.setSysSecurityuserId(userDto.getSecurityUserId());
		userDao.savePasswordDetails(cryptoAESDetailsVO);
	}
	
	@Override
	public UserDto getUserByUserName(String userId, String email) {
		return loginDao.getUserByUserName(userId, email);
	}

	@Override
	public void sendResetPassword(String toAddresses, String ccAddresses, String userId, String oneTimePassword, Integer clientId, Integer isOktaExternal) {
		String message = "";
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String applicationURL = resource.getString("applicationURL");
		String environmentName = resource.getString("serverEnvironment");

		if (clientId != null || isOktaExternal == 1) {
			if(environmentName != null && (environmentName.equalsIgnoreCase("TEST") ||
					environmentName.equalsIgnoreCase("DEV")||
					environmentName.equalsIgnoreCase("STAGE")||
					environmentName.equalsIgnoreCase("UAT"))){
				applicationURL = applicationURL+"index.jsp";
			}else{
				applicationURL = resource.getString("applicationURLExt");
			}

			message = "User Name : " + userId + " \n " +"Password : "+ oneTimePassword +" \n" + "\n"
						+ "URL : " + applicationURL +" \n" + "\n"
					 + "Please note, the temporary password above will expire after 72 hours. For support assistance, contact capspaysupport@capspayroll.com .";
			emailService.sendEmail(toAddresses, ccAddresses, ApplicationConstants.OTP, message);
		} else {
			if (toAddresses.toLowerCase().contains("capspayroll.com") || toAddresses.toLowerCase().contains("castandcrew.com")) {
				message = "Your userId is " + toAddresses.toLowerCase() + " \n" +"\n"
						+ "URL : " + applicationURL +" \n" + "\n"
						+ "Your password will be windows authentication password. For support assistance, contact capspaysupport@capspayroll.com." ;
				emailService.sendEmail(toAddresses, ccAddresses, ApplicationConstants.SUBJECT, message);
			}
		}
	}
	
	@Override
	public void deleteProjectUser(Integer projectId, Integer updateUser) {
		logger.info("UserServiceImpl -> deleteProjectUser");
		userDao.deleteProjectUser(projectId, updateUser);
	}
	
	private StringBuilder getFilterParams(String filterParam) {

		StringBuilder filterParams = new StringBuilder();
		if (filterParam != null && !filterParam.isEmpty()) {
			List<Filter> filterList = JsonUtil.getJsonFilterObject(filterParam);
			for (Filter filter : filterList) {
				if ("userId".equals(filter.getProperty())) {
					filterParams.append(" AND userId LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("lastName".equals(filter.getProperty())) {
					filterParams.append(" AND lastName LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("firstName".equals(filter.getProperty())) {
					filterParams.append(" AND firstName LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("email".equals(filter.getProperty())) {
					filterParams.append(" AND email LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("clientName".equals(filter.getProperty())) {
					filterParams.append(" AND clientName LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("projectName".equals(filter.getProperty())) {
					filterParams.append(" AND projectName LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("isActive".equals(filter.getProperty())) {
					filterParams.append(" AND isActive LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("isClientCoordinator".equals(filter.getProperty())) {
					filterParams.append(" AND isClientCoordinator LIKE '%" ).append(filter.getValue()).append("%'");
				}
			}
		} else {
			filterParams.append(" AND 1 = 1 ");
		}

		return filterParams;
	}
	
	@Override
	public boolean getUserSecurityAccess(Integer securityUserId) {
		List<String> roles = userDao.getUserRoleNames(securityUserId);
		if(roles != null && roles.contains(ApplicationConstants.SECURITY_ROLE)) {
			return true;
		}
		return false;
	}
	
	@Override
	public boolean authorizeUser(List<Integer> securables, String URL, Integer userId)throws Exception {
		return sysSecurityRoleSecurableAPIURLDao.authorizeUser(securables, URL, userId);
	}
	
	
	@Override
	public Boolean checkAccessToAPI(String key)throws Exception {
		boolean keyStatus = redisDao.hasKey(key);
		if(keyStatus) {
			String value = redisDao.getValueByKey(key);
			if(value.equals("true")) {
				return true;
			}
			return false;
		} else {
			logger.info("Key "+key+", not present in redis");
			return null;
		}
	}
	
	//Loading data to Redis
	@Override
	public void updateRedisDataBySecurable(UserDto userDto) throws Exception {
		List<Integer> securables = new ArrayList<Integer>();
		List<UserSecurablesDto> userSecurables = loginDao.getSecurablesByUserName(userDto.getUserId());
		for(UserSecurablesDto userSecurablesDto: userSecurables) {
			securables.add(userSecurablesDto.getSecurableId());
		}
		List<URLInfoDTO> urlInfoDTOs =  sysSecurityRoleSecurableAPIURLDao.getUserURLInfoBySecurable(securables);
		redisDao.insertBulkForURL(urlInfoDTOs, userDto.getUserId());
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void updateRedisDataBySecurableWhenRolesUpdate(SecurityUserDto userDto) throws Exception {
		CompletableFuture.runAsync(() -> {
			try {
				List<URLInfoDTO> urlInfoDTOs =  sysSecurityRoleSecurableAPIURLDao.getUserURLInfoBySecurable(userDto.getSecurables());
				redisDao.insertBulkForURL(urlInfoDTOs, userDto.getUserId());
			} catch (Exception e) {
				System.out.println("Error occurred while updating roles");
			}
			
		});
		
	}
	
	@Override
	public boolean checkAuthorizationForGtnRpt(String userId, String shortURL) throws Exception {
		UserDto userDto = userDao.checkUserAdmin(userId);
		Boolean status = false;
		if(userDto == null) {
			return false;
		}
		if(userDto.isAdmin()) {
			return true;
		} else {
			userDto.setUserId(userId);
			int urlId = URLDetails.getUrlIdByURL(shortURL);
			// Checking Access from Redis
			String key = userId + "_" + urlId;
			status = this.checkAccessToAPI(key);
			if(status == null) {
				CompletableFuture.runAsync(() -> {
					try {
						this.updateRedisDataBySecurable(userDto);
					} catch (Exception e) {
						System.out.println("Error occurred while upload roles into redis");
					}
					
				});
				
				// Checking access for API after new data from Redis
				status = checkAuthorizationFromDB(userId, shortURL);
				//this.checkAccessToAPI(key);
			}
		}

		if(status ==null) {
			return false;
		}
		return status;

	}

	@Override
	public boolean checkAuthorizationFromDB(String userId, String shortURL) throws Exception {
		//Why it is pending request
		UserDto userDto = userDao.checkUserAdmin(userId);
		if(userDto == null) {
			return false;
		}
		if(userDto.isAdmin() == true) {
			return true;
		}
		Boolean status = false;
		List<Integer> securables = new ArrayList<Integer>();
		List<UserSecurablesDto> userSecurables = loginDao.getSecurablesByUserName(userId );
		for(UserSecurablesDto userSecurablesDto: userSecurables) {
			securables.add(userSecurablesDto.getSecurableId());
		}
		status = this.authorizeUser(securables, shortURL, userDto.getSecurityUserId());

		return status;

	}
	@Override
	public void deleteAllKeys() throws Exception {
		redisDao.deleteAllKeys();
	}
	

	//Loading data to Redis
	@Override
	public String updateRedisDataForURLConst(String url) throws Exception {
		boolean keyStatus = redisDao.hasKey(url);
		if(!keyStatus) {
			List<URLInfoDTO> urlInfoDTOs = sysSecurityRoleSecurableAPIURLDao.getUserURLInfo();
			redisDao.insertBulk(urlInfoDTOs);
		} 
		return redisDao.getValueByKey(url);
	}
	
	@Override
	public void loadRedisDataForURLConst(String url) throws Exception {
		boolean keyStatus = redisDao.hasKey(url);
		if(!keyStatus) {
			List<URLInfoDTO> urlInfoDTOs = sysSecurityRoleSecurableAPIURLDao.getUserURLInfo();
			redisDao.insertBulk(urlInfoDTOs);
		} 
	}
	
	@Override
	public CryptoAESDetailsVO getPwdDetils(String keyValue) {
		return userDao.getPwdDetils(keyValue);
	}
	
	@Override
	public UserDto getUserDetailsById(Integer userId) throws Exception {
		UserDto userDto = new UserDto();
		User user = getEntityById(User.class, userId);
		BeanUtils.copyProperties(user, userDto);
		return userDto;
	}
		
	@Override
	public Integer isExternalUser(Integer securityUserId, Integer clientId, Integer projectId) throws Exception {
		Integer isExternalUser;
		if(clientId==null && projectId!=null){
			Map<String, Object> clientDetails = projectDao.getClientDetailsByProjectId(projectId);
			if (clientDetails != null && clientDetails.size() > 0) {
				clientId = (Integer) clientDetails.get("clientId");
			}
		}

		isExternalUser = userDao.isExternalUser(securityUserId, clientId, projectId);
		if(isExternalUser == null){
			throw new Exception("Invalid User");
		}
		return CommonUtil.nullCheck(isExternalUser);
	}

	@Override
	public String getUserNameByUserId(Integer securityUserId) throws Exception {
		String userName = null;
		userName = userDao.getUserNameByUserId(securityUserId);
		return userName;
	}

	public List<Map<String, Object>> getUserDetails(Integer clientId, String email) throws Exception {
		logger.info("UserServiceImpl -> getUserDetails clientId : "+clientId+" email : "+email);
		return userDao.getUserDetails(clientId, email);
	}
}
