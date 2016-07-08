package com.capspay.dto.reports;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.io.Serializable;

public class PointZeroDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 8752009639198588286L;

	private String aicpCode = EMPTY_STRING;
	private String employeeName = EMPTY_STRING;
	private String po = EMPTY_STRING;
	private String pAndW = EMPTY_STRING;
	private String otBasedOnHrs = EMPTY_STRING;
	private String numDays = EMPTY_STRING;
	private String dailyRate = EMPTY_STRING;
	private String ot150Hrs = EMPTY_STRING;
	private String ot200Hrs = EMPTY_STRING;
	private String ot300Hrs = EMPTY_STRING;
	private String miscTax = EMPTY_STRING;
	private String miscNonTax = EMPTY_STRING;

	public String getAicpCode() {
		return aicpCode;
	}

	public void setAicpCode(String aicpCode) {
		this.aicpCode = aicpCode;
	}

	public String getEmployeeName() {
		return employeeName;
	}

	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}

	public String getPo() {
		return po;
	}

	public void setPo(String po) {
		this.po = po;
	}

	public String getPAndW() {
		return pAndW;
	}

	public void setPAndW(String pAndW) {
		this.pAndW = pAndW;
	}

	public String getOtBasedOnHrs() {
		return otBasedOnHrs;
	}

	public void setOtBasedOnHrs(String otBasedOnHrs) {
		this.otBasedOnHrs = otBasedOnHrs;
	}

	public String getNumDays() {
		return numDays;
	}

	public void setNumDays(String numDays) {
		this.numDays = numDays;
	}

	public String getDailyRate() {
		return dailyRate;
	}

	public void setDailyRate(String dailyRate) {
		this.dailyRate = dailyRate;
	}

	public String getOt150Hrs() {
		return ot150Hrs;
	}

	public void setOt150Hrs(String ot150Hrs) {
		this.ot150Hrs = ot150Hrs;
	}

	public String getOt200Hrs() {
		return ot200Hrs;
	}

	public void setOt200Hrs(String ot200Hrs) {
		this.ot200Hrs = ot200Hrs;
	}

	public String getOt300Hrs() {
		return ot300Hrs;
	}

	public void setOt300Hrs(String ot300Hrs) {
		this.ot300Hrs = ot300Hrs;
	}

	public String getMiscTax() {
		return miscTax;
	}

	public void setMiscTax(String miscTax) {
		this.miscTax = miscTax;
	}

	public String getMiscNonTax() {
		return miscNonTax;
	}

	public void setMiscNonTax(String miscNonTax) {
		this.miscNonTax = miscNonTax;
	}
}
