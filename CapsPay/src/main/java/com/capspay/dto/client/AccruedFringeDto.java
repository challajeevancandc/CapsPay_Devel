package com.capspay.dto.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class AccruedFringeDto implements Serializable {

	private static final long serialVersionUID = -1295477019560268376L;

	private Long accruedFringeId;
	private Long fringeLineId;
	private Long timecardHeaderId;
	private Long timecardDayId;
	private Long scheduleOccupationId;
	private String multiplierCode;
	private BigDecimal fringeRate;
	private String calcBy;
	private BigDecimal fringeQuantity;
	private BigDecimal fringeAmount;
	private Long clientProdJobNumberId;
	private String tk1ValueFringe;
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	private String tk6Value;
	private String tk7Value;
	private String tk8Value;
	private String tk9Value;
	private String tk10Value;
	private Integer payoutPending;
	private String fringeEffectiveDate;
	private int deleted;
	private int updateCount;
	private Date createDatetime;
	private Date updateDatetime;
	private Long updateUser;

	private Long eorId;
	private Long clientId;
	private Long fringeTypeId;
	private String clientName;
	private String projectName;
	private String fringeType;
	private String batchId;
	private Long projectId;
	private String payTypeCode;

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

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(Long fringeTypeId) {
		this.fringeTypeId = fringeTypeId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public String getFringeType() {
		return fringeType;
	}

	public void setFringeType(String fringeType) {
		this.fringeType = fringeType;
	}

	public String getBatchId() {
		return batchId;
	}

	public void setBatchId(String batchId) {
		this.batchId = batchId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public String getPayTypeCode() {
		return payTypeCode;
	}

	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}

}
