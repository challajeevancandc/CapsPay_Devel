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
@Table(name = "tc_fringe")
public class AccruedFringe implements Serializable {

	private static final long serialVersionUID = 2149277269004353489L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idtc_fringe")
	private Long accruedFringeId;

	@Column(name = "idfr_fringe_line")
	private Long fringeLineId;

	@Column(name = "idTimecard_header")
	private Long timecardHeaderId;

	@Column(name = "idTimecard_day")
	private Long timecardDayId;

	@Column(name = "idScheduleOccupation")
	private Long scheduleOccupationId;

	@Column(name = "multiplier_code")
	private String multiplierCode;

	@Column(name = "fringe_rate")
	private BigDecimal fringeRate;

	@Column(name = "calc_by")
	private String calcBy;

	@Column(name = "fringe_quantity")
	private BigDecimal fringeQuantity;

	@Column(name = "fringe_amount")
	private BigDecimal fringeAmount;

	@Column(name = "idclient_prod_job_num")
	private Long clientProdJobNumberId;

	@Column(name = "tk1_val_fringe")
	private String tk1ValueFringe;

	@Column(name = "tk1_val")
	private String tk1Value;

	@Column(name = "tk2_val")
	private String tk2Value;

	@Column(name = "tk3_val")
	private String tk3Value;

	@Column(name = "tk4_val")
	private String tk4Value;

	@Column(name = "tk5_val")
	private String tk5Value;

	@Column(name = "tk6_val")
	private String tk6Value;

	@Column(name = "tk7_val")
	private String tk7Value;

	@Column(name = "tk8_val")
	private String tk8Value;

	@Column(name = "tk9_val")
	private String tk9Value;

	@Column(name = "tk10_val")
	private String tk10Value;

	@Column(name = "payout_pending")
	private Integer payoutPending;

	@Column(name = "fringe_effective_date")
	private String fringeEffectiveDate;

	@Column(name = "Deleted")
	private int deleted;

	@Column(name = "update_count")
	private int updateCount;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getAccruedFringeId() {
		return accruedFringeId;
	}

	public void setAccruedFringeId(Long accruedFringeId) {
		this.accruedFringeId = accruedFringeId;
	}

	public Long getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Long fringeLineId) {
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

	public Long getScheduleOccupationId() {
		return scheduleOccupationId;
	}

	public void setScheduleOccupationId(Long scheduleOccupationId) {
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

	public Long getClientProdJobNumberId() {
		return clientProdJobNumberId;
	}

	public void setClientProdJobNumberId(Long clientProdJobNumberId) {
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
