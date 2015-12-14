package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * @author apuppala
 * 
 */
@Entity
@Table(name = "As_Other_Pay_Assignment")
public class ClientOtherPayCostCode implements Serializable {

	private static final long serialVersionUID = 9126243054842637254L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Other_Pay_Assignment_Id")
	private Long clientOtherPayCostCodeId;

	@Column(name = "Client_Id")
	private Long clientId;

	@Column(name = "Other_Pay_Definition_Id")
	private Long otherPayDefinitionId;

	@Column(name = "Effective_Date")
	private Date effectiveDate;

	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "Union_Contract_Id")
	private Long contractUnionId;

	@Column(name = "Schedule_Id")
	private Long contractUnionScheduleId;

	@Column(name = "Schedule_Occupation_Id")
	private Long contractUnionScheduleOccupationId;

	
/*	@Column(name = "idUnion_jurisdiction")
	private Long hireLocationId;
	 
	@Column(name = "Contract_Type") 
	private String contractType;*/
	 

	@Column(name = "Work_Zone")
	private String workZone;

	@Column(name = "Is_Prod")
	private String prod;

	@Column(name = "Budget")
	private String budget;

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

	@Column(name = "Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getClientOtherPayCostCodeId() {
		return clientOtherPayCostCodeId;
	}

	public void setClientOtherPayCostCodeId(Long clientOtherPayCostCodeId) {
		this.clientOtherPayCostCodeId = clientOtherPayCostCodeId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Long otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Long getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Long contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Long getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Long contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

/*	
	 public Long getHireLocationId() { 
	 return hireLocationId; 
	 } 
	 public void setHireLocationId(Long hireLocationId) { 
		 this.hireLocationId = hireLocationId;
	 } 
	 public String getContractType() {
		 return contractType;
	 }
	 public void setContractType(String contractType) { 
		 this.contractType = contractType;
		 }*/
	 
	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public String getProd() {
		return prod;
	}

	public void setProd(String prod) {
		this.prod = prod;
	}

	public String getBudget() {
		return budget;
	}

	public void setBudget(String budget) {
		this.budget = budget;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
