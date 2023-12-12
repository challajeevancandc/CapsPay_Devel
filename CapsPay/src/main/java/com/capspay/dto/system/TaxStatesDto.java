package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class TaxStatesDto implements Serializable {

	private static final long serialVersionUID = 4498128237127791498L;

	private Integer taxStateId;
	private String name;
	private String state;
	private String stateNum;
	private int isDefaultFedW4;
	private Integer isNondiscretionary;
	private Integer isAffectsMpRule;
	private Integer isAffectsOtRule;
	private Integer deleted=0;
	private Integer updateCount;
	private Date updateDatetime = new Date();
	private Integer updateUser;
	private String userId;
	public Integer getTaxStateId() {
		return taxStateId;
	}
	public void setTaxStateId(Integer taxStateId) {
		this.taxStateId = taxStateId;
	}
	public Integer getIsNondiscretionary() {
		return isNondiscretionary;
	}
	public void setIsNondiscretionary(Integer isNondiscretionary) {
		this.isNondiscretionary = isNondiscretionary;
	}
	public Integer getIsAffectsMpRule() {
		return isAffectsMpRule;
	}
	public void setIsAffectsMpRule(Integer isAffectsMpRule) {
		this.isAffectsMpRule = isAffectsMpRule;
	}
	public Integer getIsAffectsOtRule() {
		return isAffectsOtRule;
	}
	public void setIsAffectsOtRule(Integer isAffectsOtRule) {
		this.isAffectsOtRule = isAffectsOtRule;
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
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}
	public String getStateNum() {
		return stateNum;
	}
	public void setStateNum(String stateNum) {
		this.stateNum = stateNum;
	}
	public String getName() {
		return name;
	}
	public void setName(String name) {
		this.name = name;
	}
	public String getState() {
		return state;
	}
	public void setState(String state) {
		this.state = state;
	}
	public int getIsDefaultFedW4() {
		return isDefaultFedW4;
	}
	public void setIsDefaultFedW4(int isDefaultFedW4) {
		this.isDefaultFedW4 = isDefaultFedW4;
	}
	public Integer getDeleted() {
		return deleted;
	}
	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
	public Date getUpdateDatetime() {
		return updateDatetime;
	}
	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}


}
