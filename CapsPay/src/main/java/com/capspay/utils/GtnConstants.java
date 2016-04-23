package com.capspay.utils;

import com.symmetry.ste.Hours;
import com.symmetry.ste.Money;

public class GtnConstants {

	public static final String TAX_CODE_FEDERAL = "00-000-0000";
	public static final String TAX_CODE_MEDICARE = "00-000-0000-MEDI-000";
	public static final String TAX_CODE_MEDICARE2 = "00-000-0000-MEDI2-000";
	public static final String TAX_CODE_FIT = "00-000-0000-FIT-000";
	public static final String TAX_CODE_FUTA = "00-000-0000-ER_FUTA-000";
	public static final String TAX_CODE_FUTA_SUPP = "00-000-0000-ER_FUTA-SUP";
	public static final String TAX_CODE_FICA = "00-000-0000-FICA-000";
	
	public static final String TAX_CODE_SIT = "000-0000-SIT-000";
	
	public static final String STR_MEDI = "MEDI-";
	public static final String STR_FICA = "FICA-";
	public static final String STR_ZERO = "00";
	
	public static final String DEFAULT_LOC_CODE = "99-999-999999";
	
	public static final Money STE_ZERO_MONEY = Money.zero();
	
	public static final Hours STE_ZERO_HOURS = (Hours) Hours.zero();
}
