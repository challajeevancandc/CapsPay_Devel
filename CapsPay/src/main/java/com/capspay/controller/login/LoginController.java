package com.capspay.controller.login;

import java.io.Serializable;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.login.LoginCredentialsDto;
import com.capspay.dto.security.UserDto;
import com.capspay.service.login.LoginService;
import com.capspay.utils.ApplicationConstants;

@RestController
public class LoginController implements Serializable {
	private static final long serialVersionUID = -8733116295783141191L;

	private static final Logger logger = LoggerFactory.getLogger(LoginController.class);
	
/*	@Autowired
	private static AuthenticationManager authenticationManager;*/
	
	@Autowired
	LoginService loginService;
	
	@RequestMapping(value = "/loginController/login", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public UserDto login(@RequestBody LoginCredentialsDto loginDetails) throws Exception {
		logger.info("LoginController -> login");
		
		UserDto userDto = new UserDto();
		userDto = loginService.verifyUserCredentials(loginDetails.getUserId(), loginDetails.getPassword());

		return userDto;
	}
	
	@RequestMapping(value = "/loginController/logout", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public UserDto logout(@RequestBody LoginCredentialsDto loginDetails) throws Exception {
		logger.info("LoginController -> login");
		
		UserDto userDto = new UserDto();
		return userDto;
	}
}
