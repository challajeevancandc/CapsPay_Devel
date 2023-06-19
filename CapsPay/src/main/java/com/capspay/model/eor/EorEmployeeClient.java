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
@Table(name = "Eo_Eor_Employee_Client")
public class EorEmployeeClient implements Serializable {

	private static final long serialVersionUID = -438096186826307716L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Client_Id")
	private Integer eorEmployeeClientId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Client_Id")
	private Integer clientId;
	
	@Column(name = "Client_Employee_Alternate_Id")
	private Integer clientEmployeeAlternateID;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Created_By", updatable = false)
	private Integer createdBy;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	public Integer getEorEmployeeClientId() {
		return eorEmployeeClientId;
	}

	public void setEorEmployeeClientId(Integer eorEmployeeClientId) {
		this.eorEmployeeClientId = eorEmployeeClientId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getClientEmployeeAlternateID() {
		return clientEmployeeAlternateID;
	}

	public void setClientEmployeeAlternateID(Integer clientEmployeeAlternateID) {
		this.clientEmployeeAlternateID = clientEmployeeAlternateID;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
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

	public Integer getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}
}