package com.capspay.config;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.Duration;
import java.util.Date;
import java.util.ResourceBundle;

import javax.servlet.http.HttpServletRequest;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import com.capspay.JRScriptlet.DateUtil;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.PasswordEncryptionService;
import com.okta.jwt.AccessTokenVerifier;
import com.okta.jwt.Jwt;
import com.okta.jwt.JwtVerificationException;
import com.okta.jwt.JwtVerifiers;
/**
 * @author vyella
 */
public class CustomPasswordEncoder implements PasswordEncoder {
	private String salt;
	
	public CustomPasswordEncoder(String salt) {
		super();
		this.salt = salt;
	}
	
    @Override
    public String encode(CharSequence rawPassword) {
    	System.out.println(salt + "  Inside encode " + rawPassword);
    	 String hashed = PasswordEncryptionService.getSHA512SecurePassword(rawPassword.toString(), salt);
        return hashed;
    }
    @Override
    public boolean matches(CharSequence rawPassword, String encodedPassword) {
    	HttpServletRequest request  = ((ServletRequestAttributes)RequestContextHolder.getRequestAttributes()).getRequest();
    	Boolean isNonOktaRequest = true;
    	String rPWD = rawPassword.toString().split(ApplicationConstants.PWD_ENCRYPT_KEY)[0];
    	
    	String dateStr = rawPassword.toString().split(ApplicationConstants.PWD_ENCRYPT_KEY)[1];
    	
    	
    
    	
    	if(request.getHeader("isExternal") != null) {
    		isNonOktaRequest = Boolean.parseBoolean(request.getHeader("isExternal") );
    	}
    	String encodePWD = encodedPassword.split(ApplicationConstants.PWD_ENCRYPT_KEY)[0];
    	String salt = encodedPassword.split(ApplicationConstants.PWD_ENCRYPT_KEY)[1];
    	String encrypted = null;
    	if(isNonOktaRequest == false) {
    		String user = this.getUserFromOktaToken(rPWD);
    		System.out.println("user  : " + user);
    		if(user == null) {
    			throw new RuntimeException("User not found");
    		}
    		encrypted = encodePWD;
    		
    	} else {
    		this.expireTokenValidation(rPWD, dateStr);
    		encrypted = PasswordEncryptionService.getSHA512SecurePassword(rPWD, salt);
    	}
        if(encodePWD.equals(encrypted)) {
        	return true;
        } else {
        	return false;
        }
    }
    
    private void expireTokenValidation(String rPWD, String dateStr) {
    	SimpleDateFormat formatter =new SimpleDateFormat("E MMM dd yyyy HH:mm:ss");  
    	try {
			Date date = formatter.parse(dateStr);
			long minutes = com.capspay.utils.DateUtil.differenceTwoDatesInMinutes(new Date(), date);
			if(minutes > 240) {
				throw new RuntimeException("Token Expired");
			} 
			System.out.println(date.getTime());
		} catch (ParseException e) {
			e.printStackTrace();
		}
	}

	public String getUserFromOktaToken(String acessToken) throws RuntimeException  {
    	try {
    		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
    		String issuer = resource.getString("issuer");
            AccessTokenVerifier jwtVerifier = JwtVerifiers.accessTokenVerifierBuilder()
            		.setIssuer(issuer).setAudience("api://capspay")
            		.setConnectionTimeout(Duration.ofSeconds(100)) // defaults to 1000ms
            		.setReadTimeout(Duration.ofSeconds(1)) // defaults to 1000ms
            		.build();
            Jwt jwt = jwtVerifier.decode(acessToken);
            String oktaExpireDate = jwt.getExpiresAt().toString();
            String oktaUserId = (String) jwt.getClaims().get("sub");
            return oktaUserId;
		} catch (JwtVerificationException e) {
			throw new RuntimeException("Token expired");
		}
		
	}
    
    
}