package com.capspay.utils;

import java.math.BigDecimal;

public class GtnConstants {

	public static final BigDecimal FUTA_RATE = new BigDecimal("0.006");
	public static final String TAX_CODE_FEDERAL = "00-000-0000";
	public static final String TAX_CODE_MEDICARE = "00-000-0000-MEDI-000";
	public static final String TAX_CODE_MEDICARE2 = "00-000-0000-MEDI2-000";
	public static final String TAX_CODE_FIT = "00-000-0000-FIT-000";
	public static final String TAX_CODE_FUTA = "00-000-0000-ER_FUTA-000";
	public static final String TAX_CODE_FUTA_SUPP = "00-000-0000-ER_FUTA-SUP";
	public static final String TAX_CODE_FICA = "00-000-0000-FICA-000";
	public static final String TAX_CODE_CA_FIT = "99-000-0000-CA_FIT-000";
	public static final String TAX_CODE_ER_POP = "32-000-0000-ER_POP-003";
	public static final String TAX_CODE_OR_TRANSIT = "41-000-0000-TRANS-000";
	
	public static final String TAX_CODE_SIT = "-000-0000-SIT-000";
	public static final String CORP_EMPLOYEE = "CORP";
	public static final String EOR = "EOR";
	public static final String BILLING = "BILLING";
	public static final String TAX_SIT_CORP_END = "SIT-CORP";
	
	
	public static final String STR_MEDI = "MEDI-";
	public static final String STR_FICA = "FICA-";
	public static final String STR_ZERO = "00";
	public static final String STR_3_ZERO = "000";
	public static final String STR_4_ZERO = "0000";
	public static final String STR_5_ZERO = "00000";
	
	public static final String DEFAULT_LOC_CODE = "99-999-999999";
	public static final String DEFAULT_TAX_CODE = "-000-0000";
	public static final String DEFAULT_STATE_CODE = "XX";
	
	public static final String PAY_FREQUENCY_DAY = "D";
	public static final String PAY_FREQUENCY_WEEKLY = "W";
	public static final String PAY_FREQUENCY_BIWEEKLY = "BW";
	public static final String PAY_FREQUENCY_MONTHLY = "M";
	public static final String PAY_FREQUENCY_SEMI_MONTHLY = "SM";
	public static final String PAY_FREQUENCY_QUERTERLY = "Q";
	public static final String PAY_FREQUENCY_SEMI_ANNUALLY = "SA";
	public static final String PAY_FREQUENCY_ANNUALLY = "A";
	public static final String STR_HOURS = "H";
	public static final String GEORGIA = "GA";
	public static final String MASSACHUSETTS = "MA";
	public static final String MONTANA = "MT";
	public static final String NEW_JERSEY = "NJ";
	public static final String NON_CITIZEN = "N";
	public static final String CNTRY_CA = "CA";
	public static final String CNTRY_CAN = "CAN";
	public static final String CNTRY_US = "US";
	public static final String CNTRY_USA = "USA";
	public static final String CALC_ON_R = "R";
	public static final String CALC_ON_N = "N";
	public static final String RESIDENT_STATE = "RS";
	public static final String RESIDENT_LOCATION = "RL";
	public static final String RESIDENT_CITY = "RC";
	public static final String RESIDENT_COUNTY = "RO";
	public static final String PAY_RATE_PERCENT = "P";
	public static final String PAY_RATE_FLAT = "F";
	public static final String PAY_TYPE_SUP = "SUPPLEMENTAL";
	public static final String STATE_PR =  "PR";
	public static final String PAY_TYPE_REG = "REGULAR";
	
	public static final BigDecimal NUMBER_100 = new BigDecimal(100);
	
	public static final String FLAT_CALCULATION = "F";
	public static final String HOURLY_CALCULATION = "H";
	public static final String PERCENTAGE_CALCULATION = "%";
	
	public static final String ADJUSTMENT_TYPE_VOID = "Void";
	
	public static final String ADJUSTMENT_TYPE_WRONG_EMPLOYEE = "WRONG_EMPLOYEE";

	public static final String VOID_TYPE_CHECK_CASHED_W = "ChkCashedW";
	public static final String VOID_TYPE_CHECK_CASHED = "ChkCashed";
	
	public static final String PAYMENT_TYPE_DD = "D";
	public static final String PAYMENT_TYPE_CHECK = "C";
	
	public static final String PROCESSED = "Processed";
	public static final String RUNNING = "Running";
	public static final String ERRORED = "Errored";
	public static final String INVOICED = "Invoiced";
	public static final String QUEUE = "QUEUE";

	public static final String STR_ZERO_ZERO = "00";
	public static final String STR_NINTY_NINE = "99";
	public static final String DUPLICATE = "Duplicate";
	
	public static final String PENSION_BATCH = "PensionOnly";

	public static final long XOR_KEY = 0xCA10347L;

	public static final String CANADA_FEDERAL_LOC_CODE = "80-000-0000";

	public static final String CANADA_FEDERAL_TAX_ID = "80-000-0000-FIT-000";

	public static final String ANNUALIZED = "Annualized";
}
