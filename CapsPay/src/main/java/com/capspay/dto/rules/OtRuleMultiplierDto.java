package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class OtRuleMultiplierDto implements Serializable {

	private static final long serialVersionUID = 8453842283255702709L;

	private Integer otRuleMultiplierId;
	private Integer ruleSortIndex;
	private String ruleMultiplierName;
	private Integer deleted;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;

	public Integer getOtRuleMultiplierId() {
		return otRuleMultiplierId;
	}

	public void setOtRuleMultiplierId(Integer otRuleMultiplierId) {
		this.otRuleMultiplierId = otRuleMultiplierId;
	}

	public Integer getRuleSortIndex() {
		return ruleSortIndex;
	}

	public void setRuleSortIndex(Integer ruleSortIndex) {
		this.ruleSortIndex = ruleSortIndex;
	}

	public String getRuleMultiplierName() {
		return ruleMultiplierName;
	}

	public void setRuleMultiplierName(String ruleMultiplierName) {
		this.ruleMultiplierName = ruleMultiplierName;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
