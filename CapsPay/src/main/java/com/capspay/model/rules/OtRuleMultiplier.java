package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Hg_Ot_Rule_Multiplier")
public class OtRuleMultiplier implements Serializable {

	private static final long serialVersionUID = 8594617418064846078L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Ot_Rule_Multiplier_Id")
	private Integer otRuleMultiplierId;

	@Column(name = "Rule_Sort_Index")
	private Integer ruleSortIndex;

	@Column(name = "Rule_Multiplier_Name")
	private String ruleMultiplierName;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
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
