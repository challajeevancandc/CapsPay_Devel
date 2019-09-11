package com.capspay.config;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.Duration;
import java.util.Date;
import java.util.ResourceBundle;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.web.servlet.handler.HandlerInterceptorAdapter;

import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Base64Util;
import com.okta.jwt.AccessTokenVerifier;
import com.okta.jwt.Jwt;
import com.okta.jwt.JwtVerificationException;
import com.okta.jwt.JwtVerifiers;

@PropertySource("file:///var/capspay/login.properties")
public class AuthenticationTokenProcessingInterceptor extends HandlerInterceptorAdapter {
	
	@Autowired
	Environment environment;
	
	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
		boolean validRequest = true;
		Boolean isNonOktaRequest = true;
		if(request.getHeader("isExternal") != null) {
    		isNonOktaRequest = Boolean.parseBoolean(request.getHeader("isExternal") );
    	}
		try {
			if(isNonOktaRequest == false) {
				this.getUserFromOktaToken(request);
			} else {
				this.validateToken(request);
			}
		} catch (Exception e) {
			throw new Exception("Session Expired");
		}
		
		if (!validRequest) {
			System.out.println("Request is not a valid one");
			response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
			return false;
		}
		return true;

	}
	
	private void validateToken(HttpServletRequest request) throws  ParseException {
		Date date = null;
		if(request.getHeader("Authorization") != null ) {
			String token = request.getHeader("Authorization").split(" ")[1];

			String decoded = Base64Util.decode(token);
			String dateStr = decoded.split(ApplicationConstants.PWD_ENCRYPT_KEY)[1];
			SimpleDateFormat formatter =new SimpleDateFormat("E MMM dd yyyy HH:mm:ss");  
			date = formatter.parse(dateStr);
			if(request.getSession().getAttribute("expiredTime") != null) {
				Date date1 = (Date) request.getSession().getAttribute("expiredTime");
				long minutes = com.capspay.utils.DateUtil.differenceTwoDatesInMinutes(new Date(), date1);
				System.out.println(minutes);
				if(minutes >= 240) {
					throw new RuntimeException("Token expired");
				} 
			}

		}
		request.getSession().setAttribute("expiredTime", date);

	}
	
	
	private String getUserFromOktaToken(HttpServletRequest request) throws RuntimeException  {
    	try {
    		if(request.getHeader("Authorization") != null ) {
    			String token = request.getHeader("Authorization").split(" ")[1];
    			String decoded = Base64Util.decode(token);
    			String acessTokenWithUname = decoded.split(ApplicationConstants.PWD_ENCRYPT_KEY)[0];
    			String accessToken = acessTokenWithUname.split(":")[1];
    			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
        		String issuer = resource.getString("issuer");
                AccessTokenVerifier jwtVerifier = JwtVerifiers.accessTokenVerifierBuilder()
                		.setIssuer(issuer).setAudience("api://capspay")
                		.setConnectionTimeout(Duration.ofSeconds(100)) // defaults to 1000ms
                		.setReadTimeout(Duration.ofSeconds(1)) // defaults to 1000ms
                		.build();
                Jwt jwt = jwtVerifier.decode(accessToken);
                String oktaExpireDate = jwt.getExpiresAt().toString();
                String oktaUserId = (String) jwt.getClaims().get("sub");
                return oktaUserId;
    		}
    		return null;
    		
		} catch (JwtVerificationException e) {
			throw new RuntimeException("Token expired");
		}
		
	}


}