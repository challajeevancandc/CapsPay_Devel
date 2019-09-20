package com.capspay.controller.login;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.http.MediaType;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.ModelAndView;

import com.capspay.dto.login.AuthDto;
import com.capspay.dto.login.ForgotPasswordDto;
import com.capspay.dto.login.LoginCredentialsDto;
import com.capspay.dto.login.ResetPasswordDto;
import com.capspay.dto.login.ResetPasswordStrDto;
import com.capspay.dto.login.SystemSecurityQuestionDto;
import com.capspay.dto.security.AuthResponseDTO;
import com.capspay.dto.security.UserDto;
import com.capspay.service.login.LoginService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Base64Util;

@RestController
public class LoginController implements Serializable {
	private static final long serialVersionUID = -8733116295783141191L;

	private static final Logger logger = LoggerFactory.getLogger(LoginController.class);
	
	@Autowired
	LoginService loginService;
	
	
	@Autowired
	Environment environment;
	
	@RequestMapping(value = "/login", method = RequestMethod.GET, produces=MediaType.TEXT_HTML_VALUE)
	public ModelAndView loginBase(Model model) throws Exception {
		logger.info("LoginController -> login1");
		ModelAndView mav = new ModelAndView(environment.getProperty("DEFAULT_PAGE"));
		return mav;
	}
	
	@RequestMapping(value = "/index", method = RequestMethod.GET, produces=MediaType.TEXT_HTML_VALUE)
	public ModelAndView loginIndex(Model model) throws Exception {
		logger.info("LoginController -> login1");
		ModelAndView mav = new ModelAndView("index");
		return mav;
	}
	
	
	@RequestMapping(value = "/error", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public AuthResponseDTO loginFailed() throws Exception {
		logger.info("LoginController -> loginFailed");
		AuthResponseDTO responseDTO = new AuthResponseDTO();
		responseDTO.setCode(401);
		responseDTO.setStatus("error");
		responseDTO.setMessage("Authentication failed");
		return responseDTO;
	}
	
	@RequestMapping(value = "/auth", method = RequestMethod.POST, headers = "Accept=application/json")
	public AuthDto auth(@RequestBody LoginCredentialsDto loginDetails, HttpSession session, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> auth");
		AuthDto dto = new AuthDto();
		String token = Base64Util.generateToken(loginDetails.getUserId(), loginDetails.getPassword());
		dto.setToken(token);
		return dto;	
	}
	
	@RequestMapping(value = "/loginController/login", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public UserDto login(@RequestBody LoginCredentialsDto loginDetails, HttpSession session, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> login");
		UserDto userDto = new UserDto();
		loginDetails.setPassword(this.Decrypt(loginDetails.getPassword()));
		if(session != null && session.getId() != null) {
			session.invalidate();
		}
		userDto = loginService.verifyUserCredentials(loginDetails.getUserId(), loginDetails.getPassword());
		session = request.getSession(true);
		session.setAttribute(ApplicationConstants.SECURED_TOKEN, userDto.getSecuredToken());
		session.setAttribute(ApplicationConstants.TOKEN_TIME, new Date().getTime());
		return userDto;
	}
	
	private String Decrypt(String str) {
	    if (str == null) str = "";
	    str = (str == "undefined" || str == "null") ? "" : str;
	    try {
	        int key = 146;
	        int pos = 0;
	        String ostr = "";
	        while (pos < str.length()) {
	            ostr = ostr + this.fromCharCode(key ^ str.charAt(pos));
	            pos += 1;
	        }
	        return ostr;
	    } catch (Exception ex) {
	        return ex.getMessage();
	    }
	}
	public  String fromCharCode(int... codePoints) {
	    StringBuilder builder = new StringBuilder(codePoints.length);
	    for (int codePoint : codePoints) {
	        builder.append(Character.toChars(codePoint));
	    }
	    return builder.toString();
	}
	@RequestMapping(value = "/loginController/oktaValidate", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public List<UserDto> oktaValidate(@RequestBody String acessToken, HttpServletRequest request, HttpSession session) throws Exception {
		logger.info("LoginController -> oktaValidate");
		List<UserDto> userDto = new ArrayList<UserDto>();
		userDto = loginService.verifyUserOktaCredentials(acessToken);
		
		if(session != null && session.getId() != null) {
			session.invalidate();
		}
		session = request.getSession(true);
		session.setAttribute(ApplicationConstants.SECURED_TOKEN, acessToken);
		session.setAttribute(ApplicationConstants.TOKEN_TIME, new Date().getTime());
		return userDto;
	}

	@RequestMapping(value = "/loginController/logout", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public UserDto logout(HttpServletResponse response, HttpSession session) throws Exception {
		logger.info("LoginController -> login");
		//CapsPayCache.securedTokenCache = new HashMap<>();
		if(session != null && session.getId() != null) {
			session.invalidate();
		}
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
