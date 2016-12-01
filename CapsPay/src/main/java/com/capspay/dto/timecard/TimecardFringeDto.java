package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class TimecardFringeDto implements Serializable {

	private static final long serialVersionUID = -2168799719411809141L;
	
	private Long timecardHeaderId;
	private Long timecardDayId;
	private Integer clientId;
	private Long batchId;
	private long employeeId;
	private long projectEmployeeId;
	private Integer contractId;
	private String workStartDate;
	private Integer fringeLineId;
	private BigDecimal fringeAmount;
	private Integer deleted;
	private Integer updateCount;
	private Integer updateUser;
	private Integer returnedRows;
	
	private String fringeEffectiveDate;
	private Integer scheduleOccupationId;
    private BigDecimal fringeQuantity;
    private BigDecimal fringeRate;
    private String multiplierCode;
    private String calculatedBy;
    private String fringeEpisode;
    
  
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
    
    
	private Long accruedFringeId;
	private Integer contractUnionScheduleOccupationId;
	private Integer clientProdJobNumberId;
	private String tk1ValueFringe;
	private Integer payoutPending;
	private Date updateDatetime;
	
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
	public long getEmployeeId() {
		return employeeId;
	}
	public void setEmployeeId(long employeeId) {
		this.employeeId = employeeId;
	}	
	public long getProjectEmployeeId() {
		return projectEmployeeId;
	}
	public void setProjectEmployeeId(long projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}
	public Integer getContractId() {
		return contractId;
	}
	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}
	public String getWorkStartDate() {
		return workStartDate;
	}
	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}
	public Integer getFringeLineId() {
		return fringeLineId;
	}
	public void setFringeLineId(Integer fringeLineId) {
		this.fringeLineId = fringeLineId;
	}
	public BigDecimal getFringeAmount() {
		return fringeAmount;
	}
	public void setFringeAmount(BigDecimal fringeAmount) {
		this.fringeAmount = fringeAmount;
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
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public Integer getReturnedRows() {
		return returnedRows;
	}
	public void setReturnedRows(Integer returnedRows) {
		this.returnedRows = returnedRows;
	}
	public String getFringeEffectiveDate() {
		return fringeEffectiveDate;
	}
	public void setFringeEffectiveDate(String fringeEffectiveDate) {
		this.fringeEffectiveDate = fringeEffectiveDate;
	}
	public Integer getScheduleOccupationId() {
		return scheduleOccupationId;
	}
	public void setScheduleOccupationId(Integer scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}
	public BigDecimal getFringeQuantity() {
		return fringeQuantity;
	}
	public void setFringeQuantity(BigDecimal fringeQuantity) {
		this.fringeQuantity = fringeQuantity;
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
	public String getFringeEpisode() {
		return fringeEpisode;
	}
	public void setFringeEpisode(String fringeEpisode) {
		this.fringeEpisode = fringeEpisode;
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
	public String getMultiplierCode() {
		return multiplierCode;
	}
	public void setMultiplierCode(String multiplierCode) {
		this.multiplierCode = multiplierCode;
	}
	public Long getAccruedFringeId() {
		return accruedFringeId;
	}
	public void setAccruedFringeId(Long accruedFringeId) {
		this.accruedFringeId = accruedFringeId;
	}
	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}
	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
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
	public Integer getPayoutPending() {
		return payoutPending;
	}
	public void setPayoutPending(Integer payoutPending) {
		this.payoutPending = payoutPending;
	}
	public Date getUpdateDatetime() {
		return updateDatetime;
	}
	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}
	

/*	 private int maximumRows = 200;
	 private int returnedRows = 0;
	 private boolean isud = false;
	 private String sessionId = "";
	 
	 private int idclient = 0;

	 private String[] idtcFringe;
	 private String[] idTimecardHeader;
	 private String[] idTimecardDay;
	 private String[] idEmployee;
	 private String[] idClient;
	 private String[] idContract;
	 private String[] idProjectEmployee;
	 private String[] date;
	 private String[] idProject;
	 private String[] deleted;
	 private String[] updateCount;
	 private String[] updateUser;
	 
	 private String[] idfrFringeLine; 
	 private String[] fringeEffectiveDate; 
	 private String[] idScheduleOccupation;
	 private String[] payToEmployee; 
	 private String[] billToClient; 
	 private String[] description; 
	 private String[] fringeRate; 
	 private String[] calcBy; 
	 private String[] fringeQuantity; 
	 private String[] fringeAmount; 
	 private String[] tk1Name;
	 private String[] tk1Val;
	 private String[] tk2Name;
	 private String[] tk2Val;
	 private String[] tk3Name;
	 private String[] tk3Val;
	 private String[] tk4Name;
	 private String[] tk4Val;
	 private String[] tk5Name;
	 private String[] tk5Val;
	 private String[] tk6Name;
	 private String[] tk6Val;
	 private String[] tk7Name;
	 private String[] tk7Val;
	 private String[] tk8Name;
	 private String[] tk8Val;
	 private String[] tk9Name;
	 private String[] tk9Val;
	 private String[] tk10Name;
	 private String[] tk10Val;
	 
	 private int[] episodeKey;
	 private String[] episodeValue;
	 private String[] units;
	 private String[] hoursOnly1X;
	 private String[] negRate;
	 private String[] multiplier; 
	 private String[] negPaid;
	 private String[] negPayAll1X;
	 private String[] negPayOnly1X;
	 private String[] scaleRate;
	 private String[] scalePay;
	 private String[] scalePayOnly1X;
	 private String[] dworkstart;
	 private int[] gGridIndex;*/
	
	
	
	
}
