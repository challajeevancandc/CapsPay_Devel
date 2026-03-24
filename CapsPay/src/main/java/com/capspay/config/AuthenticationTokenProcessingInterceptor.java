package com.capspay.config;
import java.io.IOException;
import java.net.URLDecoder;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.concurrent.CompletableFuture;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.login.LoginCredentialsDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.lang.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.servlet.handler.HandlerInterceptorAdapter;

import com.capspay.dto.security.UserDto;
import com.capspay.service.security.UserService;
import com.capspay.service.security.impl.URLDetails;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Base64Util;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
@PropertySource("file:///var/capspay/login.properties")
public class AuthenticationTokenProcessingInterceptor extends HandlerInterceptorAdapter {
	private static final Logger logger = LoggerFactory.getLogger(AuthenticationTokenProcessingInterceptor.class);
	@Autowired
	Environment environment;

	@Autowired
	UserService userService;

	@Autowired
	CommonDao commonDao;

	@Autowired
	private RedisTokenService redisTokenService;

	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
		boolean validRequest = true;
		boolean isMainServer = "Y".equals(environment.getProperty("MAIN_SERVER"));
		response.setHeader("Server", "***");
		response.setHeader("X-Frame-Option", "SAMEORIGIN");

		String requestUrl = request.getRequestURL().toString();
		String shortURL = request.getRequestURL().toString().split("CapsPay/")[1];
		if(shortURL.contains("?")) {
			shortURL = shortURL.split("?")[0];
		}

		if (shortURL.contains("submitReportController/submitReport")) {
			String baseUrl = requestUrl.split("CapsPay")[0];
			String targetBaseUrl = environment.getProperty("REPORT_SERVER_URL").split("CapsPay")[0];
			if (!targetBaseUrl.isEmpty()) {
				if (!baseUrl.equalsIgnoreCase(targetBaseUrl)) {
					String targetUrl = environment.getProperty("REPORT_SERVER_URL") + "submitReportController/submitReport";

					String body = request.getReader()
							.lines()
							.collect(Collectors.joining());
					String paramsJson;

					if (body.startsWith("params=")) {
						String encoded = body.substring(7); // remove "params="
						paramsJson = URLDecoder.decode(encoded, "UTF-8");
					} else {
						paramsJson = body; // fallback (if already JSON)
					}

					ObjectMapper mapper = new ObjectMapper();
					Map<String, Object> paramsMap = mapper.readValue(paramsJson, Map.class);
					String token = (String) paramsMap.get("submitReportT");

					HttpHeaders headers = new HttpHeaders();
					headers.setContentType(MediaType.APPLICATION_JSON); // ✅ REQUIRED
					headers.setAccept(Collections.singletonList(MediaType.APPLICATION_JSON));
					headers.set("Authorization", "Basic " + token);

					HttpEntity<String> entity = new HttpEntity<>(paramsJson, headers);

					RestTemplate restTemplate = new RestTemplate();

					ResponseEntity<String> responseEntity = restTemplate.exchange(
							targetUrl,
							HttpMethod.POST,
							entity,
							String.class
					);

					response.setContentType("application/json");
					response.getWriter().write(responseEntity.getBody());

					return false;
				}
			}
		}


		// No security for Java scripts and login page.
		String params = request.getQueryString();
		if(params!=null) {
			Pattern p = Pattern.compile("[`~@^|{}]");
			Matcher hasSpecialChar = p.matcher(params);
			if(hasSpecialChar.find()) {
				return false;
			}else if(params.contains("*")) {
				String[] arr = params.split("\\&");
				for(String str : arr) {
					if(str.contains("*")) {
						try {
							Integer.parseInt(str.split("=")[1].replace("*", "").trim());
						}catch(Exception e) {
							return false;
						}
					}
				}
			}
		}
		if (isMainServer && request.getRequestURL() != null && (request.getRequestURL().toString().matches("(.*)CapsPay/(.*)Controller/(.*)")
				|| request.getRequestURL().toString().matches("(.*)CapsPay/(.*)swagger-ui.html(.*)")
				|| request.getRequestURL().toString().matches("(.*)CapsPay/(.*)swagger-ui/(.*)")
				|| request.getRequestURL().toString().matches("(.*)CapsPay/(.*)swagger-resources/(.*)")
				|| request.getRequestURL().toString().matches("(.*)CapsPay/(.*)webjars/(.*)")
				|| request.getRequestURL().toString().matches("(.*)CapsPay/(.*)v2/api-docs(.*)"))
				&& !request.getRequestURL().toString().contains("/loginController/")
				&& !request.getRequestURL().toString().contains("/logout")
				&& !request.getRequestURL().toString().contains("/login")
				&& !request.getRequestURL().toString().contains("/auth")) {
			boolean isSecured = false;

			if (isSwaggerRequest(request)) {
				String sessionToken = (String) request.getSession().getAttribute(ApplicationConstants.SECURED_TOKEN);
				if (sessionToken == null) {
					response.sendError(401, ApplicationConstants.UN_AUTHORISED_USER);
					return false;
				}

				// Token expiration logic for Swagger requests
				Long tokenTime = (Long) request.getSession().getAttribute(ApplicationConstants.TOKEN_TIME);
				if (tokenTime != null) {
					Long currentTime = new Date().getTime();
					Long timeLogin = (currentTime - tokenTime) / (1000 * 60); // Minutes

					// Token expiry threshold of 60 minutes
					if (timeLogin > 60) {
						request.getSession().removeAttribute(ApplicationConstants.SECURED_TOKEN);
						request.getSession().removeAttribute(ApplicationConstants.TOKEN_TIME);
						response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
						return false;
					} else {
						// Update session token time if still valid
						request.getSession().setAttribute(ApplicationConstants.TOKEN_TIME, currentTime);
						return true;  // Token is still valid
					}
				} else {
					response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
					return false;
				}
			}

			//Validating ETC and Venue interface API's
			if(request.getRequestURL().toString().contains("submitReportController/submitReport")) {
				String baseUrl = requestUrl.split("CapsPay")[0];
				String targetBaseUrl = environment.getProperty("REPORT_SERVER_URL").split("CapsPay")[0];
				if (!targetBaseUrl.isEmpty()) {
					commonDao.saveAPILog("submitReportController/submitReport", "AuthenticationTokenProcessingInterceptor", "Base URL : " + baseUrl + " Target Base URL : " + targetBaseUrl, "");
					if (baseUrl.equalsIgnoreCase(targetBaseUrl)) {
						String authHeader = request.getHeader("Authorization");
						if (authHeader == null) {
							return sendErrorResponse(response);
						}
						// Split the authorization header to extract the token
						String[] authParts = authHeader.split(" ");

						// Check if the authorization header is missing or in an invalid format
						if (authParts.length != 2) {
							return sendErrorResponse(response);
						}
						commonDao.saveAPILog("submitReportController/submitReport", "AuthenticationTokenProcessingInterceptor", "Token received for validation : " + authParts[1], "");
						// Extract the token from the split array
						String token = authParts[1];
						UserDto userDto = redisTokenService.validateToken(token);

						if (userDto == null) {
							response.sendError(401, ApplicationConstants.UN_AUTHORISED_USER);
							return false;
						} else {
							redisTokenService.storeToken(token, userDto);
							return true;
						}
					}
				}
			}
			Boolean apiAuthStatus = this.validateAPIFromEtcVenue(request, response);
			if (apiAuthStatus != null) {
				return apiAuthStatus;
			}

			Long tokenTime = (Long) request.getSession().getAttribute(ApplicationConstants.TOKEN_TIME);
			String sessionToken = (String) request.getSession().getAttribute(ApplicationConstants.SECURED_TOKEN);
			if(sessionToken != null) {
				isSecured = true;
			}
			// Check whether request contains token or not.
			String securedToken = request.getHeader("securedtoken");
			if(sessionToken == null ) {
				response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
				return false;
			} 
			/**Authorization changes start here**/
			boolean timecardGetSkip = this.skipGetMethodFromTimecard(shortURL);

			UserDto userDto = (UserDto) request.getSession().getAttribute(ApplicationConstants.USER_INFO); 

			if(!commonURLs.contains(shortURL) && !userDto.isAdmin() 
					&& !shortURL.toLowerCase().contains("combo")
					&& !shortURL.toLowerCase().contains("commoncontroller")
					&& !shortURL.contains("noteController")
					&& !timecardGetSkip) {
				boolean status = this.getAuthorizationStatus(userDto, shortURL);
				if(!status) {
					response.sendError(401, ApplicationConstants.UN_AUTHORISED_USER);
					return false;
				}else {
					if((request.getParameterMap().containsKey("isExternalUser") || request.getParameterMap().containsKey("clientUser")) && 
							(request.getParameterMap().containsKey("clientId") || request.getParameterMap().containsKey("projectId")) ) {
						
						int isExternalUser = request.getParameterMap().containsKey("isExternalUser") && StringUtils.isNotBlank(request.getParameter("isExternalUser")) 
								? Integer.parseInt(request.getParameter("isExternalUser")) : (
										request.getParameterMap().containsKey("clientUser") && StringUtils.isNotBlank(request.getParameter("clientUser"))
										? Integer.parseInt(request.getParameter("clientUser")) : 0); 
						if(isExternalUser==1 && StringUtils.isNotBlank(request.getParameter("projectId")) && userDto.getProjectId()>0
								&& Integer.parseInt(request.getParameter("projectId"))!=userDto.getProjectId()) {
							return false;
						}else if (isExternalUser==1 && StringUtils.isNotBlank(request.getParameter("clientId")) &&	Integer.parseInt(request.getParameter("clientId"))!=userDto.getClientId()) {
							return false;
						}
					}
				}
			}else {
				if(!commonURLs.contains(shortURL) && !userDto.isAdmin() 
					&& shortURL.toLowerCase().contains("combo")) {
					if(request.getParameterMap().containsKey("eorId")) {
						
						int eorId = StringUtils.isNotBlank(request.getParameter("eorId")) ? Integer.parseInt(request.getParameter("eorId")) : 0;
						int isExternalUser = request.getParameterMap().containsKey("isExternalUser") && StringUtils.isNotBlank(request.getParameter("isExternalUser")) 
								? Integer.parseInt(request.getParameter("isExternalUser")) : (
										request.getParameterMap().containsKey("clientUser") && StringUtils.isNotBlank(request.getParameter("clientUser"))
										? Integer.parseInt(request.getParameter("clientUser")) : 0); 
									
						if (isExternalUser==1 && eorId>0 && userDto.getEorId()>0 && eorId != userDto.getEorId()) {
							return false;
						}else if(eorId>0 && userDto.getEorId()>0 && eorId != userDto.getEorId()) {
							return false;
						}
					}
				}
			}
			/**Authorization changes end here**/
			if (securedToken != null && !securedToken.isEmpty()) {
				isSecured = true;
				if (sessionToken == null || sessionToken.isEmpty() || !sessionToken.equals(securedToken)) {
					validRequest = false;
				} else {
					// Valid session expire time
					Long currentTime = new Date().getTime();
					Long timeLogin =((currentTime - (tokenTime == null?0:tokenTime)) / (1000*60));
					if ( timeLogin.intValue() <= 60) {//120
						request.getSession().setAttribute(ApplicationConstants.TOKEN_TIME, currentTime);
						validRequest = true;
					} else {
						request.getSession().removeAttribute(ApplicationConstants.SECURED_TOKEN);
						request.getSession().removeAttribute(ApplicationConstants.TOKEN_TIME);
						validRequest = false;
					}
				}
			}
			// If token is not exists, it is un-authorized request.
			if (!isSecured) {
				response.sendError(401, ApplicationConstants.UN_AUTHORISED_USER);
				return false;
			}
			// check token expire
			if (!validRequest) {
				response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
				return false;
				
			}
			return validRequest;
		} else if(isMainServer == false  && request.getRequestURL() != null && request.getRequestURL().toString().matches("(.*)CapsPay/(.*)Controller/(.*)")
				&& !request.getRequestURL().toString().contains("/loginController/")
				&& !request.getRequestURL().toString().contains("/logout")
				&& !request.getRequestURL().toString().contains("/login")
				&& !request.getRequestURL().toString().contains("/auth")){
				boolean status = this.getCokie(request);
				if(status == false) {
					response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
					return false;
				} else {
					return checkAuthorizationGtnRpt(request);
				}
			
		} else {
			return true;
		}

	}

	/**
	 * This method is used to get authorization status from Redis/ DB
	 * @author vyella
	 * @param userDto
	 * @param shortURL
	 * @return
	 * @throws Exception
	 */
	private boolean getAuthorizationStatus(UserDto userDto, String shortURL) throws Exception {
		Boolean status = false;
		try {
			int urlId = URLDetails.getUrlIdByURL(shortURL);
			// Checking Access from Redis
			if(userDto.getUserId() == null) {
				logger.info("User ID is null | AuthenticationTokenProcessingInterceptor->getAuthorizationStatus for "+shortURL);
				return false;
			}
			String key = userDto.getUserId() + "_" + urlId;
			status = userService.checkAccessToAPI(key);
			if(status == null) {
				status = userService.authorizeUser(userDto.getSecurables(), shortURL, userDto.getSecurityUserId());
				CompletableFuture.runAsync(() -> {
					try {
						userService.updateRedisDataBySecurable(userDto);
					} catch (Exception e) {
						commonDao.saveAPILog("getAuthorizationStatus","AuthenticationTokenProcessingInterceptor", "Exception in updateRedisDataBySecurable : "+ExceptionUtils.getStackTrace(e), "");
						logger.info("From Redis - "+e.getMessage()+"|"+e.getLocalizedMessage());
					}
					
				});
				return status;
			}

		} catch (Exception e) {
			//commonDao.saveAPILog("getAuthorizationStatus","AuthenticationTokenProcessingInterceptor", "Exception in getAuthorizationStatus : "+ExceptionUtils.getStackTrace(e), "");
			//If Redis services down or any error from Redis it will use below flow
			status = userService.authorizeUser(userDto.getSecurables(), shortURL, userDto.getSecurityUserId());
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());		
			logger.info(e.getMessage()+"|"+e.getLocalizedMessage());
        }
		if(status == null) {
			logger.info("Auth user status - "+status+"|"+userDto.getUserId());
			return false;
		}
		return status;
	}
	
	

	private boolean skipGetMethodFromTimecard(String shortURL) {
		boolean timecardGetSkip = false;
		String shortUrlroot= shortURL.split("/")[0];
		if(shortUrlroot.toLowerCase().contains("timecard")
				||shortUrlroot.contains("expenseController")
				||shortUrlroot.contains("deductionController")
				||shortUrlroot.contains("fringeController")) {
			String timeCardGet = shortURL.split("/")[1];
			if(timeCardGet.contains("get") || timeCardGet.contains("generateTcReport")) {
				timecardGetSkip = true;
			}
		}
		return timecardGetSkip;
	}

	private  boolean getCokie(HttpServletRequest request) throws Exception {
		Cookie[] cookies = request.getCookies();
		//StringBuilder builder = new StringBuilder();
		boolean status = false;
		if (cookies != null) {
			for (Cookie cookie : cookies) {
				if (cookie.getName().equals("CNC") ) {
					if(cookie.getValue() != null && cookie.getValue().length() > 0) {
						String value = CommonUtil.fetchLongTimeFromCookie(cookie.getValue());
						if(value != null) {
							Date date = new Date(Long.parseLong(value));
							long minutes = DateUtil.differenceTwoDatesInMinutes(new Date(), date);
							if(minutes >= 60) {
								return false;
							} else {
								return true;
							}
						} else {
							status = false;
						}
					}
				}
			}
		}
		logger.info("Status in getCookie : " + status);
		return status;
	}
	
	private  boolean checkAuthorizationGtnRpt(HttpServletRequest request) throws Exception {
		Cookie[] cookies = request.getCookies();
		boolean status = true;
		String shortURL = request.getRequestURL().toString().split("CapsPay/")[1];
		if(shortURL.contains("?")) {
			shortURL = shortURL.split("?")[0];
		}
		if (cookies != null) {
			for (Cookie cookie : cookies) {
				if(cookie.getName().equals("user") 
						&& (shortURL.contains("submitReportController")
						|| shortURL.contains("gtnController"))) {
					Boolean statusForAuth = false;
					String userId = URLDecoder.decode(cookie.getValue(), "UTF-8");
					try {
						 statusForAuth = userService.checkAuthorizationForGtnRpt(userId, shortURL);
					} catch (Exception e) {
						statusForAuth = userService.checkAuthorizationFromDB(userId, shortURL);
					}
					if(statusForAuth != null && statusForAuth == false) {
						return false;
					}
				}
			}
		}
		return status;
	}


	/**
	 * This method is used to validate token from ETC and venue interface services
	 * This is not related to CapsPay web application
	 * 
	 * @param request
	 * @param response
	 * @return Boolean
	 * @throws ParseException
	 * @throws IOException
	 */
	private Boolean validateAPIFromEtcVenue(HttpServletRequest request, HttpServletResponse response) throws ParseException, IOException {
		if(request.getRequestURL().toString().contains("/venueInterfaceController/")
				|| request.getRequestURL().toString().contains("/etcController/")
				|| request.getRequestURL().toString().contains("/eorEmployeeController/getPSDCode")
				|| request.getRequestURL().toString().contains("/projectLocationController/UpdateProjectLocation")
				|| request.getRequestURL().toString().contains("/fmsController/")
				|| request.getRequestURL().toString().contains("/externalController/")
		        || request.getRequestURL().toString().contains("/testController/")
				|| request.getRequestURL().toString().contains("/redisController/")) {

			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");

			if ("PROD".equals(serverEnvironment) && request.getRequestURL().toString().contains("/testController/")) {
				return false;
			}
			String authHeader = request.getHeader("Authorization");
			Date date = null;
			if (authHeader == null) {
				return sendErrorResponse(response);
			}
			// Split the authorization header to extract the token
			String[] authParts = authHeader.split(" ");

			// Check if the authorization header is missing or in an invalid format
			if (authParts.length != 2) {
				return sendErrorResponse(response);
			}

			// Extract the token from the split array
			String token = authParts[1];
			commonDao.saveAPILog("validateAPIFromEtcVenue","AuthenticationTokenProcessingInterceptor", "Token received for validation : "+token, "");
			if (token != null) {
				String decoded = Base64Util.decode(token);
				String dateStr = decoded.split(ApplicationConstants.TK_SEPERATOR)[1];
				SimpleDateFormat formatter = new SimpleDateFormat("E MMM dd yyyy HH:mm:ss");
				date = formatter.parse(dateStr);
				long minutes = com.capspay.utils.DateUtil.differenceTwoDatesInMinutes(new Date(), date);
				if (minutes >= 240) {
					response.sendError(401, ApplicationConstants.SESSOIN_TIME_OUT);
					return false;
				} else {
					return true;
				}
			}else{
				return sendErrorResponse(response);
			}
		}
		return null;
	}

	private boolean isSwaggerRequest(HttpServletRequest request) {
		String url = request.getRequestURL().toString();
		return url.contains("swagger-ui.html") || url.contains("/swagger-ui/") ||
				url.contains("/swagger-resources") || url.contains("/v2/api-docs") ||
				url.contains("/webjars/");
	}

	private static List<String> commonURLs = new ArrayList<String>(){
		/**
		 * Common url's
		 */
		private static final long serialVersionUID = 1L;
		{
			add("commonController/getCountryList");
			add("commonController/getStateList");
			add("lookupController/getContractTypeList");
			add("clientsController/getCurrentClientDetailByClientId");
			add("trackingKeySetController/getCurrentTrackingKeySetDetailByTrackingKeySetId");
			add("projectController/getCurrentProjectDetailByProjectId");
			add("batchController/getCurrentBatchDetailByBatchId");
			add("batchController/getCurrentBatchDetailByBatchId");
			add("batchController/getCurrentBatchDetailByBatchId");
			add("timecardController/checkTimecardsHasNullEmployeeId");
			add("timecardController/pointZeroReport");
			add("timecardController/saveOrUpdateProjectEmployeeDetails");
			add("invoiceController/getInvoiceDataById");
		}

	};
	private boolean sendErrorResponse(HttpServletResponse response) throws IOException {
		response.sendError(400, ApplicationConstants.INVALID_REQUEST);
		return false;
	}

}