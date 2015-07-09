package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class GLAccountDto implements Serializable {

	private static final long serialVersionUID = 4178503375072272763L;

	private Long id;
	private Long ideor;
	private String glAcct;
	private String description;
	private Long idoverheadType;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private String glAcctName;
	private Boolean success = false;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public Long getIdeor() {
		return ideor;
	}

	public void setIdeor(Long ideor) {
		this.ideor = ideor;
	}

	public String getGlAcct() {
		return glAcct;
	}

	public void setGlAcct(String glAcct) {
		this.glAcct = glAcct;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Long getIdoverheadType() {
		return idoverheadType;
	}

	public void setIdoverheadType(Long idoverheadType) {
		this.idoverheadType = idoverheadType;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public String getGlAcctName() {
		return glAcctName;
	}

	public void setGlAcctName(String glAcctName) {
		this.glAcctName = glAcctName;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
