package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class TaxableGrossDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private int isCalcFlatPercent;
	private Integer eorId;
	private Integer clientId;
	private int isNoBillFutaCr;
	private Long invoiceGroup;
	private Long paySheetId;
	private int payYearMonth;
	private Long timecardHeaderId;
	private Integer eorEmployeeId;
	private Long batchId;
	private String ssn;
	private String payFrequency;
	private String employeeType;
	private Integer employeeTypeId;
	private String wcCode;
	private int isCfwtExempt;
	private Integer eorLoanOutCorpId;
	private String fedId;
	private String citizenStatus;
	private int isPayToAgent;
	private Integer agentId;
	private String lastName;
	private String firstName;
	private String middleInitial;
	private String payDate;
	private String originalPayDate;
	private int payPeriod;

	private int payMonth;
	private int payQuarter;
	private int workPeriod;
	private int workMonth;
	private int workQuarter;
	private String startOfWeek;
	private String workStartDate;
	private String workEndDate;

	private Integer locationId;
	private String workGeoCode;
	private String workMunicipalityCode;
	private String workSchoolDistrictCode;
	private String workTransitDistrictCode;
	private String workAddress1;
	private String workCity;
	private String workState;
	private String workZip;
	private String workCountry;

	private int isSupplementalPay;
	private BigDecimal sumActualWorkHours;
	private BigDecimal sumTaxableAmount;

	private int isExemptFwt;
	private int isExemptSwt;
	private int isExemptLwt;
	private int isExemptFica;
	private int isExemptMedi;
	private int isExemptFuta;
	private int isExemptSuta;
	private int isExemptSdi;
	private int symmetryNra;
	private int isForceSuiOnRes;
	private int registeredCorp;
	private int isAdjustOrigGeocode;
	private int isAdjustOrigFedStateW4;
	private int invoiceSheetId;
	private int numberOfInvoicesInInvoiceGroup = 0;
	private Integer isWorkedHours;
	private BigDecimal nonTaxableFicaAndMediGrossValue = BigDecimal.ZERO;
	private BigDecimal nonTaxableSDIGrossValue = BigDecimal.ZERO;
	private BigDecimal sumCanadaTaxableAmount = BigDecimal.ZERO;
	private BigDecimal handlingFee = BigDecimal.ZERO;
	private BigDecimal hfAmount = BigDecimal.ZERO;

	private BigDecimal overTimeWage = BigDecimal.ZERO;

	private BigDecimal overTimeWageHours;

	public BigDecimal getOverTimeWageHours() {
		return overTimeWageHours;
	}

	public void setOverTimeWageHours(BigDecimal overTimeWageHours) {
		this.overTimeWageHours = overTimeWageHours;
	}

	public BigDecimal getOverTimeWage() {
		return overTimeWage;
	}

	public void setOverTimeWage(BigDecimal overTimeWage) {
		this.overTimeWage = overTimeWage;
	}

	public Integer getIsWorkedHours() {
		return isWorkedHours;
	}

	public void setIsWorkedHours(Integer isWorkedHours) {
		this.isWorkedHours = isWorkedHours;
	}

	public int getIsCalcFlatPercent() {
		return isCalcFlatPercent;
	}

	public void setIsCalcFlatPercent(int isCalcFlatPercent) {
		this.isCalcFlatPercent = isCalcFlatPercent;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public int getIsNoBillFutaCr() {
		return isNoBillFutaCr;
	}

	public void setIsNoBillFutaCr(int isNoBillFutaCr) {
		this.isNoBillFutaCr = isNoBillFutaCr;
	}

	public Long getInvoiceGroup() {
		return invoiceGroup;
	}

	public void setInvoiceGroup(Long invoiceGroup) {
		this.invoiceGroup = invoiceGroup;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public int getPayYearMonth() {
		return payYearMonth;
	}

	public void setPayYearMonth(int payYearMonth) {
		this.payYearMonth = payYearMonth;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public String getWcCode() {
		return wcCode;
	}

	public void setWcCode(String wcCode) {
		this.wcCode = wcCode;
	}

	public int getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(int isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

	public Integer getEorLoanOutCorpId() {
		return eorLoanOutCorpId;
	}

	public void setEorLoanOutCorpId(Integer eorLoanOutCorpId) {
		this.eorLoanOutCorpId = eorLoanOutCorpId;
	}

	public String getFedId() {
		return fedId;
	}

	public void setFedId(String fedId) {
		this.fedId = fedId;
	}

	public String getCitizenStatus() {
		return citizenStatus;
	}

	public void setCitizenStatus(String citizenStatus) {
		this.citizenStatus = citizenStatus;
	}

	public int getIsPayToAgent() {
		return isPayToAgent;
	}

	public void setIsPayToAgent(int isPayToAgent) {
		this.isPayToAgent = isPayToAgent;
	}

	public Integer getAgentId() {
		return agentId;
	}

	public void setAgentId(Integer agentId) {
		this.agentId = agentId;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getMiddleInitial() {
		return middleInitial;
	}

	public void setMiddleInitial(String middleInitial) {
		this.middleInitial = middleInitial;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public String getOriginalPayDate() {
		return originalPayDate;
	}

	public void setOriginalPayDate(String originalPayDate) {
		this.originalPayDate = originalPayDate;
	}

	public int getPayPeriod() {
		return payPeriod;
	}

	public void setPayPeriod(int payPeriod) {
		this.payPeriod = payPeriod;
	}

	public int getPayMonth() {
		return payMonth;
	}

	public void setPayMonth(int payMonth) {
		this.payMonth = payMonth;
	}

	public int getPayQuarter() {
		return payQuarter;
	}

	public void setPayQuarter(int payQuarter) {
		this.payQuarter = payQuarter;
	}

	public int getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(int workPeriod) {
		this.workPeriod = workPeriod;
	}

	public int getWorkMonth() {
		return workMonth;
	}

	public void setWorkMonth(int workMonth) {
		this.workMonth = workMonth;
	}

	public int getWorkQuarter() {
		return workQuarter;
	}

	public void setWorkQuarter(int workQuarter) {
		this.workQuarter = workQuarter;
	}

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public String getWorkGeoCode() {
		return workGeoCode;
	}

	public void setWorkGeoCode(String workGeoCode) {
		this.workGeoCode = workGeoCode;
	}

	public String getWorkMunicipalityCode() {
		return workMunicipalityCode;
	}

	public void setWorkMunicipalityCode(String workMunicipalityCode) {
		this.workMunicipalityCode = workMunicipalityCode;
	}

	public String getWorkSchoolDistrictCode() {
		return workSchoolDistrictCode;
	}

	public void setWorkSchoolDistrictCode(String workSchoolDistrictCode) {
		this.workSchoolDistrictCode = workSchoolDistrictCode;
	}

	public String getWorkTransitDistrictCode() {
		return workTransitDistrictCode;
	}

	public void setWorkTransitDistrictCode(String workTransitDistrictCode) {
		this.workTransitDistrictCode = workTransitDistrictCode;
	}

	public String getWorkAddress1() {
		return workAddress1;
	}

	public void setWorkAddress1(String workAddress1) {
		this.workAddress1 = workAddress1;
	}

	public String getWorkCity() {
		return workCity;
	}

	public void setWorkCity(String workCity) {
		this.workCity = workCity;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public String getWorkZip() {
		return workZip;
	}

	public void setWorkZip(String workZip) {
		this.workZip = workZip;
	}

	public String getWorkCountry() {
		return workCountry;
	}

	public void setWorkCountry(String workCountry) {
		this.workCountry = workCountry;
	}

	public int getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(int isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}

	public BigDecimal getSumActualWorkHours() {
		return sumActualWorkHours;
	}

	public void setSumActualWorkHours(BigDecimal sumActualWorkHours) {
		this.sumActualWorkHours = sumActualWorkHours;
	}

	public BigDecimal getSumTaxableAmount() {
		return sumTaxableAmount;
	}

	public void setSumTaxableAmount(BigDecimal sumTaxableAmount) {
		this.sumTaxableAmount = sumTaxableAmount;
	}

	public int getIsExemptFwt() {
		return isExemptFwt;
	}

	public void setIsExemptFwt(int isExemptFwt) {
		this.isExemptFwt = isExemptFwt;
	}

	public int getIsExemptSwt() {
		return isExemptSwt;
	}

	public void setIsExemptSwt(int isExemptSwt) {
		this.isExemptSwt = isExemptSwt;
	}

	public int getIsExemptLwt() {
		return isExemptLwt;
	}

	public void setIsExemptLwt(int isExemptLwt) {
		this.isExemptLwt = isExemptLwt;
	}

	public int getIsExemptFica() {
		return isExemptFica;
	}

	public void setIsExemptFica(int isExemptFica) {
		this.isExemptFica = isExemptFica;
	}

	public int getIsExemptMedi() {
		return isExemptMedi;
	}

	public void setIsExemptMedi(int isExemptMedi) {
		this.isExemptMedi = isExemptMedi;
	}

	public int getIsExemptFuta() {
		return isExemptFuta;
	}

	public void setIsExemptFuta(int isExemptFuta) {
		this.isExemptFuta = isExemptFuta;
	}

	public int getIsExemptSuta() {
		return isExemptSuta;
	}

	public void setIsExemptSuta(int isExemptSuta) {
		this.isExemptSuta = isExemptSuta;
	}

	public int getIsExemptSdi() {
		return isExemptSdi;
	}

	public void setIsExemptSdi(int isExemptSdi) {
		this.isExemptSdi = isExemptSdi;
	}

	public int getSymmetryNra() {
		return symmetryNra;
	}

	public void setSymmetryNra(int symmetryNra) {
		this.symmetryNra = symmetryNra;
	}

	public int getIsForceSuiOnRes() {
		return isForceSuiOnRes;
	}

	public void setIsForceSuiOnRes(int isForceSuiOnRes) {
		this.isForceSuiOnRes = isForceSuiOnRes;
	}

	public int getRegisteredCorp() {
		return registeredCorp;
	}

	public void setRegisteredCorp(int registeredCorp) {
		this.registeredCorp = registeredCorp;
	}

	public int getIsAdjustOrigGeocode() {
		return isAdjustOrigGeocode;
	}

	public void setIsAdjustOrigGeocode(int isAdjustOrigGeocode) {
		this.isAdjustOrigGeocode = isAdjustOrigGeocode;
	}

	public int getIsAdjustOrigFedStateW4() {
		return isAdjustOrigFedStateW4;
	}

	public void setIsAdjustOrigFedStateW4(int isAdjustOrigFedStateW4) {
		this.isAdjustOrigFedStateW4 = isAdjustOrigFedStateW4;
	}

	public int getInvoiceSheetId() {
		return invoiceSheetId;
	}

	public void setInvoiceSheetId(int invoiceSheetId) {
		this.invoiceSheetId = invoiceSheetId;
	}

	public int getNumberOfInvoicesInInvoiceGroup() {
		return numberOfInvoicesInInvoiceGroup;
	}

	public void setNumberOfInvoicesInInvoiceGroup(
			int numberOfInvoicesInInvoiceGroup) {
		this.numberOfInvoicesInInvoiceGroup = numberOfInvoicesInInvoiceGroup;
	}

	public BigDecimal getNonTaxableFicaAndMediGrossValue() {
		return nonTaxableFicaAndMediGrossValue;
	}

	public void setNonTaxableFicaAndMediGrossValue(BigDecimal nonTaxableFicaAndMediGrossValue) {
		this.nonTaxableFicaAndMediGrossValue = nonTaxableFicaAndMediGrossValue;
	}

	public BigDecimal getNonTaxableSDIGrossValue() {
		return nonTaxableSDIGrossValue;
	}

	public void setNonTaxableSDIGrossValue(BigDecimal nonTaxableSDIGrossValue) {
		this.nonTaxableSDIGrossValue = nonTaxableSDIGrossValue;
	}

	public BigDecimal getSumCanadaTaxableAmount() {
		return sumCanadaTaxableAmount;
	}

	public void setSumCanadaTaxableAmount(BigDecimal sumCanadaTaxableAmount) {
		this.sumCanadaTaxableAmount = sumCanadaTaxableAmount;
	}

	public BigDecimal getHandlingFee() {
		return handlingFee;
	}

	public void setHandlingFee(BigDecimal handlingFee) {
		this.handlingFee = handlingFee;
	}

	public BigDecimal getHfAmount() {
		return hfAmount;
	}

	public void setHfAmount(BigDecimal hfAmount) {
		this.hfAmount = hfAmount;
	}
}