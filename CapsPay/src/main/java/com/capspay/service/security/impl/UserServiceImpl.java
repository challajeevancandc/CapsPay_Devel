package com.capspay.service.security.impl;

import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.security.UserDao;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.RoleMappingDto;
import com.capspay.dto.security.UserRolesMappingDto;
import com.capspay.model.security.User;
import com.capspay.model.security.UserRolesMapping;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.security.UserService;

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
		Integer existingUser = 0 ;
		try {
			if (securityUserDto.getSecurityUserId() != null && securityUserDto.getSecurityUserId() > 0) {
				user = getEntityById(User.class, securityUserDto.getSecurityUserId());
				checkConcurrencyControl(user.getUpdateCount(), securityUserDto.getUpdateCount());
			}
			BeanUtils.copyProperties(securityUserDto, user);

			if (securityUserDto.getSecurityUserId() == null || securityUserDto.getSecurityUserId() <= 0) {
				user.setSecurityUserId(null);
				user.setUpdateCount(0);
			} else {
				user.setUpdateCount(securityUserDto.getUpdateCount() + 1);
			}
			user.setUpdateDatetime(new Date());
			user.setIsSupervisorFlag(0);
			user.setNumOfFailedAttempts(0);
			user.setIsInternalOps(0);
			user.setIsLocked(0);
			user.setSupervisorUserKey(0);
			user.setPhone("");
			if (securityUserDto.getUserId().length() > 0) {
				existingUser = userDao.checkUniqueUser(securityUserDto.getUserId());
			}
			if (existingUser > 0 && securityUserDto.getSecurityUserId() == null) {
				securityUserDto.setMessage("The userid " + securityUserDto.getUserId() + " already exists - cannot have duplicates.");
				securityUserDto.setUpdateCount(-1);
			} else {
				user = userDao.saveOrUpdateUser(user);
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
			BeanUtils.copyProperties(user, securityUserDto);
			return securityUserDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
}
