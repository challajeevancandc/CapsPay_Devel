package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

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
 * model for rules - OTRules
 * 
 * @author svangara
 * 
 */
@NamedQueries({
  	@NamedQuery(name="OtRule.getOTRulesComboListByRules" , 
  	                      query="SELECT ot FROM OtRule ot WHERE ot.deleted = 0 ORDER BY ruleName "),	
  	@NamedQuery(name="OtRule.getOtRuleList" , 
      query="SELECT ot FROM OtRule ot WHERE ot.deleted = 0 ORDER BY ruleName ")
})


@Entity
@Table(name = "hg_rule")
public class OtRule implements Serializable {

	private static final long serialVersionUID = -9160397323391209881L;
	
	public static final String GET_OT_RULE_COMBO_LIST_BY_RULES = "OtRule.getOtRuleComboListByRules";
	
	public static final String GET_OT_RULE_LIST = "OtRule.getOtRuleList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_rule")
	private Long otRuleId;
	
	@Column(name = "rule_name")
	private String ruleName;
	
	@Column(name = "description")
	private String description;
	
	@Column(name = "is_standard_rule")
	private Integer isStandardRule;
	
	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	@OneToMany(orphanRemoval = true, fetch = FetchType.LAZY)
	@JoinColumn(name="otRuleId")
	List<OtRuleHeader> otRuleHeaderList;
	
	public Long getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(Long otRuleId) {
		this.otRuleId = otRuleId;
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsStandardRule() {
		return isStandardRule;
	}

	public void setIsStandardRule(Integer isStandardRule) {
		this.isStandardRule = isStandardRule;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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

	public List<OtRuleHeader> getOtRuleHeaderList() {
		return otRuleHeaderList;
	}

	public void setOtRuleHeaderList(List<OtRuleHeader> otRuleHeaderList) {
		this.otRuleHeaderList = otRuleHeaderList;
	}
}
