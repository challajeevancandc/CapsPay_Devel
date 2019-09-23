package com.capspay.config;

import java.text.SimpleDateFormat;
import java.util.Date;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.web.servlet.handler.HandlerInterceptorAdapter;

import com.capspay.service.login.impl.LoginServiceImpl;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CapsPayCache;
import com.capspay.utils.CapsPayOktaCache;

@PropertySource("file:///var/capspay/login.properties")
public class AuthenticationTokenProcessingInterceptor extends HandlerInterceptorAdapter {
	
	@Autowired
	Environment environment;
	
	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
		boolean validRequest = true;
		
		boolean isMainServer = "Y".equals(environment.getProperty("MAIN_SERVER"));
		
		// No security for Java scripts and login page.
		if (isMainServer && request.getRequestURL() != null && request.getRequestURL().toString().matches("(.*)CapsPay/(.*)Controller/(.*)")
				&& !request.getRequestURL().toString().contains("/loginController/")
				&& !request.getRequestURL().toString().contains("/loginController/changePassword")	
				&& !request.getRequestURL().toString().contains("/venueInterfaceController/")
				&& !request.getRequestURL().toString().contains("/etcController/")
				&& !request.getRequestURL().toString().contains("/contractUnionScheduleOccupationScaleController/exportScaleRates")
				&& !request.getRequestURL().toString().contains("/timecardController/displayReport")
				&& !request.getRequestURL().toString().contains("/timecardController/pointZeroReport")
				&& !request.getRequestURL().toString().contains("/timecardController/auditReport")
				&& !request.getRequestURL().toString().contains("/submitReportController/displaySubmitReport")
				&& !request.getRequestURL().toString().contains("/gtnController/displayReport")
				&& !request.getRequestURL().toString().contains("/submitReportController/getEmployeeInquiryForCsv")
				&& !request.getRequestURL().toString().contains("/submitReportController/getMonthlyWageCountListCsv")
				&& !request.getRequestURL().toString().contains("/submitReportController/getBatchInquiryListCsv")
				&& !request.getRequestURL().toString().contains("/submitReportController/getEmployeeWorkedByStateListCsv")
				&& !request.getRequestURL().toString().contains("/eorSUIController/getEorSUIListExport")
				&& !request.getRequestURL().toString().contains("/billingSuiController/getBillingSuiListExport")
				&& !request.getRequestURL().toString().contains("/eorSUIController/importEorSui")
				&& !request.getRequestURL().toString().contains("/submitReportController/getEmployeeCheckListCsv")
				&& !request.getRequestURL().toString().contains("/clientbillingSuiController/getClientBillingSuiListExport")
				&& !request.getRequestURL().toString().contains("/clientbillingSuiController/importClientBillingSui")
				&& !request.getRequestURL().toString().contains("/wcGroupDetailsController/getWcGroupDetailExportList")
				&& !request.getRequestURL().toString().contains("/clientProtocolController/getClientProtocolList") 
				&& !request.getRequestURL().toString().contains("/sickTimeZipCodesController/downloadSample")
				&& !request.getRequestURL().toString().contains("/sickTimeZipCodesController/getSickTimeZipCodesList")
				&& !request.getRequestURL().toString().contains("/sickTimeZipCodesController/saveOrUpdateSickTimeZipCodes")
				&& !request.getRequestURL().toString().contains("/sickTimeZipCodesController/importSickTimeZipCodes")
				&& !request.getRequestURL().toString().contains("/costGroupDetailController/exportCostCodeDetails")
				&& !request.getRequestURL().toString().contains("/costGroupDetailController/importCostGroupDetails")
				&& !request.getRequestURL().toString().contains("/costGroupDetailController/exportOverheadDetails")
				
				) {
			boolean isSecured = false;
			// Check whether request contains token or not.
			String securedToken = request.getHeader("securedtoken");
			//System.out.println(LoginServiceImpl.oktaExpireDate + "securedToken :::    " + (securedToken !=null ?securedToken.length() : 0));
			
			if (securedToken != null && !securedToken.isEmpty()) {
				isSecured = true;
				//System.out.println("cache  : " + CapsPayCache.securedTokenCache);
				
				if (CapsPayCache.securedTokenCache == null || CapsPayCache.securedTokenCache.isEmpty() || !CapsPayCache.securedTokenCache.containsKey(securedToken)) {
					if(CapsPayOktaCache.securedTokenCache != null && CapsPayOktaCache.securedTokenCache.containsKey(securedToken)) {
						System.out.println(" Toke exist in okta :::: " + request.getRequestURL());
					} else {
						System.out.println(" Security token is not null but securedTokenCache not have token" + request.getRequestURL());
						validRequest = false;
					}
				} else {
					
					// Valid request and update the time
					Long currentTime = new Date().getTime();
					Long timeLogin =((currentTime - CapsPayCache.securedTokenCache.get(securedToken)) / (1000*60));
					System.out.println("timeLogin after calc :::: "  + timeLogin);
					String oktaExpireDate = LoginServiceImpl.oktaExpireDate;
					System.out.println("Okta session expire time : " + oktaExpireDate);
					if (oktaExpireDate != null && !oktaExpireDate.isEmpty() && securedToken.length() > 128) {
						SimpleDateFormat inputFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'");
						Date date = inputFormat.parse(oktaExpireDate);
						if (currentTime <= date.getTime()) {
							CapsPayCache.securedTokenCache.put(securedToken, currentTime);
							validRequest = true;
						} else {
							System.out.println("Okta session expired");
							validRequest = false;
						}
					}
					// 240 min session
					else if ( timeLogin.intValue() <= 240) {
						 CapsPayCache.securedTokenCache.put(securedToken, currentTime);
						 validRequest = true;
					} else {
						System.out.println("****************Session expired for timeout******************");
						CapsPayCache.securedTokenCache.remove(securedToken);
						validRequest = false;
					}
				}
			}	
			// If token is not exists, it is un-authorized request.
			if (!isSecured) {
				System.out.println("User not authorize this API");
				response.sendError(401, ApplicationConstants.UN_AUTHORISED_USER);
				return false;
			}
			// check token expire
			if (!validRequest) {
				System.out.println("Request is not a valid one");
				response.sendError(440, ApplicationConstants.SESSOIN_TIME_OUT);
				return false;
			}
			return validRequest;
		} else {
			return true;
		}

	}

}