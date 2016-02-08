package com.capspay.utils;

import java.math.BigDecimal;

/**
 * This class is used to get Application Constants
 * 
 * @author kshahu
 * 
 */
public class ApplicationConstants {

	public static final boolean SUCCESS = true;
	public static final boolean FAILURE = false;
	public static final String FAILED_MSG = "Server error occurred.";
	public static final String SAVE_MSG = "Saved successfully.";
	public static final String DELETE_MSG = "Deleted successfully.";
	public static final String UPDATE_MSG = "Updated successfully.";
	public static final String STATUS_CODE = "Ok";
	public static final String COPY = "-Copy";
	public static final String EFFECTIVE_DATE = "2008-01-01";
	
	public static final String STR_CAMMA = ",";
	public static final String STR_PERIOD = ".";
	public static final String STR_COMMA_SPACE = ", ";
	public static final String EMPTY_STRING = "";
	public static final String EMPTY_SPACE = " ";
	
	public static final String CONCURRENCY_ERROR = "Some other user modified the data, Please refresh and save again.";
	public static final String CANNOT_DELETE_OCCUPATION_MSG = "This Schedule Occupation is in use and cannot be deleted";
	public static final String CANNOT_DELETE_SCHEDULE_MSG = "Cannot remove schedule - it is in use in batch ";
	
	// token based security
	public static final String SECURED_TOKEN = "securedToken";
	public static final String UN_AUTHORISED_USER = "Un-authorized access.";
	public static final String SESSOIN_TIME_OUT = "Your session is expired/timeout. Please login again.";
	
	// Login message
	public static final String ACCOUNT_LOCKED = "Your account has been locked.  Please contact a system administrator, or the account will automatically unlock in 30 minutes";
	public static final String OTP_EXPIRED = "Your one time password is expired. Please contact system administrator.";
	public static final String PWD_EXPIRED = "Your Passowrd is expired. Please change the password.";
	public static final String PWD_HISTORY_ERROR = "The new password must be unique over the last 10 passwords.";
	public static final String INVALID_CREDENTIALS = "Invalid username or password";
	
	public static final String ADMIN = "Admin";
	
	public static final String OTP = "One Time Password";
	public static final String FROM_ADDRESS = "CapsPay_System <capspay@capspayroll.com>";
	

	public static final BigDecimal ZERO = new BigDecimal("0");
	
	public static final String RATE_UNIT_DAY = "D";
	public static final String RATE_UNIT_WEEK = "W";
	public static final String RATE_UNIT_HOUR = "H";
	
	public static final String PAY_TYPE_REG_CODE = "REG";
	public static final String PAY_TYPE_REG = "10";	
	public static final BigDecimal MULTIPLIER_100X = new BigDecimal("100");
	
	public static final BigDecimal MINUTES_IN_HOUR = new BigDecimal("60");
	
	public static final String  TC_STATUS_WORK = "Work";
	public static final String  TC_STATUS_PREP = "PREP";
	public static final String  TC_STATUS_HOA = "HOA";
	public static final String  TC_STATUS_TRAVEL = "TRVD";
	public static final String  TC_STATUS_HOL = "HOL";
	public static final String  TC_STATUS_HOL_NO_PAY = "HOLNOPAY";
	public static final String  TC_STATUS_HOL_PAY = "HOLPAY";
	public static final String  TC_STATUS_DOWN = "DOWN";

	public static final String 	TC_TYPE_CREW = "CREW";
	public static final String 	TC_TYPE_VENUE = "VENUE";
	public static final String 	TC_TYPE_SAG = "SAG";
	public static final String 	TC_TYPE_7DAY_SAG = "7DSAG";
	
	public static final String MEAL = "MEAL";
	public static final String WORK_MEAL = "WORKMEAL";
	
	
	
	
}
