package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * 
 * @author svangara
 * 
 */
@NamedQueries({
  	@NamedQuery(name="MpRule.getMpRulesComboList" , 
  	                      query="SELECT mp FROM MpRule mp WHERE mp.deleted = 0 ORDER BY mp.mpRuleId, mp.mpName, mp.description ")
})

@Entity
@Table(name = "Hg_Meal_Penalty")
public class MpRule implements Serializable {

	private static final long serialVersionUID = -4350255799729862323L;

	public static final String GET_MP_RULES_COMBO_LIST = "MpRule.getMpRulesComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Meal_Penalty_Id")
	private Integer mpRuleId;

	@Column(name = "Mp_Rule_Num")
	private Integer mpRuleNum;

	@Column(name = "Mp_Name")
	private String mpName;

	@Column(name = "Description")
	private String description;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Integer mpRuleId) {
		this.mpRuleId = mpRuleId;
	}

	public Integer getMpRuleNum() {
		return mpRuleNum;
	}

	public void setMpRuleNum(Integer mpRuleNum) {
		this.mpRuleNum = mpRuleNum;
	}

	public String getMpName() {
		return mpName;
	}

	public void setMpName(String mpName) {
		this.mpName = mpName;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
