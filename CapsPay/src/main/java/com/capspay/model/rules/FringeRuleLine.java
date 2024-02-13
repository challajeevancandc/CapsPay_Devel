package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Fr_Fringe_Line")
public class FringeRuleLine implements Serializable {

	private static final long serialVersionUID = 1999549113236075464L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Fr_Fringe_Line_Id")
	private Integer fringeLineId;

	@Column(name = "Fr_Fringe_Rule_Id")
	private Integer fringeRuleId;

	@Column(name = "Fr_Fringe_Type_Id")
	private Integer fringeTypeId;

	@Column(name = "Overhead_Type")
	private String overheadType;

	@Column(name = "Is_Pay_To_Employee")
	private Integer payToEmployee;

	@Column(name = "Is_Bill_To_Client")
	private Integer billToClient;

	@Column(name = "Is_Send_To_Am")
	private Integer sentToAm;

	@Column(name = "Pay_Type_Code")
	private String payTypeCode;

	@Column(name = "Is_Include_Mp")
	private Integer includeMp;

	@Column(name = "Is_Include_Np")
	private Integer includeNp;

	@Column(name = "Is_Include_Ld")
	private Integer includeLd;

	@Column(name = "Is_Include_Rv")
	private Integer includeRv;

	@Column(name = "Is_Include_Pf")
	private Integer includePf;

	@Column(name = "Is_Incl_Gross")
	private Integer includeGross;

	@Column(name = "Is_Incl_Holiday")
	private Integer includeHoliday;

	@Column(name = "Is_Incl_Vacation")
	private Integer includeVacation;

	@Column(name = "Is_Incl_Travel_Day")
	private Integer includeTravelday;

	@Column(name = "Is_Incl_Idle_Day")
	private Integer includeIdleDay;

	@Column(name = "Is_Include_Expenses")
	private Integer includeExpense;
	
	@Column(name = "Is_Include_Pension_Gross")
	private Integer isIncludePensionGross;
	
	@Column(name = "Is_Include_Pension_Units")
	private Integer isIncludePensionUnits;
	
	@Column(name = "Is_Training_Trust")
	private Integer isTrainingTrust;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_HNW_Do_Not_Calculate")
	private Integer isHNWDoNotCalculate;

	@Column(name = "Is_Cals_On_401K_Ded")
	private Integer isCalcOn401KDed;
	
	public Integer getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Integer fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public Integer getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Integer fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}

	public Integer getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(Integer fringeTypeId) {
		this.fringeTypeId = fringeTypeId;
	}

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public Integer getPayToEmployee() {
		return payToEmployee;
	}

	public void setPayToEmployee(Integer payToEmployee) {
		this.payToEmployee = payToEmployee;
	}

	public Integer getBillToClient() {
		return billToClient;
	}

	public void setBillToClient(Integer billToClient) {
		this.billToClient = billToClient;
	}

	public Integer getSentToAm() {
		return sentToAm;
	}

	public void setSentToAm(Integer sentToAm) {
		this.sentToAm = sentToAm;
	}

	public String getPayTypeCode() {
		return payTypeCode;
	}

	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}

	public Integer getIncludeMp() {
		return includeMp;
	}

	public void setIncludeMp(Integer includeMp) {
		this.includeMp = includeMp;
	}

	public Integer getIncludeNp() {
		return includeNp;
	}

	public void setIncludeNp(Integer includeNp) {
		this.includeNp = includeNp;
	}

	public Integer getIncludeLd() {
		return includeLd;
	}

	public void setIncludeLd(Integer includeLd) {
		this.includeLd = includeLd;
	}

	public Integer getIncludeRv() {
		return includeRv;
	}

	public void setIncludeRv(Integer includeRv) {
		this.includeRv = includeRv;
	}

	public Integer getIncludePf() {
		return includePf;
	}

	public void setIncludePf(Integer includePf) {
		this.includePf = includePf;
	}

	public Integer getIncludeGross() {
		return includeGross;
	}

	public void setIncludeGross(Integer includeGross) {
		this.includeGross = includeGross;
	}

	public Integer getIncludeHoliday() {
		return includeHoliday;
	}

	public void setIncludeHoliday(Integer includeHoliday) {
		this.includeHoliday = includeHoliday;
	}

	public Integer getIncludeVacation() {
		return includeVacation;
	}

	public void setIncludeVacation(Integer includeVacation) {
		this.includeVacation = includeVacation;
	}

	public Integer getIncludeTravelday() {
		return includeTravelday;
	}

	public void setIncludeTravelday(Integer includeTravelday) {
		this.includeTravelday = includeTravelday;
	}

	public Integer getIncludeIdleDay() {
		return includeIdleDay;
	}

	public void setIncludeIdleDay(Integer includeIdleDay) {
		this.includeIdleDay = includeIdleDay;
	}

	public Integer getIncludeExpense() {
		return includeExpense;
	}

	public void setIncludeExpense(Integer includeExpense) {
		this.includeExpense = includeExpense;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getIsIncludePensionGross() {
		return isIncludePensionGross;
	}

	public void setIsIncludePensionGross(Integer isIncludePensionGross) {
		this.isIncludePensionGross = isIncludePensionGross;
	}

	public Integer getIsIncludePensionUnits() {
		return isIncludePensionUnits;
	}

	public void setIsIncludePensionUnits(Integer isIncludePensionUnits) {
		this.isIncludePensionUnits = isIncludePensionUnits;
	}

	public Integer getIsTrainingTrust() {
		return isTrainingTrust;
	}

	public void setIsTrainingTrust(Integer isTrainingTrust) {
		this.isTrainingTrust = isTrainingTrust;
	}

	public Integer getIsHNWDoNotCalculate() {
		return isHNWDoNotCalculate;
	}

	public void setIsHNWDoNotCalculate(Integer isHNWDoNotCalculate) {
		this.isHNWDoNotCalculate = isHNWDoNotCalculate;
	}

	public Integer getIsCalcOn401KDed() {
		return isCalcOn401KDed;
	}

	public void setIsCalcOn401KDed(Integer isCalcOn401KDed) {
		this.isCalcOn401KDed = isCalcOn401KDed;
	}
	
	
}
