package com.capspay.controller.login;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.login.AuthDto;
import com.capspay.dto.login.ForgotPasswordDto;
import com.capspay.dto.login.LoginCredentialsDto;
import com.capspay.dto.login.ResetPasswordDto;
import com.capspay.dto.login.ResetPasswordStrDto;
import com.capspay.dto.login.SystemSecurityQuestionDto;
import com.capspay.dto.security.OktaValidateRequest;
import com.capspay.dto.security.UserDto;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.login.LoginService;
import com.capspay.service.security.UserService;
import com.capspay.utils.AES;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Base64Util;
import com.capspay.utils.CommonUtil;

@RestController
public class LoginController extends ErrorHandlingController implements Serializable {
	private static final long serialVersionUID = -8733116295783141191L;

	private static final Logger logger = LoggerFactory.getLogger(LoginController.class);
	
	@Autowired
	LoginService loginService;
	
	@Autowired
	UserService userService;
	
	@Autowired
	@Qualifier("invoiceProducer")
	CommonProducer invoiceProducer;
	
	@Autowired
	@Qualifier("checksPrintProducer")
	CommonProducer checksPrintProducer;
	
	@Autowired
	@Qualifier("gtnProducer")
	CommonProducer gtnProducer;
	
	@Autowired
	@Qualifier("reportsProducer")
	CommonProducer reportsProducer;
	
	@RequestMapping(value = "/loginController/login", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public UserDto login(@RequestBody LoginCredentialsDto loginDetails, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> login");
		UserDto userDto = new UserDto();
		loginDetails.setPassword(CommonUtil.Decrypt(loginDetails.getPassword()));
		userDto = loginService.verifyUserCredentials(loginDetails.getUserId(), loginDetails.getPassword());
		HttpSession session= request.getSession(false);
		if(session != null) {
			session.invalidate();
		}
		
		if(userDto.isLoginSuccess() == true) {
			session = request.getSession(true);
			session.setAttribute(ApplicationConstants.SECURED_TOKEN, userDto.getSecuredToken());
			session.setAttribute(ApplicationConstants.USER_INFO, userDto);
			session.setAttribute(ApplicationConstants.TOKEN_TIME, new Date().getTime());
		} else {
			logger.error("Login failed");
		}
		return userDto;
	}
	
	@RequestMapping(value = "/loginController/test", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String test(@RequestBody LoginCredentialsDto loginDetails, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> login");
		// calling email send service.
		invoiceProducer.sendToQueue("high priority message", "login", Priority.VERYHIGH);
		return "Success";
	}
	
	@RequestMapping(value = "/loginController/test1", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String test1(@RequestBody LoginCredentialsDto loginDetails, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> login");
		// calling email send service.
		checksPrintProducer.sendToQueue("low priority message", "GTN", Priority.LOW);
			
		return "Success";
	}
	@RequestMapping(value = "/loginController/test2", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String test2(@RequestBody LoginCredentialsDto loginDetails, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> login");
		// calling email send service.
		reportsProducer.sendToQueue("high priority message", "login", Priority.VERYHIGH);
		return "Success";
	}
	
	@RequestMapping(value = "/loginController/test3", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String test3(@RequestBody LoginCredentialsDto loginDetails, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> login");
		// calling email send service.
		gtnProducer.sendToQueue("low priority message", "GTN", Priority.LOW);
			
		return "Success";
	}
	
	@RequestMapping(value = "/loginController/oktaValidate", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public List<UserDto> oktaValidate(@RequestBody OktaValidateRequest oktaValidateRequest, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> oktaValidate");
		List<UserDto> userDto = new ArrayList<UserDto>();
		String accessToken = oktaValidateRequest.getAccessToken();
		userDto = loginService.verifyUserOktaCredentials(accessToken);
		HttpSession session= request.getSession(false);
		if(session != null) {
			session.invalidate();
		}
		Map<String, String> map = new HashMap<String, String>();
		
		
		session = request.getSession(true);
		session.setAttribute(ApplicationConstants.SECURED_TOKEN, accessToken);
		session.setAttribute(ApplicationConstants.USER_INFO, userDto.get(0));
		session.setAttribute(ApplicationConstants.TOKEN_TIME, new Date().getTime());
		return userDto;
	}

	@RequestMapping(value = "/loginController/logout", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public UserDto logout(HttpServletResponse response, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> logout");
		HttpSession session= request.getSession(false);
		logger.info("Session from logout : " + session);
		if(session != null) {
			session.invalidate();
		}
		request.getSession().removeAttribute(ApplicationConstants.SECURED_TOKEN);
		request.getSession().removeAttribute(ApplicationConstants.TOKEN_TIME);
		request.getSession().removeAttribute(ApplicationConstants.USER_INFO);
		this.eraseCookie(request, response);
		UserDto userDto = new UserDto();
		return userDto;
	}
	public  void eraseCookie(HttpServletRequest req, HttpServletResponse resp) {
	    Cookie[] cookies = req.getCookies();
	    if (cookies != null)
	        for (Cookie cookie : cookies) {
	            cookie.setValue("");
	            cookie.setPath("/");
	            cookie.setMaxAge(0);
	            resp.addCookie(cookie);
	        }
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
		resetPasswordDetails.setCurrentPassword(CommonUtil.Decrypt(strPasswordDetails.getCurrentPassword()));
		resetPasswordDetails.setNewPassword(CommonUtil.Decrypt(strPasswordDetails.getNewPassword()));
		resetPasswordDetails.setConfirmNewPassword(CommonUtil.Decrypt(strPasswordDetails.getConfirmNewPassword()));
		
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
	
	@RequestMapping(value = "/loginController/getSecurityQuestionsForUser", method = RequestMethod.POST)
	public @ResponseBody
	SystemSecurityQuestionDto getSecurityQuestionsForUser(@RequestBody ForgotPasswordDto forgotPasswordDto) throws Exception {
		logger.info("LoginController -> getSystemSecurityQuestionList");
		if(forgotPasswordDto.getUserId() == null) {
			throw new UsernameNotFoundException("Invalid request");
		}
		String userId = CommonUtil.Decrypt(forgotPasswordDto.getUserId());
		//check user id exist or not
		UserDto userDto = loginService.getUserByUserName(userId);
		if(userDto == null) {
			throw new UsernameNotFoundException("Invalid request");
		}
		return loginService.getSecurityQuestionsForUser(userId);
	}
	@RequestMapping(value = "/loginController/generateUpdatePwdLink", method = RequestMethod.POST)
	public @ResponseBody
	String generateForgetPasswordLink(@RequestBody ForgotPasswordDto forgotPasswordDto, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> generateUpdatePwdLink");
		if(forgotPasswordDto.getUserId() == null) {
			throw new UsernameNotFoundException("Invalid request");
		}
		String userId = CommonUtil.Decrypt(forgotPasswordDto.getUserId());
		//check user id exist or not
		UserDto userDto = loginService.getUserByUserName(userId);
		if(userDto != null) {
			String url = ((HttpServletRequest)request).getRequestURL().toString();
			CompletableFuture.runAsync(() -> {
			    // calling email send service.
				try {
					userService.sendMailForForgotPassword(userDto, userDto.getEmail(), url, userId);
				} catch (Exception e) {
					logger.error("Error occurred while sending email");
				}
				
			});
		}
		return ApplicationConstants.FORGOT_PWD_MESSAGE;
	}
	@RequestMapping(value = "/loginController/forgetPassword", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public boolean forgetPassword(@RequestBody ForgotPasswordDto forgotPasswordDto) throws Exception {
	    logger.info("LoginController -> forgetPassword");
		return loginService.forgotPassword(forgotPasswordDto);
	}
	
	@RequestMapping(value = "/auth", method = RequestMethod.POST, headers = "Accept=application/json")
	public AuthDto auth(@RequestBody LoginCredentialsDto loginDetails, HttpSession session, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> auth");
		loginDetails = encodeClass(LoginCredentialsDto.class, loginDetails);
		AuthDto dto = new AuthDto();
		UserDto userDto = loginService.verifyUserCredentials(loginDetails.getUserId(), loginDetails.getPassword());
		String token = null;
		if(userDto.isLoginSuccess() == true) {
			token = Base64Util.generateToken(loginDetails.getUserId(), loginDetails.getPassword());
			dto.setToken(token);
		} else {
			dto.setError(ApplicationConstants.INVALID_USER);
		}
		return dto;	
	}
	
	@RequestMapping(value = "/loginController/checkSession", method = RequestMethod.GET)
	public UserDto auth(HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> checkSession");
		Map<String, Object> map = new HashMap<String, Object>();
		Object secureToken = request.getSession().getAttribute(ApplicationConstants.SECURED_TOKEN);
		UserDto dto = new UserDto();
		if(secureToken == null) {
			map.put("securedToken", null);
		} else {
			Long tokenTime = (Long) request.getSession().getAttribute(ApplicationConstants.TOKEN_TIME);
			Long currentTime = new Date().getTime();

			Long timeLogin =((currentTime - (tokenTime == null?0:tokenTime)) / (1000*60));
			if ( timeLogin.intValue() <= 120) {
				request.getSession().setAttribute(ApplicationConstants.TOKEN_TIME, currentTime);
				dto = (UserDto) request.getSession().getAttribute(ApplicationConstants.USER_INFO);
				return dto;
			} else {
				request.getSession().removeAttribute(ApplicationConstants.SECURED_TOKEN);
				request.getSession().removeAttribute(ApplicationConstants.TOKEN_TIME);
				request.getSession().removeAttribute(ApplicationConstants.USER_INFO);
				return dto;
			}
		}
		return dto;
	}
	@RequestMapping(value = "/loginController/addUserInfo", method = RequestMethod.POST)
	public void addUserInfo(@RequestBody UserDto userDto, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> addUserInfo");
		if(userDto != null && userDto.getSecuredToken() != null) {
			request.getSession().setAttribute(ApplicationConstants.USER_INFO, userDto);
		} else {
			logger.info("Error in request");
		}
	}
	
	@RequestMapping(value = "/loginController/getUserDetailsForgotPwd", method = RequestMethod.GET)
	public ForgotPasswordDto getUserDetailsForUpdatePwd(@RequestParam("data") String data, HttpServletRequest request,HttpSession httpSession) throws Exception {
		logger.info("LoginController -> getUserDetailsForUpdatePwd");
			String decrypteData = AES.decrypt(data, "test");
			String userId = decrypteData.split("#")[0];
			//String email = decrypteData.split("#")[1];
			UserDto userDto = userService.getUserByUserName(userId);
			if(userDto.getIsForgotPwdLinkExpired() != null && userDto.getIsForgotPwdLinkExpired() > 0) {
				throw new Exception("Link expired");
			}
			String time = decrypteData.split("#")[2];
			//System.out.println(decrypteData);
			long currenttime =  Calendar.getInstance().getTimeInMillis();
			long timeDiff = currenttime - Long.parseLong(time);
			long hours = TimeUnit.MILLISECONDS.toHours(timeDiff);
			if(hours >= 72L) {
				throw new Exception("Link expired");
			}
			ForgotPasswordDto dto = new ForgotPasswordDto();
			SystemSecurityQuestionDto SystemSecurityQuestionDto = loginService.getSecurityQuestionsForUser(userId);
			dto.setSecurityQuestion(SystemSecurityQuestionDto.getSecurityQuestion());
			dto.setSecurityQuestionId(SystemSecurityQuestionDto.getSecurityQuestionId());
			dto.setUserId(userId);
			return dto;
	}
}
