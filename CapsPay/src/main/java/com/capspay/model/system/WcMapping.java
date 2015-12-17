package com.capspay.model.system;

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
@Table(name = "Ax_Work_Comp_Mapping")
public class WcMapping implements Serializable {

	private static final long serialVersionUID = -8276331755131310096L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Ax_Work_Comp_Mapping_Id")
	private Integer workersCompenastionMappingId;

	@Column(name = "Ax_Work_Comp_Def_Id")
	private Integer workersCompensationId;

	@Column(name = "State")
	private String state;

	@Column(name = "Am_Wcomp_Code")
	private String workersCompensationCode;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getWorkersCompenastionMappingId() {
		return workersCompenastionMappingId;
	}

	public void setWorkersCompenastionMappingId(Integer workersCompenastionMappingId) {
		this.workersCompenastionMappingId = workersCompenastionMappingId;
	}

	public Integer getWorkersCompensationId() {
		return workersCompensationId;
	}

	public void setWorkersCompensationId(Integer workersCompensationId) {
		this.workersCompensationId = workersCompensationId;
	}

	public String getWorkersCompensationCode() {
		return workersCompensationCode;
	}

	public void setWorkersCompensationCode(String workersCompensationCode) {
		this.workersCompensationCode = workersCompensationCode;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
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

}
