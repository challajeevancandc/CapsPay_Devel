package com.capspay.dto.eor;

import java.io.Serializable;

public class FMSW4StateParamDto implements Serializable {

	private static final long serialVersionUID = -4354445645646135057L;

	private String internalParamName;
	private String listValues;
	private Long eorEmployeeW4StateId;
	private String state;
	private String paramValue;
	private Integer eorEmployeeId;
	private Integer deleted;
	private Integer updateUser;
	private Integer isCurrentStateW4;

	public String getInternalParamName() {
		return internalParamName;
	}

	public void setInternalParamName(String internalParamName) {
		this.internalParamName = internalParamName;
	}

	public String getListValues() {
		return listValues;
	}

	public void setListValues(String listValues) {
		this.listValues = listValues;
	}

	public Long getEorEmployeeW4StateId() {
		return eorEmployeeW4StateId;
	}

	public void setEorEmployeeW4StateId(Long eorEmployeeW4StateId) {
		this.eorEmployeeW4StateId = eorEmployeeW4StateId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getParamValue() {
		return paramValue;
	}

	public void setParamValue(String paramValue) {
		this.paramValue = paramValue;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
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

	public Integer getIsCurrentStateW4() {
		return isCurrentStateW4;
	}

	public void setIsCurrentStateW4(Integer isCurrentStateW4) {
		this.isCurrentStateW4 = isCurrentStateW4;
	}

}