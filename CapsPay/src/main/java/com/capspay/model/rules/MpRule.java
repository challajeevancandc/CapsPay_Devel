package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import javax.persistence.CascadeType;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToMany;
import javax.persistence.Table;

/**
 * model for rules - MpRules
 * 
 * @author svangara
 * 
 */
@NamedQueries({
  	@NamedQuery(name="MpRule.getMpRulesComboList" , 
  	                      query="SELECT mp FROM MpRule mp WHERE mp.deleted = 0 ORDER BY mp.mpRuleId, mp.mpName, mp.description "),
  	@NamedQuery(name="MpRule.getMpRulesList" , 
	                      query="SELECT mp FROM MpRule mp WHERE mp.deleted = 0 ORDER BY mp.mpName, mp.description, mp.mpRuleNum ")
})

@Entity
@Table(name = "hg_meal_penalty")
public class MpRule implements Serializable {

	private static final long serialVersionUID = -4350255799729862323L;

	public static final String GET_MP_RULES_COMBO_LIST = "MpRule.getMpRulesComboList";
	public static final String GET_MP_RULES_LIST = "MpRule.getMpRulesList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idMeal_penalty")
	private Long mpRuleId;

	@Column(name = "MP_rule_num")
	private Integer mpRuleNum;

	@Column(name = "MP_name")
	private String mpName;

	@Column(name = "description")
	private String description;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToMany(orphanRemoval = true, fetch = FetchType.LAZY, cascade =  CascadeType.PERSIST)
	@JoinColumn(name="idMeal_penalty")
	List<MpRuleHeader> mpRuleHeaderList;

	public Long getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Long mpRuleId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public List<MpRuleHeader> getMpRuleHeaderList() {
		return mpRuleHeaderList;
	}

	public void setMpRuleHeaderList(List<MpRuleHeader> mpRuleHeaderList) {
		this.mpRuleHeaderList = mpRuleHeaderList;
	}

}
