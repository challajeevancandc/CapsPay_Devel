package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnPaymentDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer eorEmployeeId;

	private String ssn;

	private String employeeName;

	private Long paySheetId;

	private Long timecardHeaderId;

	private String payDate;

	private int isVoidCheck;

	private int isAdjustment;

	private String adjustmentType;

	private String voidType;

	private int isNetReturned;

	private int isTaxable;

	private int isPayExpenseSepCheck;

	private int isAllowSeparatePayCheck;

	private int rowType;

	private BigDecimal employeeGross = BigDecimal.ZERO;

	private Long psEorTaxId;

	private String swtState;

	private BigDecimal employeeTaxes = BigDecimal.ZERO;

	private BigDecimal employeeDeductions = BigDecimal.ZERO;

	private int isZeroNet;

	private Integer deductionTypeId;

	private int isBillableDeduction;

	private String tk1;

	private String tk2;

	private String tk3;

	private String tk4;

	private String tk5;

	private String tk6;

	private String tk7;

	private String tk8;

	private String tk9;

	private String tk10;

	private BigDecimal employeeGarnishmentMtf = BigDecimal.ZERO;

	private BigDecimal employeeVoidedNet = BigDecimal.ZERO;

	private int isReduceFwtToAvoidRecoup;

	private int isReduceSwtToAvoidRecoup;

	private int employeeTypeId;
	
	private Integer isTaxOverride;

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getEmployeeName() {
		return employeeName;
	}

	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public int getIsVoidCheck() {
		return isVoidCheck;
	}

	public void setIsVoidCheck(int isVoidCheck) {
		this.isVoidCheck = isVoidCheck;
	}

	public int getIsAdjustment() {
		return isAdjustment;
	}

	public void setIsAdjustment(int isAdjustment) {
		this.isAdjustment = isAdjustment;
	}

	public String getAdjustmentType() {
		return adjustmentType;
	}

	public void setAdjustmentType(String adjustmentType) {
		this.adjustmentType = adjustmentType;
	}

	public String getVoidType() {
		return voidType;
	}

	public void setVoidType(String voidType) {
		this.voidType = voidType;
	}

	public int getIsNetReturned() {
		return isNetReturned;
	}

	public void setIsNetReturned(int isNetReturned) {
		this.isNetReturned = isNetReturned;
	}

	public int getIsTaxable() {
		return isTaxable;
	}

	public void setIsTaxable(int isTaxable) {
		this.isTaxable = isTaxable;
	}

	public int getIsPayExpenseSepCheck() {
		return isPayExpenseSepCheck;
	}

	public void setIsPayExpenseSepCheck(int isPayExpenseSepCheck) {
		this.isPayExpenseSepCheck = isPayExpenseSepCheck;
	}

	public int getIsAllowSeparatePayCheck() {
		return isAllowSeparatePayCheck;
	}

	public void setIsAllowSeparatePayCheck(int isAllowSeparatePayCheck) {
		this.isAllowSeparatePayCheck = isAllowSeparatePayCheck;
	}

	public int getRowType() {
		return rowType;
	}

	public void setRowType(int rowType) {
		this.rowType = rowType;
	}

	public BigDecimal getEmployeeGross() {
		return employeeGross;
	}

	public void setEmployeeGross(BigDecimal employeeGross) {
		this.employeeGross = employeeGross;
	}

	public Long getPsEorTaxId() {
		return psEorTaxId;
	}

	public void setPsEorTaxId(Long psEorTaxId) {
		this.psEorTaxId = psEorTaxId;
	}

	public String getSwtState() {
		return swtState;
	}

	public void setSwtState(String swtState) {
		this.swtState = swtState;
	}

	public BigDecimal getEmployeeTaxes() {
		return employeeTaxes;
	}

	public void setEmployeeTaxes(BigDecimal employeeTaxes) {
		this.employeeTaxes = employeeTaxes;
	}

	public BigDecimal getEmployeeDeductions() {
		return employeeDeductions;
	}

	public void setEmployeeDeductions(BigDecimal employeeDeductions) {
		this.employeeDeductions = employeeDeductions;
	}

	public int getIsZeroNet() {
		return isZeroNet;
	}

	public void setIsZeroNet(int isZeroNet) {
		this.isZeroNet = isZeroNet;
	}

	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public int getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(int isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

	public String getTk1() {
		return tk1;
	}

	public void setTk1(String tk1) {
		this.tk1 = tk1;
	}

	public String getTk2() {
		return tk2;
	}

	public void setTk2(String tk2) {
		this.tk2 = tk2;
	}

	public String getTk3() {
		return tk3;
	}

	public void setTk3(String tk3) {
		this.tk3 = tk3;
	}

	public String getTk4() {
		return tk4;
	}

	public void setTk4(String tk4) {
		this.tk4 = tk4;
	}

	public String getTk5() {
		return tk5;
	}

	public void setTk5(String tk5) {
		this.tk5 = tk5;
	}

	public String getTk6() {
		return tk6;
	}

	public void setTk6(String tk6) {
		this.tk6 = tk6;
	}

	public String getTk7() {
		return tk7;
	}

	public void setTk7(String tk7) {
		this.tk7 = tk7;
	}

	public String getTk8() {
		return tk8;
	}

	public void setTk8(String tk8) {
		this.tk8 = tk8;
	}

	public String getTk9() {
		return tk9;
	}

	public void setTk9(String tk9) {
		this.tk9 = tk9;
	}

	public String getTk10() {
		return tk10;
	}

	public void setTk10(String tk10) {
		this.tk10 = tk10;
	}

	public BigDecimal getEmployeeGarnishmentMtf() {
		return employeeGarnishmentMtf;
	}

	public void setEmployeeGarnishmentMtf(BigDecimal employeeGarnishmentMtf) {
		this.employeeGarnishmentMtf = employeeGarnishmentMtf;
	}

	public BigDecimal getEmployeeVoidedNet() {
		return employeeVoidedNet;
	}

	public void setEmployeeVoidedNet(BigDecimal employeeVoidedNet) {
		this.employeeVoidedNet = employeeVoidedNet;
	}

	public int getIsReduceFwtToAvoidRecoup() {
		return isReduceFwtToAvoidRecoup;
	}

	public void setIsReduceFwtToAvoidRecoup(int isReduceFwtToAvoidRecoup) {
		this.isReduceFwtToAvoidRecoup = isReduceFwtToAvoidRecoup;
	}

	public int getIsReduceSwtToAvoidRecoup() {
		return isReduceSwtToAvoidRecoup;
	}

	public void setIsReduceSwtToAvoidRecoup(int isReduceSwtToAvoidRecoup) {
		this.isReduceSwtToAvoidRecoup = isReduceSwtToAvoidRecoup;
	}

	public int getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(int employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public Integer getIsTaxOverride() {
		return isTaxOverride;
	}

	public void setIsTaxOverride(Integer isTaxOverride) {
		this.isTaxOverride = isTaxOverride;
	}
}
