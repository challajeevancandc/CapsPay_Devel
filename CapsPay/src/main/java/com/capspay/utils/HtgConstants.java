package com.capspay.utils;

import java.math.BigDecimal;

public class HtgConstants {

	public static final String RATE_UNIT_DAY = "D";
	public static final String RATE_UNIT_WEEK = "W";
	public static final String RATE_UNIT_HOUR = "H";

	public static final String PAY_TYPE_REG_CODE = "REG";
	public static final String PAY_TYPE_REG = "10";
	public static final BigDecimal MULTIPLIER_100X = new BigDecimal(100);
	public static final BigDecimal MULTIPLIER_150X = new BigDecimal(150);
	public static final BigDecimal MULTIPLIER_200X = new BigDecimal(200);

	public static final BigDecimal MINUTES_IN_HOUR = new BigDecimal(60);
	
	public static final BigDecimal HOURS_24 = new BigDecimal(24);
	
	public static final BigDecimal NUMBER_2 = new BigDecimal(2);

	public static final String TC_STATUS_WORK = "Work";
	public static final String TC_STATUS_PREP = "PREP";
	public static final String TC_STATUS_HOA = "HOA";
	public static final String TC_STATUS_TRAVEL = "TRVD";
	public static final String TC_STATUS_HOL = "HOL";
	public static final String TC_STATUS_HOL_NO_PAY = "HOLNOPAY";
	public static final String TC_STATUS_HOL_PAY = "HOLPAY";
	public static final String TC_STATUS_DOWN = "DOWN";

	public static final String TC_TYPE_CREW = "CREW";
	public static final String TC_TYPE_VENUE = "VENUE";
	public static final String TC_TYPE_SAG = "SAG";
	public static final String TC_TYPE_7DAY_SAG = "7DSAG";

	public static final String PUNCH_TYPE_WORK = "WORK";
	public static final String PUNCH_TYPE_MEAL = "MEAL";
	public static final String PUNCH_TYPE_WORK_MEAL = "WORKMEAL";
	
	// COD BANDS
	public static final String COD_PAY_ADDL_DAY = "PayAddlDay";
	public static final String COD_NO_PAY_BUT_GUAR = "NoPayButGuar";
	public static final String COD_DAY6 = "DAY6";
	public static final String COD_DAY7 = "DAY7";
	public static final String COD_PAY_MIN = "PayMin";
	public static final String COD_DOUBLE_MULTS = "DoubleMults";
	
	public static int 	MAX_PRIOR_DAYS = 3;
	
	public static String STR_DAY1_TO_6 = "DY1-6";
	
	public static String STR_GUAR = "GUAR";
	public static String STR_MCALL = "MCALL";
	public static String STR_MCALD = "MCALD";
	public static String STR_FLATG = "FLATG";
	public static String STR_FLATD = "FLATD";
	public static String STR_WORKD = "WORKD";
	public static String STR_WORKG = "STR_WORKG";
	public static String STR_HALF = "HALF";
	
}

