package com.capspay.model.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Tc_Fringe")
public class TimecardFringe implements Serializable {

	private static final long serialVersionUID = 2149277269004353489L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Tc_Fringe_Id")
	private Long accruedFringeId;

	@Column(name = "Fr_Fringe_Line_Id")
	private Integer fringeLineId;

	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;

	@Column(name = "Timecard_Day_Id")
	private Long timecardDayId;

	@Column(name = "Schedule_Occupation_Id")
	private Integer scheduleOccupationId;

	@Column(name = "Multiplier_Code")
	private String multiplierCode;

	@Column(name = "Fringe_Rate", precision = 16, scale = 6)
	private BigDecimal fringeRate;

	@Column(name = "Calc_By")
	private String calculatedBy;

	@Column(name = "Fringe_Quantity")
	private BigDecimal fringeQuantity;

	@Column(name = "Fringe_Amount")
	private BigDecimal fringeAmount;

	@Column(name = "Client_Prod_Job_Num_Id")
	private Integer clientProdJobNumberId;

	@Column(name = "Tk1_Val_Fringe")
	private String tk1ValueFringe;

	@Column(name = "Tk1_Val")
	private String tk1Value;

	@Column(name = "Tk2_Val")
	private String tk2Value;

	@Column(name = "Tk3_Val")
	private String tk3Value;

	@Column(name = "Tk4_Val")
	private String tk4Value;

	@Column(name = "Tk5_Val")
	private String tk5Value;

	@Column(name = "Tk6_Val")
	private String tk6Value;

	@Column(name = "Tk7_Val")
	private String tk7Value;

	@Column(name = "Tk8_Val")
	private String tk8Value;

	@Column(name = "Tk9_Val")
	private String tk9Value;

	@Column(name = "Tk10_Val")
	private String tk10Value;

	@Column(name = "Is_Payout_Pending")
	private Integer payoutPending;

	@Column(name = "Fringe_Effective_Date")
	private String fringeEffectiveDate;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Er_Match_Max_Percent")
	private BigDecimal erMatchMaxPercentRate;

	@Column(name = "Fr_Fringe_Line_Detail_Id")
	private Integer frFringeLineDetailId;

	@Column(name = "Is_Welfare_Day_Fringe")
	private Integer isWelfareDayFringe;

	@Column(name = "Pay_Period_Week_Number")
	private BigDecimal payPeriodWeekNumber;

	public Long getAccruedFringeId() {
		return accruedFringeId;
	}

	public void setAccruedFringeId(Long accruedFringeId) {
		this.accruedFringeId = accruedFringeId;
	}

	public Integer getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Integer fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Long getTimecardDayId() {
		return timecardDayId;
	}

	public void setTimecardDayId(Long timecardDayId) {
		this.timecardDayId = timecardDayId;
	}

	public Integer getScheduleOccupationId() {
		return scheduleOccupationId;
	}

	public void setScheduleOccupationId(Integer scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}

	public String getMultiplierCode() {
		return multiplierCode;
	}

	public void setMultiplierCode(String multiplierCode) {
		this.multiplierCode = multiplierCode;
	}

	public BigDecimal getFringeRate() {
		return fringeRate;
	}

	public void setFringeRate(BigDecimal fringeRate) {
		this.fringeRate = fringeRate;
	}

	public String getCalculatedBy() {
		return calculatedBy;
	}

	public void setCalculatedBy(String calculatedBy) {
		this.calculatedBy = calculatedBy;
	}

	public BigDecimal getFringeQuantity() {
		return fringeQuantity;
	}

	public void setFringeQuantity(BigDecimal fringeQuantity) {
		this.fringeQuantity = fringeQuantity;
	}

	public BigDecimal getFringeAmount() {
		return fringeAmount;
	}

	public void setFringeAmount(BigDecimal fringeAmount) {
		this.fringeAmount = fringeAmount;
	}

	public Integer getClientProdJobNumberId() {
		return clientProdJobNumberId;
	}

	public void setClientProdJobNumberId(Integer clientProdJobNumberId) {
		this.clientProdJobNumberId = clientProdJobNumberId;
	}

	public String getTk1ValueFringe() {
		return tk1ValueFringe;
	}

	public void setTk1ValueFringe(String tk1ValueFringe) {
		this.tk1ValueFringe = tk1ValueFringe;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
	}

	public Integer getPayoutPending() {
		return payoutPending;
	}

	public void setPayoutPending(Integer payoutPending) {
		this.payoutPending = payoutPending;
	}

	public String getFringeEffectiveDate() {
		return fringeEffectiveDate;
	}

	public void setFringeEffectiveDate(String fringeEffectiveDate) {
		this.fringeEffectiveDate = fringeEffectiveDate;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public BigDecimal getErMatchMaxPercentRate() {
		return erMatchMaxPercentRate;
	}

	public void setErMatchMaxPercentRate(BigDecimal erMatchMaxPercentRate) {
		this.erMatchMaxPercentRate = erMatchMaxPercentRate;
	}

	public Integer getFrFringeLineDetailId() {
		return frFringeLineDetailId;
	}

	public void setFrFringeLineDetailId(Integer frFringeLineDetailId) {
		this.frFringeLineDetailId = frFringeLineDetailId;
	}

	public Integer getIsWelfareDayFringe() {
		return isWelfareDayFringe;
	}

	public void setIsWelfareDayFringe(Integer isWelfareDayFringe) {
		this.isWelfareDayFringe = isWelfareDayFringe;
	}

	public BigDecimal getPayPeriodWeekNumber() {
		return payPeriodWeekNumber;
	}

	public void setPayPeriodWeekNumber(BigDecimal payPeriodWeekNumber) {
		this.payPeriodWeekNumber = payPeriodWeekNumber;
	}
}
