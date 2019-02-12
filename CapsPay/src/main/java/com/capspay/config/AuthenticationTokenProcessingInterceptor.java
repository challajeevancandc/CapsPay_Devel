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
				) {
			boolean isSecured = false;
			// Check whether request contains token or not.
			String securedToken = request.getHeader("securedtoken");

			if (securedToken != null && !securedToken.isEmpty()) {
				isSecured = true;
				if (CapsPayCache.securedTokenCache == null || CapsPayCache.securedTokenCache.isEmpty() || !CapsPayCache.securedTokenCache.containsKey(securedToken)) {
					validRequest = false;
				} else {
					// Valid request and update the time
					Long currentTime = new Date().getTime();
					String oktaExpireDate = LoginServiceImpl.oktaExpireDate;
					if (oktaExpireDate != null && !oktaExpireDate.isEmpty()) {
						SimpleDateFormat inputFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'");
						Date date = inputFormat.parse(oktaExpireDate);
						if (currentTime <= date.getTime()) {
							CapsPayCache.securedTokenCache.put(securedToken, currentTime);
							validRequest = true;
						}
					}
					// 240 min session
					else if (((currentTime - CapsPayCache.securedTokenCache.get(securedToken)) / (1000*60)) <= 240) {  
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