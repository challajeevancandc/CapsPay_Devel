package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Tc_Timecard_Type")
public class TimeCardType implements Serializable {

	private static final long serialVersionUID = 437635433049191508L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Timecard_Type_Id")
	private Integer timeCardTypeId;
	
	@Column(name = "Timecard_Type")
	private String timeCardType;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Created_On")
	private Date createDatetime;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updatedUser;
	
	@Column(name = "Created_By")
	private Integer createdUser;


	public Integer getTimeCardTypeId() {
		return timeCardTypeId;
	}

	public void setTimeCardTypeId(Integer timeCardTypeId) {
		this.timeCardTypeId = timeCardTypeId;
	}

	public String getTimeCardType() {
		return timeCardType;
	}

	public void setTimeCardType(String timeCardType) {
		this.timeCardType = timeCardType;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer Deleted) {
		this.deleted = Deleted;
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

	public Integer getUpdatedUser() {
		return updatedUser;
	}

	public void setUpdatedUser(Integer updatedUser) {
		this.updatedUser = updatedUser;
	}

	public Integer getCreatedUser() {
		return createdUser;
	}

	public void setCreatedUser(Integer createdUser) {
		this.createdUser = createdUser;
	}

}
