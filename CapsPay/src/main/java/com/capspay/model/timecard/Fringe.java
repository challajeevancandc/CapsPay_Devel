package com.capspay.model.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.CascadeType;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.ManyToOne;
import javax.persistence.Table;

import com.capspay.model.rules.FringeRuleLine;

/**
 * @author jgosala
 *
 */
@Entity
@Table(name = "Tc_Fringe")
public class Fringe implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = -1160578142534902545L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Tc_Fringe_Id")
	private Long fringeId;

	@Column(name = "Fr_Fringe_Line_Id")
	private Integer fringeLineId;
	
	@ManyToOne(cascade = CascadeType.ALL)
	private FringeRuleLine fringeLine;

	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;

	@Column(name = "Timecard_Day_Id")
	private Long timecardDayId;

	@Column(name = "Schedule_Occupation_Id")
	private Integer scheduleOccupationId;

	@Column(name = "Multiplier_Code")
	private String multiplierCode;

	@Column(name = "Fringe_Rate")
	private BigDecimal fringeRate;

	@Column(name = "Calc_By")
	private String calcBy;

	@Column(name = "Fringe_Quantity")
	private BigDecimal fringeQuantity;

	@Column(name = "Fringe_Amount")
	private BigDecimal fringeAmount;

	@Column(name = "Client_Prod_Job_Num_Id")
	private Integer clientProdJobNumId;

	@Column(name = "Tk1_Val_Fringe")
	private String tk1ValFringe;

	@Column(name = "Tk1_Val")
	private String tk1Val;

	@Column(name = "Tk2_Val")
	private String tk2Val;

	@Column(name = "Tk3_Val")
	private String tk3Val;

	@Column(name = "Tk4_Val")
	private String tk4Val;

	@Column(name = "Tk5_Val")
	private String tk5Val;

	@Column(name = "Tk6_Val")
	private String tk6Val;

	@Column(name = "Tk7_Val")
	private String tk7Val;

	@Column(name = "Tk8_Val")
	private String tk8Val;

	@Column(name = "Tk9_Val")
	private String tk9Val;

	@Column(name = "Tk10_Val")
	private String tk10Val;

	@Column(name = "Is_Payout_Pending")
	private boolean isPayoutPending;

	@Column(name = "Fringe_Effective_Date")
	private Date fringeEffectiveDate;

	@Column(name = "Is_Deleted")
	private boolean isDeleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
	private Integer updatedBy;

	public Long getFringeId() {
		return fringeId;
	}

	public void setFringeId(Long fringeId) {
		this.fringeId = fringeId;
	}

	public Integer getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Integer fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public FringeRuleLine getFringeLine() {
		return fringeLine;
	}

	public void setFringeLine(FringeRuleLine fringeLine) {
		this.fringeLine = fringeLine;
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

	public String getCalcBy() {
		return calcBy;
	}

	public void setCalcBy(String calcBy) {
		this.calcBy = calcBy;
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

	public Integer getClientProdJobNumId() {
		return clientProdJobNumId;
	}

	public void setClientProdJobNumId(Integer clientProdJobNumId) {
		this.clientProdJobNumId = clientProdJobNumId;
	}

	public String getTk1ValFringe() {
		return tk1ValFringe;
	}

	public void setTk1ValFringe(String tk1ValFringe) {
		this.tk1ValFringe = tk1ValFringe;
	}

	public String getTk1Val() {
		return tk1Val;
	}

	public void setTk1Val(String tk1Val) {
		this.tk1Val = tk1Val;
	}

	public String getTk2Val() {
		return tk2Val;
	}

	public void setTk2Val(String tk2Val) {
		this.tk2Val = tk2Val;
	}

	public String getTk3Val() {
		return tk3Val;
	}

	public void setTk3Val(String tk3Val) {
		this.tk3Val = tk3Val;
	}

	public String getTk4Val() {
		return tk4Val;
	}

	public void setTk4Val(String tk4Val) {
		this.tk4Val = tk4Val;
	}

	public String getTk5Val() {
		return tk5Val;
	}

	public void setTk5Val(String tk5Val) {
		this.tk5Val = tk5Val;
	}

	public String getTk6Val() {
		return tk6Val;
	}

	public void setTk6Val(String tk6Val) {
		this.tk6Val = tk6Val;
	}

	public String getTk7Val() {
		return tk7Val;
	}

	public void setTk7Val(String tk7Val) {
		this.tk7Val = tk7Val;
	}

	public String getTk8Val() {
		return tk8Val;
	}

	public void setTk8Val(String tk8Val) {
		this.tk8Val = tk8Val;
	}

	public String getTk9Val() {
		return tk9Val;
	}

	public void setTk9Val(String tk9Val) {
		this.tk9Val = tk9Val;
	}

	public String getTk10Val() {
		return tk10Val;
	}

	public void setTk10Val(String tk10Val) {
		this.tk10Val = tk10Val;
	}

	public boolean isPayoutPending() {
		return isPayoutPending;
	}

	public void setPayoutPending(boolean isPayoutPending) {
		this.isPayoutPending = isPayoutPending;
	}

	public Date getFringeEffectiveDate() {
		return fringeEffectiveDate;
	}

	public void setFringeEffectiveDate(Date fringeEffectiveDate) {
		this.fringeEffectiveDate = fringeEffectiveDate;
	}

	public boolean isDeleted() {
		return isDeleted;
	}

	public void setDeleted(boolean isDeleted) {
		this.isDeleted = isDeleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdatedOn() {
		return updatedOn;
	}

	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}

	public Integer getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}
}
