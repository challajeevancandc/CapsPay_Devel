package com.capspay.service.security.impl;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.apache.commons.lang.RandomStringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.security.UserDao;
import com.capspay.dto.security.RoleMappingDto;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.UserRolesMappingDto;
import com.capspay.model.security.User;
import com.capspay.model.security.UserRolesMapping;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.security.UserService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;

/**
 * @author apuppala
 *
 */
@Service(value = "userService")
@Transactional
public class UserServiceImpl extends ConcurrencyControllServiceUtility implements UserService {

	private static final Logger logger = LoggerFactory.getLogger(UserServiceImpl.class);
	
	@Autowired
	UserDao userDao;
	
	@Autowired
	EmailService emailService;
	
	/**
	 * To get User List
	 * @throws Exception
	 */
	@Override
	public List<UserDto> getUserList(Integer isShowClientUser) throws Exception {
		logger.info("UserServiceImpl -> getUserList");
		try {
			if(isShowClientUser == null){
				isShowClientUser = 0;
			}
			return userDao.getUserList(isShowClientUser);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * To get Role List for Users
	 * @throws Exception
	 */
	@Override
	public List<RoleMappingDto> getUserRoleList(Long securityUserId) throws Exception {
		logger.info("UserServiceImpl -> getUserRoleList");
		try {
			return userDao.getUserRoleList(securityUserId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	/**
	 * To save/update User with Roles 
	 * @throws Exception
	 */
	@Override
	public SecurityUserDto saveOrUpdateUserRoles(SecurityUserDto securityUserDto) throws Exception {
		logger.info("UserServiceImpl -> saveOrUpdateUserRoles");
		User user = new User();
		Integer existingUser = 0;
		String otp = null;
		try {
			if (securityUserDto.getUserId().length() > 0) {
				existingUser = userDao.checkUniqueUser(securityUserDto.getUserId());
			}
			// concurrency
			if (securityUserDto.getSecurityUserId() != null && securityUserDto.getSecurityUserId() > 0) {
				user = getEntityById(User.class, securityUserDto.getSecurityUserId());
				checkConcurrencyControl(user.getUpdateCount(), securityUserDto.getUpdateCount());
			}
			if (securityUserDto.getIsResetPassword() == null) {
				securityUserDto.setIsResetPassword(0);
			}
			if (securityUserDto.getSecurityUserId() == null || securityUserDto.getSecurityUserId() == 0 || securityUserDto.getIsResetPassword() == 1) {
				otp = RandomStringUtils.random(10, true, true);
			}
			// reset password
			if (securityUserDto.getIsResetPassword() == 1) {
				user.setSecurityUserId(securityUserDto.getSecurityUserId());
				user.setUpdateUser(securityUserDto.getUpdateUser());
				user.setSalt(getSalt());
				user.setPasswordExpiryDate(new Date());
				user.setPasswordHash(getSHA512SecurePassword(otp, user.getSalt()));
				user.setUpdateCount(securityUserDto.getUpdateCount());
				userDao.resetPassword(user);
			} else {
				// Duplicate Check
				if (existingUser > 0 && securityUserDto.getSecurityUserId() == null) {
					securityUserDto.setMessage("The userid " + securityUserDto.getUserId() + " already exists - cannot have duplicates.");
					securityUserDto.setUpdateCount(-1);
				}
				BeanUtils.copyProperties(securityUserDto, user);
				user.setUpdateDatetime(new Date());
				user.setIsSupervisorFlag(0);
				user.setNumOfFailedAttempts(0);
				user.setIsInternalOps(0);
				user.setIsLocked(0);
				user.setSupervisorUserKey(0);
				user.setPhone("");
				if (user.getClientId()== null || user.getClientId() == 0) {
					user.setClientId(null);
				}
				if (user.getProjectId() == null || user.getProjectId() == 0) {
					user.setProjectId(null);
				}
				if (user.getOfficeId() == null || user.getOfficeId() == 0) {
					user.setOfficeId(null);
				}
				// save/Update
				if (user.getDeleted() != 1) {
					if (securityUserDto.getSecurityUserId() == null || securityUserDto.getSecurityUserId() <= 0) {
						user.setSecurityUserId(null);
						user.setUpdateCount(0);
						user.setSalt(getSalt());
						user.setPasswordHash(getSHA512SecurePassword(otp, user.getSalt()));
					} else {
						user.setUpdateCount(securityUserDto.getUpdateCount() + 1);
					}
					user = userDao.saveOrUpdateUser(user);
				}
				if (user.getDeleted() == 1) {
					userDao.deleteUserRoles(user.getSecurityUserId());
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
					}
				}
			}
			// Sending mail
			if (otp != null) {
				sendResetPassword(securityUserDto.getEmail(), ApplicationConstants.EMPTY_STRING, securityUserDto.getUserId(), otp);
			}

			BeanUtils.copyProperties(user, securityUserDto);
			return securityUserDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public void sendResetPassword(String toAddresses,  String ccAddresses, String userId, String oneTimePassword) {

		String message = "One Time Password for user -  " + userId + " : " + oneTimePassword +" \n" + "\n"
				 + "Please note, the temporary password above will expire after 72 hours. For support assistance, contact capspaysupport@capspayroll.com .";
		
		emailService.sendEmail(toAddresses, ccAddresses, ApplicationConstants.OTP, message);
		
	}

	private String getSHA512SecurePassword(String passwordToHash, String salt) {
		String generatedPassword = null;
		try {
			MessageDigest md = MessageDigest.getInstance("SHA-512");
			md.update(salt.getBytes());
			byte[] bytes = md.digest(passwordToHash.getBytes());
			StringBuilder sb = new StringBuilder();
			for (int i = 0; i < bytes.length; i++) {
				sb.append(Integer.toString((bytes[i] & 0xff) + 0x100, 16).substring(1));
			}
			generatedPassword = sb.toString();
		} catch (NoSuchAlgorithmException e) {
			e.printStackTrace();
		}
		return generatedPassword;
	}

	private String getSalt() throws NoSuchAlgorithmException {
        SecureRandom sr = SecureRandom.getInstance("SHA1PRNG");
        byte[] salt = new byte[64];
        sr.nextBytes(salt);
        return salt.toString();
    }
}
