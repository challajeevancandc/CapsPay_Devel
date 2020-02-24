package com.capspay.config;

import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.web.servlet.handler.HandlerInterceptorAdapter;

import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Base64Util;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;

@PropertySource("file:///var/capspay/login.properties")
public class AuthenticationTokenProcessingInterceptor extends HandlerInterceptorAdapter {

	@Autowired
	Environment environment;

	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
		boolean validRequest = true;
		boolean isMainServer = "Y".equals(environment.getProperty("MAIN_SERVER"));
		response.setHeader("Server", "***");

		//System.out.println("isMainServer : " + isMainServer);
		// No security for Java scripts and login page.
		if (isMainServer && request.getRequestURL() != null && request.getRequestURL().toString().matches("(.*)CapsPay/(.*)Controller/(.*)")
				&& !request.getRequestURL().toString().contains("/loginController/")
				&& !request.getRequestURL().toString().contains("/logout")
				&& !request.getRequestURL().toString().contains("/login")
				&& !request.getRequestURL().toString().contains("/auth")) {
			//this.getCokie(request);
			boolean isSecured = false;

			//Validating ETC and Venue interface API's
			Boolean apiAuthStatus = this.validateAPIFromEtcVenue(request, response);
			if(apiAuthStatus != null) {
				return apiAuthStatus;
			}

			Long tokenTime = (Long) request.getSession().getAttribute(ApplicationConstants.TOKEN_TIME);
			String sessionToken = (String) request.getSession().getAttribute(ApplicationConstants.SECURED_TOKEN);
			//System.out.println("tokenTime :: " + tokenTime);
			if(sessionToken != null) {
				isSecured = true;
			}
			// Check whether request contains token or not.
			String securedToken = request.getHeader("securedtoken");

			if(sessionToken == null ) {
				//System.out.println("CapsPay session fail session id null");
				response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
				return false;
			} 
			if (securedToken != null && !securedToken.isEmpty()) {
				isSecured = true;
				if (sessionToken == null || sessionToken.isEmpty() || !sessionToken.equals(securedToken)) {
					validRequest = false;
				} else {
					// Valid session expire time
					Long currentTime = new Date().getTime();
					Long timeLogin =((currentTime - (tokenTime == null?0:tokenTime)) / (1000*60));
					if ( timeLogin.intValue() <= 120) {
						request.getSession().setAttribute(ApplicationConstants.TOKEN_TIME, currentTime);
						validRequest = true;
					} else {
						//System.out.println("****************Session expired for timeout******************");
						request.getSession().removeAttribute(ApplicationConstants.SECURED_TOKEN);
						request.getSession().removeAttribute(ApplicationConstants.TOKEN_TIME);
						validRequest = false;
					}
				}
			}
			//System.out.println("securedToken :: " +  securedToken);

			//System.out.println("sessionToken :: " +  sessionToken);
			// If token is not exists, it is un-authorized request.
			if (!isSecured) {
				//System.out.println("User not authorize this API");
				response.sendError(401, ApplicationConstants.UN_AUTHORISED_USER);
				return false;
			}
			// check token expire
			if (!validRequest) {
				//System.out.println("Request is not a valid one");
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
				return true;
			}
		} else {
			return true;
		}

	}

	private  boolean getCokie(HttpServletRequest request) {
		Cookie[] cookies = request.getCookies();
		//StringBuilder builder = new StringBuilder();
		boolean status = false;
		if (cookies != null) {
			for (Cookie cookie : cookies) {
				//builder.append(cookie.getName()).append(":").append(cookie.getValue()).append(",");
				if (cookie.getName().equals("CNC") ) {
					if(cookie.getValue() != null && cookie.getValue().length() > 0) {
						String value = CommonUtil.fetchLongTimeFromCookie(cookie.getValue());
						if(value != null) {
							Date date = new Date(Long.parseLong(value));
							long minutes = DateUtil.differenceTwoDatesInMinutes(new Date(), date);
							if(minutes >= 120) {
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
			//	System.out.println(builder.toString());
		}
		//System.out.println("Cookie not found");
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
				|| request.getRequestURL().toString().contains("/fmsController/")) {
			String authHeader = request.getHeader("Authorization");
			Date date = null;
			if(authHeader == null) {
				response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
				return false;
			}
			String token = authHeader.split(" ")[1];
			String decoded = Base64Util.decode(token);
			String dateStr = decoded.split(ApplicationConstants.PWD_ENCRYPT_KEY)[1];
			SimpleDateFormat formatter =new SimpleDateFormat("E MMM dd yyyy HH:mm:ss");  
			date = formatter.parse(dateStr);
			long minutes = com.capspay.utils.DateUtil.differenceTwoDatesInMinutes(new Date(), date);
			//System.out.println(minutes);
			if(minutes >= 240) {
				response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
				return false;
			} else {
				return true;
			}
		}
		return null;
	}

}