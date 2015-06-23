package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class WcMappingDto implements Serializable {

	private static final long serialVersionUID = -3295124501222541738L;

	private Long id;
	private Long idaxWorkCompDef;
	private String state;
	private String amWcompCode;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDateTime;
	private Long updateUser;
	
	public Long getId() {
		return id;
	}
	public void setId(Long id) {
		this.id = id;
	}
	public Long getIdaxWorkCompDef() {
		return idaxWorkCompDef;
	}
	public void setIdaxWorkCompDef(Long idaxWorkCompDef) {
		this.idaxWorkCompDef = idaxWorkCompDef;
	}
	public String getState() {
		return state;
	}
	public void setState(String state) {
		this.state = state;
	}
	public String getAmWcompCode() {
		return amWcompCode;
	}
	public void setAmWcompCode(String amWcompCode) {
		this.amWcompCode = amWcompCode;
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
	public Date getUpdateDateTime() {
		return updateDateTime;
	}
	public void setUpdateDateTime(Date updateDateTime) {
		this.updateDateTime = updateDateTime;
	}
	public Long getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
	
}
