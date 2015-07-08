package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class CategoryTypeDto implements Serializable {

	private static final long serialVersionUID = 882420048353132419L;

	private Long id;
	private Long ideor;
	private String catType;
	private String description;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private String catTypeDes;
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

	public String getCatType() {
		return catType;
	}

	public void setCatType(String catType) {
		this.catType = catType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public String getCatTypeDes() {
		return catTypeDes;
	}

	public void setCatTypeDes(String catTypeDes) {
		this.catTypeDes = catTypeDes;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
