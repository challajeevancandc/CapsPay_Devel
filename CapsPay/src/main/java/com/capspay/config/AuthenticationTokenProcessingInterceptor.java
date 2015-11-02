package com.capspay.config;

import java.util.Date;
import java.util.Enumeration;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.web.servlet.handler.HandlerInterceptorAdapter;

import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CapsPayCache;

public class AuthenticationTokenProcessingInterceptor extends HandlerInterceptorAdapter {
	
	@SuppressWarnings("unchecked")
	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
		boolean validRequest = true;
		// No security for Java scripts and login page.
		if (request.getRequestURL() != null && request.getRequestURL().toString().matches("(.*)CapsPay/(.*)Controller/(.*)")
				&& !request.getRequestURL().toString().contains("/loginController/")) {
			Enumeration<String> parameterNames = request.getHeaderNames();
			boolean isSecured = false;
			// Check whether request contains token or not.
			System.out.println( request.getHeader("securedtoken"));
			
			String securedToken = request.getHeader("securedtoken");
			if (securedToken != null && !securedToken.isEmpty()) {
				isSecured = true;
				if (CapsPayCache.securedTokenCache == null || CapsPayCache.securedTokenCache.isEmpty() || !CapsPayCache.securedTokenCache.containsKey(securedToken)) {
					validRequest = false;
				} else {
					// Valid request and update the time
					Long currentTime = new Date().getTime();
					
					// 30 min session
					if (((currentTime - CapsPayCache.securedTokenCache.get(securedToken)) / (1000*60)) <= 30) {
						 CapsPayCache.securedTokenCache.put(securedToken, currentTime);
						 validRequest = true;
					} else {
						CapsPayCache.securedTokenCache.remove(securedToken);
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
		} else {
			return true;
		}

	}

}