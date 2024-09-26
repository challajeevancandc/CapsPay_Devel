package com.capspay.dto.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class BatchDefaultDto implements Serializable {

	private static final long serialVersionUID = 8209406422958622188L;

	private Integer batchDefaultId;
	private Long batchId;
	private String shootDate;
	private String workZone;
	private BigDecimal crewCallTime;
	private Integer isNdbFlag;
	private Integer isWalkingMeal;
	private Integer isGraceMeal1;
	private Integer isGraceMeal2;
	private Integer isGraceWrap;
	private BigDecimal timeIn;
	private BigDecimal timeM1Out;
	private BigDecimal timeM1In;
	private BigDecimal timeOut;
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
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private Integer projectLocationId;
	private String sDate;

	public Integer getBatchDefaultId() {
		return batchDefaultId;
	}

	public void setBatchDefaultId(Integer batchDefaultId) {
		this.batchDefaultId = batchDefaultId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getShootDate() {
		return shootDate;
	}

	public void setShootDate(String shootDate) {
		this.shootDate = shootDate;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public BigDecimal getCrewCallTime() {
		return crewCallTime;
	}

	public void setCrewCallTime(BigDecimal crewCallTime) {
		this.crewCallTime = crewCallTime;
	}

	public Integer getIsNdbFlag() {
		return isNdbFlag;
	}

	public void setIsNdbFlag(Integer isNdbFlag) {
		this.isNdbFlag = isNdbFlag;
	}

	public Integer getIsWalkingMeal() {
		return isWalkingMeal;
	}

	public void setIsWalkingMeal(Integer isWalkingMeal) {
		this.isWalkingMeal = isWalkingMeal;
	}

	public Integer getIsGraceMeal1() {
		return isGraceMeal1;
	}

	public void setIsGraceMeal1(Integer isGraceMeal1) {
		this.isGraceMeal1 = isGraceMeal1;
	}

	public Integer getIsGraceMeal2() {
		return isGraceMeal2;
	}

	public void setIsGraceMeal2(Integer isGraceMeal2) {
		this.isGraceMeal2 = isGraceMeal2;
	}

	public Integer getIsGraceWrap() {
		return isGraceWrap;
	}

	public void setIsGraceWrap(Integer isGraceWrap) {
		this.isGraceWrap = isGraceWrap;
	}

	public BigDecimal getTimeIn() {
		return timeIn;
	}

	public void setTimeIn(BigDecimal timeIn) {
		this.timeIn = timeIn;
	}

	public BigDecimal getTimeM1Out() {
		return timeM1Out;
	}

	public void setTimeM1Out(BigDecimal timeM1Out) {
		this.timeM1Out = timeM1Out;
	}

	public BigDecimal getTimeM1In() {
		return timeM1In;
	}

	public void setTimeM1In(BigDecimal timeM1In) {
		this.timeM1In = timeM1In;
	}

	public BigDecimal getTimeOut() {
		return timeOut;
	}

	public void setTimeOut(BigDecimal timeOut) {
		this.timeOut = timeOut;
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

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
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

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public String getsDate() {
		return sDate;
	}

	public void setsDate(String sDate) {
		this.sDate = sDate;
	}
}
