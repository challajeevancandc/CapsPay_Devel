//package com.capspay.config;
//
//import javax.servlet.http.HttpServletRequest;
//import javax.servlet.http.HttpServletResponse;
//
//import org.springframework.beans.factory.annotation.Autowired;
//import org.springframework.context.annotation.PropertySource;
//import org.springframework.core.env.Environment;
//import org.springframework.web.servlet.handler.HandlerInterceptorAdapter;
//
//@PropertySource("file:///var/capspay/login.properties")
//public class AuthenticationTokenProcessingInterceptor extends HandlerInterceptorAdapter {
//	
//	@Autowired
//	Environment environment;
//	
//	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
//		boolean validRequest = true;
//		
//		boolean isMainServer = "Y".equals(environment.getProperty("MAIN_SERVER"));
//		
//		
//		// No security for Java scripts and login page.
////		if (isMainServer && request.getRequestURL() != null && request.getRequestURL().toString().matches("(.*)CapsPay/(.*)Controller/(.*)")
////				&& !request.getRequestURL().toString().contains("/loginController/")
////				&& !request.getRequestURL().toString().contains("/loginController/changePassword")	
////				&& !request.getRequestURL().toString().contains("/logout")) {
////			boolean isSecured = false;
////			Long tokenTime = (Long) request.getSession().getAttribute(ApplicationConstants.TOKEN_TIME);
////			String sessionToken = (String) request.getSession().getAttribute(ApplicationConstants.SECURED_TOKEN);
////			if(sessionToken != null) {
////				isSecured = true;
////			}
////			// Check whether request contains token or not.
////			String securedToken = request.getHeader("securedtoken");
////			
////			if(securedToken == null) {
////				securedToken = request.getParameter("securedToken");
////			}
////			if(sessionToken == null ) {
////				response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
////				return false;
////			}
////			if (securedToken != null && !securedToken.isEmpty()) {
////				isSecured = true;
////				//System.out.println("cache  : " + sessionToken);
////				if (sessionToken == null || sessionToken.isEmpty() || !sessionToken.equals(securedToken)) {
////					if(CapsPayOktaCache.securedTokenCache != null && CapsPayOktaCache.securedTokenCache.containsKey(securedToken)) {
////						//System.out.println(" Toke exist in okta :::: " + request.getRequestURL());
////					} else {
////						//System.out.println(" Security token is not null but securedTokenCache not have token" + request.getRequestURL());
////						validRequest = false;
////					}
////				} else {
////					
////					// Valid request and update the time
////					Long currentTime = new Date().getTime();
////					Long timeLogin =((currentTime - (tokenTime == null?0:tokenTime)) / (1000*60));
////					//System.out.println("timeLogin after calc :::: "  + timeLogin);
////					String oktaExpireDate = LoginServiceImpl.oktaExpireDate;
////					//System.out.println("Okta session expire time : " + oktaExpireDate);
////					if (oktaExpireDate != null && !oktaExpireDate.isEmpty() && securedToken.length() > 128) {
////						SimpleDateFormat inputFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'");
////						Date date = inputFormat.parse(oktaExpireDate);
////						if (currentTime <= date.getTime()) {
////							request.getSession().setAttribute(ApplicationConstants.TOKEN_TIME, currentTime);
////							validRequest = true;
////						} else {
////							System.out.println("Okta session expired");
////							validRequest = false;
////						}
////					}
////					// 240 min session
////					else if ( timeLogin.intValue() <= 240) {
////						request.getSession().setAttribute(ApplicationConstants.TOKEN_TIME, currentTime);
////						validRequest = true;
////					} else {
////						System.out.println("****************Session expired for timeout******************");
////						request.getSession().removeAttribute(ApplicationConstants.SECURED_TOKEN);
////						request.getSession().removeAttribute(ApplicationConstants.TOKEN_TIME);
////						validRequest = false;
////					}
////				}
////			}	
////			// If token is not exists, it is un-authorized request.
////			if (!isSecured) {
////				System.out.println("User not authorize this API");
////				response.sendError(401, ApplicationConstants.UN_AUTHORISED_USER);
////				return false;
////			}
////			// check token expire
////			if (!validRequest) {
////				System.out.println("Request is not a valid one");
////				response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
////				return false;
////			}
////			return validRequest;
////		} else {
////		}
//		return true;
//
//	}
//
//}
