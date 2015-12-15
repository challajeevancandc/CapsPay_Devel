package com.capspay.controller.security;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.security.RoleMappingDto;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.service.security.UserService;

/**
 * @author apuppala
 *
 */
@RestController
public class UserController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(UserController.class);
	
	@Autowired
	UserService userService;
	
	/**
	 * To get User List
	 * @throws Exception
	 */
	@RequestMapping(value = "/userController/getUserList", method = RequestMethod.GET)
	@ResponseBody
	public List<UserDto> getUserList(Integer isShowClientUser) throws Exception {
		logger.info("UserController -> getUserList");
		return userService.getUserList(isShowClientUser);
	}
	
	/**
	 * To get Role List for Users
	 * @throws Exception
	 */
	@RequestMapping(value = "/userController/getUserRoleList", method = RequestMethod.GET)
	@ResponseBody
	public List<RoleMappingDto> getUserRoleList(final Integer securityUserId) throws Exception {
		logger.info("UserController -> getUserRoleList");
		return userService.getUserRoleList(securityUserId);
	}
	
	/**
	 * To save/update User with Roles 
	 * @throws Exception
	 */
	@RequestMapping(value = "/userController/saveOrUpdateUserRoles", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SecurityUserDto saveOrUpdateUserRoles(@RequestBody SecurityUserDto securityUserDto) throws Exception {
		logger.info("UserController -> saveOrUpdateUserRoles");
		return this.userService.saveOrUpdateUserRoles(securityUserDto);
	}

	public void setUserService(UserService userService) {
		this.userService = userService;
	}

}
