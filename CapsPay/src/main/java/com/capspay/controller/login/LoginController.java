package com.capspay.controller.login;

import java.io.Serializable;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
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

import com.capspay.Kafka.producer.KafkaProducer;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.security.UserDao;
import com.capspay.model.security.User;
import com.capspay.service.login.impl.LoginServiceImpl;
import org.apache.commons.codec.binary.Hex;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpStatus;
//import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.HttpServerErrorException;
import org.springframework.web.client.RestTemplate;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.login.AuthDto;
import com.capspay.dto.login.ForgotPasswordDto;
import com.capspay.dto.login.LoginCredentialsDto;
import com.capspay.dto.login.ResetPasswordDto;
import com.capspay.dto.login.ResetPasswordStrDto;
import com.capspay.dto.login.SystemSecurityQuestionDto;
import com.capspay.dto.security.CryptoAESDetailsVO;
import com.capspay.dto.security.OktaValidateRequest;
import com.capspay.dto.security.UserDto;
import com.capspay.service.login.LoginService;
import com.capspay.service.security.UserService;
import com.capspay.utils.AES;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Base64Util;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.ExcludePwd;

@RestController
public class LoginController extends ErrorHandlingController implements Serializable {
	private static final long serialVersionUID = -8733116295783141191L;

	private static final Logger logger = LoggerFactory.getLogger(LoginController.class);
	
	@Autowired
	LoginService loginService;
	
	@Autowired
	UserService userService;
	
	@Autowired
	Environment environment;
	@Autowired
	CommonDao commonDao;

	@Autowired
	UserDao userDao;

	@Autowired
	KafkaProducer kafkaProducer;

	@RequestMapping(value = "/loginController/login", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public UserDto login(@RequestBody LoginCredentialsDto loginDetails, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> login");
		UserDto userDto = new UserDto();
		LoginCredentialsDto ld = new LoginCredentialsDto();
		ld = encodeClass(LoginCredentialsDto.class, loginDetails);
		ld.setPwrd(CommonUtil.Decrypt(ld.getPwrd()));
		userDto = loginService.verifyUserCredentials(ld.getUserId(), ld.getPwrd());
		userDto = encodeClass(UserDto.class, userDto);
		HttpSession session= request.getSession(false);
		if(session != null) {
			session.invalidate();
		}
		userDto.setSalt("");
		userDto.setPwrdHash("");
		userDto.setSecurityAnswer1("");
		userDto.setSecurityAnswer2("");
		userDto.setSecurityAnswer3("");
		userDto.setSecurityAnswerSalt("");
		
		boolean queueStatus = environment.getProperty("QUEUE_ENABLED") == null ? false : Boolean.parseBoolean(environment.getProperty("QUEUE_ENABLED"));
		userDto.setQueueEnabled(queueStatus);
		if(userDto.isLoginSuccess() == true) {
			logger.info("LoginController -> After Login Success");
			session = request.getSession(true);
			session.setAttribute(ApplicationConstants.SECURED_TOKEN, URLEncoder.encode(userDto.getSecuredToken()));
			session.setAttribute(ApplicationConstants.USER_INFO, userDto);
			session.setAttribute(ApplicationConstants.TOKEN_TIME, new Date().getTime());
			logger.info("LoginController -> Secured Token has been set to the session");
		} else {
			logger.error("Login failed");
		}
		Boolean invoiceStatus = environment.getProperty("INVOICE_SEND_TO_FMS") == null ? false: Boolean.parseBoolean(environment.getProperty("INVOICE_SEND_TO_FMS"));
		userDto.setInvPushToFMS(invoiceStatus);
		return userDto;
	}
	
	
	
	@RequestMapping(value = "/loginController/oktaValidate", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public List<UserDto> oktaValidate(@RequestBody OktaValidateRequest oktaValidateRequest, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> oktaValidate");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			List<UserDto> userDto = new ArrayList<UserDto>();
			OktaValidateRequest oktaReq = new OktaValidateRequest();
			oktaReq = encodeClass(OktaValidateRequest.class, oktaValidateRequest);
			String accessToken = oktaReq.getAccessToken();
			userDto = loginService.verifyUserOktaCredentials(accessToken);
			if(userDto.isEmpty() || userDto.size() == 0) {
				commonDao.saveAPILog(methodName, "verifyUserOktaCredentials", "User DTO is blank", null);
				return  new ArrayList<UserDto>();
			}
			commonDao.saveAPILog(methodName, "verifyUserOktaCredentials", "Verified Okta User : "+userDto.get(0).getUserId(), null);
			HttpSession session= request.getSession(false);
			if(session != null) {
				session.invalidate();
			}
			session = request.getSession(true);
			session.setAttribute(ApplicationConstants.SECURED_TOKEN, accessToken);
			session.setAttribute(ApplicationConstants.USER_INFO, userDto.get(0));
			session.setAttribute(ApplicationConstants.TOKEN_TIME, new Date().getTime());
			return userDto;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Okta Validate Exception", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage(), null);
			throw e;
		}
	}

	@RequestMapping(value = "/loginController/logout", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public UserDto logout(HttpServletResponse response, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> logout");
		HttpSession session= request.getSession(false);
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
	public  void eraseCookie(HttpServletRequest req, HttpServletResponse resp) throws UnsupportedEncodingException {
	    Cookie[] cookies = req.getCookies();
	    if (cookies != null)
	        for (Cookie cookie : cookies) {
	            cookie.setValue("");
	            cookie.setPath("/");
	            cookie.setMaxAge(0);
	            resp.addCookie(cookie);
	        }
	}
	
	
	@RequestMapping(value = "/loginController/getSystemSecurityQuestionList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() throws Exception {
		logger.info("LoginController -> getSystemSecurityQuestionList");
		return loginService.getSystemSecurityQuestionList();
	}

	
	@RequestMapping(value = "/loginController/changePassword", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public UserDto changePassword(@RequestBody ResetPasswordStrDto strPasswordDetails) throws Exception {
		logger.info("LoginController -> resetPassword");
		UserDto userDto1 = new UserDto();
		ExcludePwd[] excludePwd = ExcludePwd.values();
		for (ExcludePwd exlPwd : excludePwd) {
			if (CommonUtil.Decrypt(strPasswordDetails.getNewPwrd()).toUpperCase().contains(exlPwd.getExcludePwd())) {
				userDto1.setErrorMessage(ApplicationConstants.ExcludePwd);
				userDto1.setLoginSuccess(false);
				return userDto1;
			}
		}
		String isPwnedPassword = getPwnedPassword(CommonUtil.Decrypt(strPasswordDetails.getNewPwrd()));
		if(ApplicationConstants.HVIBEENPWNED_WEAK.equals(isPwnedPassword)) 
		{
			userDto1.setErrorMessage(ApplicationConstants.IHVBEENPWNED);
			userDto1.setLoginSuccess(false);
			return userDto1;
		
		}
		
		ResetPasswordDto resetPasswordDetails = new ResetPasswordDto();
		resetPasswordDetails.setUserId(strPasswordDetails.getUserId());
		resetPasswordDetails.setCurrentPwrd(CommonUtil.Decrypt(strPasswordDetails.getCurrentPwrd()));
		resetPasswordDetails.setNewPwrd(CommonUtil.Decrypt(strPasswordDetails.getNewPwrd()));
		resetPasswordDetails.setConfirmNewPwrd(CommonUtil.Decrypt(strPasswordDetails.getConfirmNewPwrd()));
		
		resetPasswordDetails.setChangePwrd(Boolean.parseBoolean(strPasswordDetails.getIsChangePwrd()));
		resetPasswordDetails.setChangeSecurityQuestions(Boolean.parseBoolean(strPasswordDetails.getIsChangeSecurityQuestions()));
		
		if ("true".equalsIgnoreCase(strPasswordDetails.getIsChangeSecurityQuestions())) {
			resetPasswordDetails.setSecurityQuestionId1(Integer.parseInt(strPasswordDetails.getSecurityQuestionId1()));
			resetPasswordDetails.setSecurityQuestionId2(Integer.parseInt(strPasswordDetails.getSecurityQuestionId2()));
			resetPasswordDetails.setSecurityQuestionId3(Integer.parseInt(strPasswordDetails.getSecurityQuestionId3()));
			resetPasswordDetails.setSecurityAnswer1(strPasswordDetails.getSecurityAnswer1());
			resetPasswordDetails.setSecurityAnswer2(strPasswordDetails.getSecurityAnswer2());
			resetPasswordDetails.setSecurityAnswer3(strPasswordDetails.getSecurityAnswer3());
		}
		
			UserDto userDto = loginService.changePassword(resetPasswordDetails);
			userDto1.setErrorMessage(userDto.getErrorMessage());
			userDto1.setLoginSuccess(userDto.isLoginSuccess());
		
		return userDto1;
	}
	
	@RequestMapping(value = "/loginController/getSecurityQuestionsForUser", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	SystemSecurityQuestionDto getSecurityQuestionsForUser(@RequestBody ForgotPasswordDto forgotPasswordDto) throws Exception {
		logger.info("LoginController -> getSystemSecurityQuestionList");
		if(forgotPasswordDto.getUserId() == null) {
			throw new Exception("Invalid request");
		}
		String userId = CommonUtil.Decrypt(forgotPasswordDto.getUserId());
		//check user id exist or not
		UserDto userDto = loginService.getUserByUserName(userId, null);
		if(userDto == null) {
			throw new Exception("Invalid request");
		}
		return loginService.getSecurityQuestionsForUser(userId);
	}
	@RequestMapping(value = "/loginController/generateUpdatePwdLink", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	String generateForgetPasswordLink(@RequestBody ForgotPasswordDto forgotPasswordDto, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> generateUpdatePwdLink");
		if(forgotPasswordDto.getUserId() == null) {
			throw new Exception("Invalid request");
		}
		String userId = CommonUtil.Decrypt(forgotPasswordDto.getUserId());
		//check user id exist or not
		UserDto userDto = loginService.getUserByUserName(userId, null);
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
		UserDto userDto = loginService.verifyUserCredentials(loginDetails.getUserId(), loginDetails.getPwrd());
		String token = null;
		if(userDto.isLoginSuccess() == true) {
			token = Base64Util.generateToken(loginDetails.getUserId(), loginDetails.getPwrd());
			dto.setToken(token);
		} else {
			dto.setError(ApplicationConstants.INVALID_USER);
		}
		return dto;	
	}
	
	@RequestMapping(value = "/loginController/checkSession", method = RequestMethod.GET,headers = "Accept=application/json")
	public UserDto auth(HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> checkSession");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			Object secureToken = request.getSession().getAttribute(ApplicationConstants.SECURED_TOKEN);
			UserDto dto = new UserDto();
			if(secureToken == null) {
				commonDao.saveAPILog(methodName, "Check Session", "Check session secureToken is null", null);
			} else {
				Long tokenTime = (Long) request.getSession().getAttribute(ApplicationConstants.TOKEN_TIME);
				Long currentTime = new Date().getTime();
				Long timeLogin =((currentTime - (tokenTime == null?0:tokenTime)) / (1000*60));
				if ( timeLogin.intValue() <= 60) {//120
					//request.getSession().setAttribute(ApplicationConstants.TOKEN_TIME, currentTime);
					dto = (UserDto) request.getSession().getAttribute(ApplicationConstants.USER_INFO);
					commonDao.saveAPILog(methodName, "Check Login Time", "Checking login session for user : "+dto.getUserId(), dto.getUserId());
					dto.setSalt("");
					dto.setPwrdHash("");
					dto.setSecurityAnswerSalt("");
					dto.setSecurityAnswer1("");
					dto.setSecurityAnswer2("");
					dto.setSecurityAnswer3("");
					return dto;
				} else {
					commonDao.saveAPILog(methodName, "Check Login Time", "Login session > 60 ", null);
					request.getSession().removeAttribute(ApplicationConstants.SECURED_TOKEN);
					request.getSession().removeAttribute(ApplicationConstants.TOKEN_TIME);
					request.getSession().removeAttribute(ApplicationConstants.USER_INFO);
					return dto;
				}
			}
			return dto;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Check session", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage(), null);
			throw e;
		}
		
	}
	@RequestMapping(value = "/loginController/addUserInfo", method = RequestMethod.POST,headers = "Accept=application/json")
	public void addUserInfo(@RequestBody UserDto userDto, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("LoginController -> addUserInfo");
		if(userDto != null && userDto.getSecuredToken() != null) {
			request.getSession().setAttribute(ApplicationConstants.USER_INFO, userDto);
			// updateLastLoginTime(userDto.getSecurityUserId());
		} else {
			logger.info("Error in request");
		}
	}
	
	@RequestMapping(value = "/loginController/getUserDetailsForgotPwd", method = RequestMethod.GET,headers = "Accept=application/json")
	public ForgotPasswordDto getUserDetailsForUpdatePwd(String data, HttpServletRequest request,HttpSession httpSession) throws Exception {
		logger.info("LoginController -> getUserDetailsForUpdatePwd : start");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		if("".equalsIgnoreCase(CommonUtil.nullCheck(data))) {
			logger.info("LoginController -> getUserDetailsForUpdatePwd : empty data parameter");
			throw new Exception("Link expired");
		}
		String encodedString = URLEncoder.encode(data, StandardCharsets.UTF_8.displayName());
		String decoded = URLDecoder.decode(encodedString, StandardCharsets.UTF_8.displayName());
		CryptoAESDetailsVO cryptoAESDetailsVO = userService.getPwdDetils(decoded);
		if(cryptoAESDetailsVO == null) {
			throw new Exception("Link expired");
		}
		String decrypteData = AES.decrypt(data,  cryptoAESDetailsVO.getKeySalt());
		String userId = decrypteData.split("#")[0];
		//String email = decrypteData.split("#")[1];
		UserDto userDto = userService.getUserByUserName(userId,null);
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
		commonDao.saveAPILog(methodName, "getUserDetailsForUpdatePwd", "LoginController -> getUserDetailsForUpdatePwd for User Id " + userId , userId+"");
		SystemSecurityQuestionDto SystemSecurityQuestionDto = loginService.getSecurityQuestionsForUser(userId);
		if (SystemSecurityQuestionDto != null) {
			dto.setSecurityQuestion(SystemSecurityQuestionDto.getSecurityQuestion());
			dto.setSecurityQuestionId(SystemSecurityQuestionDto.getSecurityQuestionId());
		}
		dto.setUserId(userId);
		logger.info("LoginController -> getUserDetailsForUpdatePwd : end");
		return dto;
	}
	
	@RequestMapping(value = "/loginController/getPwnedPassword", method = RequestMethod.GET,headers = "Accept=application/json")
	public  @ResponseBody 	
	String getPwnedPassword(@RequestParam("hvibenpwned") String hvibenpwned) throws Exception {
			logger.info("LoginController -> getPwnedPassword : start");
		
		hvibenpwned=CommonUtil.nullCheck(hvibenpwned);
		
		String empty=ApplicationConstants.EMPTY_STRING;
		String hex = empty;
		String prefixHash = empty;
		String response = empty;
	    int count = 0;
	    
	    MessageDigest sha1 = MessageDigest.getInstance("SHA-256");
			 		  sha1.update(hvibenpwned.getBytes(StandardCharsets.UTF_8));
			 		  hex = Hex.encodeHexString(sha1.digest()).toUpperCase();
			 		  prefixHash = hex.substring(0, 5);
	 							
			 			    String url = ApplicationConstants.HVIBEENPWNED + prefixHash;
			 			    RestTemplate restTemplate = new RestTemplate();		
			 			  
	    try {
	    		response = restTemplate.getForObject(url, String.class);
	    		response = CommonUtil.nullCheck(response);
	        
	    if(!empty.equals(response))
	    {
	    String lines[] = response.split("\\r?\\n");
        for (String line : lines)
        {
        	String conn=prefixHash.concat(line);
        	if (conn.startsWith(hex))
        		{
        		count++;
        		break;
        		}
        }
		}
		}catch (HttpClientErrorException | HttpServerErrorException httpE)
		{
			logger.error("Exception in Class : "+httpE.getStackTrace()[1].getClassName()+" and Method : "+httpE.getStackTrace()[1].getMethodName()+" : "+httpE.getMessage());
			return	response="Server Exception";
			
		}
		catch(Exception e) 
		{
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return	response="Other Exception";
			
		}
		if(count>0)
	        	response = ApplicationConstants.HVIBEENPWNED_WEAK;
		
	        else 
	        	response = ApplicationConstants.HVIBEENPWNED_STRONG;
	    	logger.info("LoginController   -> getPwnedPassword : end");
	    
				return response;
	}

	@RequestMapping(value = "/loginController/updateLastLoginTime", method = RequestMethod.GET,headers = "Accept=application/json")
	public void updateLastLoginTime(Integer userSecurityId) throws Exception {
		logger.info("LoginController -> updateLastLoginTime : start");
		loginService.updateLastLoginTime(userSecurityId);
		kafkaProducer.sendMessage("kafkaTest", "kafkaValue", "dev-capspay-test");
	}
}
