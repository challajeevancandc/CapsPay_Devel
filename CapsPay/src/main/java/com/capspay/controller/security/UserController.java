package com.capspay.controller.security;

import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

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
import com.capspay.service.login.LoginService;
import com.capspay.service.security.UserService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.ResponseList;

/**
 * @author apuppala
 *
 */
@RestController
public class UserController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(UserController.class);
	
	@Autowired
	UserService userService;
	
	@Autowired
	LoginService loginService;
	/**
	 * To get User List
	 * @throws Exception
	 */
	@RequestMapping(value = "/userController/getUserList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public ResponseList<List<UserDto>> getUserList(Integer isShowClientUser, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filter) throws Exception {
		logger.info("UserController -> getUserList");
		sortColumn = escapeHtml(sortColumn);
		sortOrder = escapeHtml(sortOrder);
		filter = escapeHtml(filter);
		filter = unescapeHtml(filter);
		Integer totalRecords = 0;
		UserDto userDto = new UserDto();
		List<UserDto> userList = new ArrayList<UserDto>();
		userList = userService.getUserList(isShowClientUser, startIndex, pageSize, sortColumn, sortOrder, filter);
		userDto = userList.get(userList.size() - 1);
		totalRecords = userDto.getTotalCount();
		userList.remove(userList.size() - 1);
		ResponseList<List<UserDto>> responseList =  new ResponseList<List<UserDto>>(userList, totalRecords, true);
		return responseList;
	}
	
	/**
	 * To get Role List for Users
	 * @throws Exception
	 */
	@RequestMapping(value = "/userController/getUserRoleList", method = RequestMethod.GET,headers = "Accept=application/json")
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
	SecurityUserDto saveOrUpdateUserRoles(@RequestBody SecurityUserDto securityUserDto, HttpServletRequest request, HttpServletResponse response, HttpSession session) throws Exception {
		logger.info("UserController -> saveOrUpdateUserRoles");
		UserDto userDto = (UserDto) request.getSession().getAttribute(ApplicationConstants.USER_INFO);
		//boolean userAccess = this.userService.getUserSecurityAccess(userDto.getSecurityUserId());
		if(userDto != null) {
			securityUserDto = encodeClass(SecurityUserDto.class, securityUserDto);
			securityUserDto = this.userService.saveOrUpdateUserRoles(securityUserDto);
			List<Integer> securables = loginService.getUserSecurables(securityUserDto.getUserId());
			securityUserDto.setSecurables(securables);
			// Updating Redis data with User APIs
			userService.updateRedisDataBySecurableWhenRolesUpdate(securityUserDto);
			if(securityUserDto.getUserId().contentEquals(userDto.getUserId())) {
				userDto.setSecurables(securables);
				userDto.setSalt("");
				userDto.setPwrdHash("");
				userDto.setSecurityAnswerSalt("");
				userDto.setSecurityAnswer1("");
				userDto.setSecurityAnswer2("");
				userDto.setSecurityAnswer3("");
				session.setAttribute(ApplicationConstants.USER_INFO, userDto);
			}
			securityUserDto.setSalt("");
			securityUserDto.setPwrdHash("");
			securityUserDto.setSecurityAnswerSalt("");
			securityUserDto.setSecurityAnswer1("");
			securityUserDto.setSecurityAnswer2("");
			securityUserDto.setSecurityAnswer3("");
			return securityUserDto;
		} else {
			throw new Exception("Invalid access");
		}
	}
	
	
	public void setUserService(UserService userService) {
		this.userService = userService;
	}

}
