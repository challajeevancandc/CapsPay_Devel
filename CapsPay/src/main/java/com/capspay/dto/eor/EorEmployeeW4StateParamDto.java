package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeeW4StateParamDto implements Serializable {

	private static final long serialVersionUID = -4354445645646135057L;

	private String internalParamName;
	private String description;
	private String regex;
	private String regexType;
	private String listValues;
	private String defaultValue;
	private String helpText;
	private Long eorEmployeeW4StateId;
	private String effectiveDate;
	private String state;
	private String paramValue;
	private Integer eorEmployeeId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;
	private String userId;
	private Integer isCurrentStateW4;
	private Long lastPayrollInputId;
	private Boolean isDataMigration = false;

	public String getInternalParamName() {
		return internalParamName;
	}

	public void setInternalParamName(String internalParamName) {
		this.internalParamName = internalParamName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getRegex() {
		return regex;
	}

	public void setRegex(String regex) {
		this.regex = regex;
	}

	public String getRegexType() {
		return regexType;
	}

	public void setRegexType(String regexType) {
		this.regexType = regexType;
	}

	public String getListValues() {
		return listValues;
	}

	public void setListValues(String listValues) {
		this.listValues = listValues;
	}

	public String getDefaultValue() {
		return defaultValue;
	}

	public void setDefaultValue(String defaultValue) {
		this.defaultValue = defaultValue;
	}

	public String getHelpText() {
		return helpText;
	}

	public void setHelpText(String helpText) {
		this.helpText = helpText;
	}

	public Long getEorEmployeeW4StateId() {
		return eorEmployeeW4StateId;
	}

	public void setEorEmployeeW4StateId(Long eorEmployeeW4StateId) {
		this.eorEmployeeW4StateId = eorEmployeeW4StateId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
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

	public Boolean getIsDataMigration() {
		return isDataMigration;
	}

	public void setIsDataMigration(Boolean isDataMigration) {
		this.isDataMigration = isDataMigration;
	}

}