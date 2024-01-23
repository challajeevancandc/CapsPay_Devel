package com.capspay.model.eor;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Eo_Eor_Employee_W4_State")
public class EorEmployeeW4State implements Serializable {

	private static final long serialVersionUID = 65753011217678082L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_W4_State_Id")
	private Long eorEmployeeW4StateId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "State")
	private String state;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;
	
	@Column(name = "Internal_Param_Name")
	private String internalParamName;
	
	@Column(name = "Value")
	private String paramValue;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Created_On")
	private Date createDatetime;
	
	@Column(name = "Is_Current_State_W4")
	private Integer isCurrentStateW4;

	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;
	
	public Long getEorEmployeeW4StateId() {
		return eorEmployeeW4StateId;
	}

	public void setEorEmployeeW4StateId(Long eorEmployeeW4StateId) {
		this.eorEmployeeW4StateId = eorEmployeeW4StateId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getInternalParamName() {
		return internalParamName;
	}

	public void setInternalParamName(String internalParamName) {
		this.internalParamName = internalParamName;
	}

	public String getParamValue() {
		return paramValue;
	}

	public void setParamValue(String paramValue) {
		this.paramValue = paramValue;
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

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getIsCurrentStateW4() {
		return isCurrentStateW4;
	}

	public void setIsCurrentStateW4(Integer isCurrentStateW4) {
		this.isCurrentStateW4 = isCurrentStateW4;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

}