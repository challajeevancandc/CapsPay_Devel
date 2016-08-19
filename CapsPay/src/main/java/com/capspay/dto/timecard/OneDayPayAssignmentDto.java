package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class OneDayPayAssignmentDto implements Serializable {

	private static final long serialVersionUID = 7042331286855382463L;

	private Integer otherPayAssignmentId;
	private Integer contractId;
	private Integer clientId;
	private Long batchId;
	private Integer unionContractId;
	private String workZone;
	private Integer isOnProd;
	private String scheduleName;
	private String occupationCode;
	private String contractType;
	private String unworkedTk2Val;
	private Integer hirelocationId;
	private Integer scheduleId;
	private Integer scheduleOccupationId;
	private String otherPayCode;
	private String payCode;
	private BigDecimal scaleRate;
	private BigDecimal affectsOtRate;
	private BigDecimal payUsingOccScaleRate;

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
	private String effectiveDate;
	private BigDecimal multiplier = BigDecimal.ZERO;
	private String htgPayCode;
	private Integer dayNumber;
	private String dayOfWeek;
	private int deleted;
	private int updateCount;
	private int updateUser;

	public Integer getOtherPayAssignmentId() {
		return otherPayAssignmentId;
	}

	public void setOtherPayAssignmentId(Integer otherPayAssignmentId) {
		this.otherPayAssignmentId = otherPayAssignmentId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Integer getUnionContractId() {
		return unionContractId;
	}

	public void setUnionContractId(Integer unionContractId) {
		this.unionContractId = unionContractId;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public Integer getIsOnProd() {
		return isOnProd;
	}

	public void setIsOnProd(Integer isOnProd) {
		this.isOnProd = isOnProd;
	}

	public String getScheduleName() {
		return scheduleName;
	}

	public void setScheduleName(String scheduleName) {
		this.scheduleName = scheduleName;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public String getUnworkedTk2Val() {
		return unworkedTk2Val;
	}

	public void setUnworkedTk2Val(String unworkedTk2Val) {
		this.unworkedTk2Val = unworkedTk2Val;
	}

	public Integer getHirelocationId() {
		return hirelocationId;
	}

	public void setHirelocationId(Integer hirelocationId) {
		this.hirelocationId = hirelocationId;
	}

	public Integer getScheduleId() {
		return scheduleId;
	}

	public void setScheduleId(Integer scheduleId) {
		this.scheduleId = scheduleId;
	}

	public Integer getScheduleOccupationId() {
		return scheduleOccupationId;
	}

	public void setScheduleOccupationId(Integer scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}

	public String getOtherPayCode() {
		return otherPayCode;
	}

	public void setOtherPayCode(String otherPayCode) {
		this.otherPayCode = otherPayCode;
	}

	public String getPayCode() {
		return payCode;
	}

	public void setPayCode(String payCode) {
		this.payCode = payCode;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public BigDecimal getAffectsOtRate() {
		return affectsOtRate;
	}

	public void setAffectsOtRate(BigDecimal affectsOtRate) {
		this.affectsOtRate = affectsOtRate;
	}

	public BigDecimal getPayUsingOccScaleRate() {
		return payUsingOccScaleRate;
	}

	public void setPayUsingOccScaleRate(BigDecimal payUsingOccScaleRate) {
		this.payUsingOccScaleRate = payUsingOccScaleRate;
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

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(BigDecimal multiplier) {
		this.multiplier = multiplier;
	}

	public String getHtgPayCode() {
		return htgPayCode;
	}

	public void setHtgPayCode(String htgPayCode) {
		this.htgPayCode = htgPayCode;
	}

	public Integer getDayNumber() {
		return dayNumber;
	}

	public void setDayNumber(Integer dayNumber) {
		this.dayNumber = dayNumber;
	}

	public String getDayOfWeek() {
		return dayOfWeek;
	}

	public void setDayOfWeek(String dayOfWeek) {
		this.dayOfWeek = dayOfWeek;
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

	public int getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}

}
