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
import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.UserDto;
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
	public List<UserDto> getUserList() throws Exception {
		logger.info("UserServiceImpl -> getUserList");
		try {
			return userDao.getUserList();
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
	public List<RoleDto> getUserRoleList(Long securityUserId) throws Exception {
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
	public UserRolesMappingDto saveOrUpdateUserRoles(UserRolesMappingDto userRolesMappingDto) throws Exception {
		logger.info("UserServiceImpl -> saveOrUpdateUserRoles");
		User user = new User(); 
		Integer existingUser = 0 ;
		try {
			if (userRolesMappingDto.getUserDtoList().getSecurityUserId() != null && userRolesMappingDto.getUserDtoList().getSecurityUserId() > 0) {
				user = getEntityById(User.class, userRolesMappingDto.getUserDtoList().getSecurityUserId());
				checkConcurrencyControl( user.getUpdateCount(), userRolesMappingDto.getUserDtoList().getUpdateCount());
			}
			BeanUtils.copyProperties(userRolesMappingDto.getUserDtoList(), user);
			if (userRolesMappingDto.getUserDtoList().getSecurityUserId() == null || userRolesMappingDto.getUserDtoList().getSecurityUserId() <=0 ) {
				user.setSecurityUserId(null);
				user.setUpdateCount(0);
			} else {
				user.setUpdateCount(userRolesMappingDto.getUserDtoList().getUpdateCount() + 1);
			}
			user.setUpdateDatetime(new Date());
			if(userRolesMappingDto.getUserDtoList().getUserId().length() > 0) {
				existingUser = userDao.checkUniqueUser(userRolesMappingDto.getUserDtoList().getUserId());
				if (existingUser > 0) {
					userRolesMappingDto.setErrorMessage("The userid "+userRolesMappingDto.getUserDtoList().getUserId()+" already exists - cannot have duplicates.");
					userRolesMappingDto.setUpdateCount(-1);
				} else {
					user = userDao.saveOrUpdateUser(user);
					UserRolesMapping userRolesMapping = new UserRolesMapping();
					if (userRolesMappingDto.getUserDtoList() != null && userRolesMappingDto.getRoleDtoList() != null) {
						if (userRolesMappingDto.getSecurityUserRoleId() == null || userRolesMappingDto.getSecurityUserRoleId() <=0) {
							userRolesMappingDto.setSecurityUserRoleId(null);
						}
						userRolesMappingDto.setDeleted(user.getDeleted());
						userRolesMappingDto.setSecurityRoleId(userRolesMappingDto.getRoleDtoList().getSecurityRoleId());
						userRolesMappingDto.setSecurityUserId(user.getSecurityUserId());
						userRolesMappingDto.setUpdateCount(user.getUpdateCount());
						userRolesMappingDto.setUpdateUser(user.getUpdateUser());
						userRolesMappingDto.setUpdateDatetime(user.getUpdateDatetime());
						BeanUtils.copyProperties(userRolesMappingDto, userRolesMapping);
						userDao.saveOrUpdateUserRolesMapping(userRolesMapping);
						BeanUtils.copyProperties(userRolesMapping, userRolesMappingDto);
					}
				}
			}
			return userRolesMappingDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

}
