package com.capspay.controller.login;

import java.io.Serializable;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.login.LoginCredentialsDto;

@RestController
public class LoginController implements Serializable {
	private static final long serialVersionUID = -8733116295783141191L;

	private static final Logger logger = LoggerFactory.getLogger(LoginController.class);
	
	@Autowired
	private static AuthenticationManager authenticationManager;
	
	@RequestMapping(value = "/loginController/login", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public LoginCredentialsDto login(@RequestBody LoginCredentialsDto loginDetails) {
		logger.info("LoginController -> login");
		/*try {
			
		
				Authentication request = new UsernamePasswordAuthenticationToken(loginDetails.getUserId(), loginDetails.getPassword());
				Authentication result = authenticationManager.authenticate(request);
				SecurityContextHolder.getContext().setAuthentication(result);
			System.out.println("Successfully authenticated. Security context contains: " +
					SecurityContextHolder.getContext().getAuthentication());

		} catch (Exception e) {
			e.printStackTrace();
		}*/
		return loginDetails;
	}

	public static void setAuthenticationManager(
			AuthenticationManager authenticationManager) {
		LoginController.authenticationManager = authenticationManager;
	}
}
