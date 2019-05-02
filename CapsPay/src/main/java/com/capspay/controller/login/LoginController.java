package com.capspay.controller.login;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.login.ForgotPasswordDto;
import com.capspay.dto.login.LoginCredentialsDto;
import com.capspay.dto.login.ResetPasswordDto;
import com.capspay.dto.login.ResetPasswordStrDto;
import com.capspay.dto.login.SystemSecurityQuestionDto;
import com.capspay.dto.security.UserDto;
import com.capspay.service.login.LoginService;
import com.capspay.utils.CapsPayCache;

@RestController
public class LoginController implements Serializable {
	private static final long serialVersionUID = -8733116295783141191L;

	private static final Logger logger = LoggerFactory.getLogger(LoginController.class);
	
	@Autowired
	LoginService loginService;
	
	@RequestMapping(value = "/loginController/login", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public UserDto login(@RequestBody LoginCredentialsDto loginDetails) throws Exception {
		logger.info("LoginController -> login");
		UserDto userDto = new UserDto();
		userDto = loginService.verifyUserCredentials(loginDetails.getUserId(), loginDetails.getPassword());
		if(userDto.getSecuredToken() != null && !CapsPayCache.securedTokenCache.containsKey(userDto.getSecuredToken())) {
			CapsPayCache.securedTokenCache.put(userDto.getSecuredToken(), new Date().getTime());
		}
		return userDto;
	}
	
	@RequestMapping(value = "/loginController/oktaValidate", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public List<UserDto> oktaValidate(@RequestBody String acessToken) throws Exception {
		logger.info("LoginController -> oktaValidate");
		List<UserDto> userDto = new ArrayList<UserDto>();
		userDto = loginService.verifyUserOktaCredentials(acessToken);
		return userDto;
	}

	@RequestMapping(value = "/loginController/logout", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public UserDto logout(@RequestBody LoginCredentialsDto loginDetails) throws Exception {
		logger.info("LoginController -> login");
		
		UserDto userDto = new UserDto();
		return userDto;
	}
	
	@RequestMapping(value = "/loginController/getSystemSecurityQuestionList", method = RequestMethod.GET)
	public @ResponseBody
	List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() throws Exception {
		logger.info("LoginController -> getSystemSecurityQuestionList");
		return loginService.getSystemSecurityQuestionList();
	}

	
	@RequestMapping(value = "/loginController/changePassword", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public UserDto changePassword(@RequestBody ResetPasswordStrDto strPasswordDetails) throws Exception {
		logger.info("LoginController -> resetPassword");
		ResetPasswordDto resetPasswordDetails = new ResetPasswordDto();
		resetPasswordDetails.setUserId(strPasswordDetails.getUserId());
		resetPasswordDetails.setCurrentPassword(strPasswordDetails.getCurrentPassword());
		resetPasswordDetails.setNewPassword(strPasswordDetails.getNewPassword());
		resetPasswordDetails.setConfirmNewPassword(strPasswordDetails.getConfirmNewPassword());
		
		resetPasswordDetails.setChangePassword(Boolean.parseBoolean(strPasswordDetails.getIsChangePassword()));
		resetPasswordDetails.setChangeSecurityQuestions(Boolean.parseBoolean(strPasswordDetails.getIsChangeSecurityQuestions()));
		
		if (strPasswordDetails.getIsChangeSecurityQuestions() == "true") {
			resetPasswordDetails.setSecurityQuestionId1(Integer.parseInt(strPasswordDetails.getSecurityQuestionId1()));
			resetPasswordDetails.setSecurityQuestionId2(Integer.parseInt(strPasswordDetails.getSecurityQuestionId2()));
			resetPasswordDetails.setSecurityQuestionId3(Integer.parseInt(strPasswordDetails.getSecurityQuestionId3()));
			resetPasswordDetails.setSecurityAnswer1(strPasswordDetails.getSecurityAnswer1());
			resetPasswordDetails.setSecurityAnswer2(strPasswordDetails.getSecurityAnswer2());
			resetPasswordDetails.setSecurityAnswer3(strPasswordDetails.getSecurityAnswer3());
		}
		
		UserDto userDto = loginService.changePassword(resetPasswordDetails);
		return userDto;
	}
	
	@RequestMapping(value = "/loginController/getSecurityQuestionsForUser", method = RequestMethod.GET)
	public @ResponseBody
	SystemSecurityQuestionDto getSecurityQuestionsForUser(final String userId) throws Exception {
		logger.info("LoginController -> getSystemSecurityQuestionList");
		return loginService.getSecurityQuestionsForUser(userId);
	}
	
	@RequestMapping(value = "/loginController/forgetPassword", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public boolean forgetPassword(@RequestBody ForgotPasswordDto forgotPasswordDto) throws Exception {
	    logger.info("LoginController -> forgetPassword");
		return loginService.forgotPassword(forgotPasswordDto);
	}
}
