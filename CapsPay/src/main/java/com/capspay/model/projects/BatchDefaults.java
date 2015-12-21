package com.capspay.model.projects;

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
@Table(name = "Pa_Batch_Defaults")
public class BatchDefaults implements Serializable {

	private static final long serialVersionUID = 7884240614345426210L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Batch_Defaults_Id")
	private Integer batchDefaultsId;

	@Column(name = "Batch_Id")
	private Long batchId;

	@Column(name = "Shoot_Date")
	private String shootDate;

	@Column(name = "Work_Zone")
	private String workZone;

	@Column(name = "Crew_Call_Time")
	private String crewCallTime;

	@Column(name = "Is_Ndb_Flag")
	private Integer isNdbFlag;

	@Column(name = "Is_Walking_Meal")
	private Integer isWalkingMeal;

	@Column(name = "Is_Grace_Meal1")
	private Integer isGraceMeal1;

	@Column(name = "Is_Grace_Meal2")
	private Integer isGraceMeal2;

	@Column(name = "Is_Grace_Wrap")
	private Integer IsGraceWrap;

	@Column(name = "Time_In")
	private BigDecimal time_In;

	@Column(name = "Time_M1_In")
	private BigDecimal timeM1In;

	@Column(name = "Time_M1_Out")
	private BigDecimal timeM1Out;

	@Column(name = "Time_Out")
	private BigDecimal time_Out;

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

	@Column(name = "Is_Deleted")
	private Integer isDeleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getBatchDefaultsId() {
		return batchDefaultsId;
	}

	public void setBatchDefaultsId(Integer batchDefaultsId) {
		this.batchDefaultsId = batchDefaultsId;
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

	public String getCrewCallTime() {
		return crewCallTime;
	}

	public void setCrewCallTime(String crewCallTime) {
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
		return IsGraceWrap;
	}

	public void setIsGraceWrap(Integer isGraceWrap) {
		IsGraceWrap = isGraceWrap;
	}

	public BigDecimal getTime_In() {
		return time_In;
	}

	public void setTime_In(BigDecimal time_In) {
		this.time_In = time_In;
	}

	public BigDecimal getTimeM1In() {
		return timeM1In;
	}

	public void setTimeM1In(BigDecimal timeM1In) {
		this.timeM1In = timeM1In;
	}

	public BigDecimal getTimeM1Out() {
		return timeM1Out;
	}

	public void setTimeM1Out(BigDecimal timeM1Out) {
		this.timeM1Out = timeM1Out;
	}

	public BigDecimal getTime_Out() {
		return time_Out;
	}

	public void setTime_Out(BigDecimal time_Out) {
		this.time_Out = time_Out;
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

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
