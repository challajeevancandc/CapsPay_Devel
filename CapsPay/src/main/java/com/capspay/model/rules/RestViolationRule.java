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
 * model for rules - RestViolationRules
 * 
 * @author svangara
 * 
 */
@NamedQueries({
  	@NamedQuery(name="RestViolationRule.getRestViolationRulesList" , 
  	                      query="SELECT r FROM RestViolationRule r WHERE r.deleted = 0 ORDER BY ruleName ")	                      
})


@Entity
@Table(name = "hg_rest_violation_rule")
public class RestViolationRule implements Serializable {

	private static final long serialVersionUID = -3962332905070495126L;

	public static final String GET_REST_VIOLATION_RULES_LIST = "RestViolationRule.getRestViolationRulesList";
	
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_rest_violation_rule")
	private Long restViolationRuleId;
	
	@Column(name = "rule_name")
	private String ruleName;
	
	@Column(name = "description")
	private String description;
	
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
	
	@OneToMany(orphanRemoval = true, fetch = FetchType.LAZY, cascade =  CascadeType.PERSIST)
	@JoinColumn(name="idhg_rest_violation_rule")
	List<RestViolationRuleDetail> restViolationRuleDetailList;
	
	public Long getRestViolationRuleId() {
		return restViolationRuleId;
	}

	public void setRestViolationRuleId(Long restViolationRuleId) {
		this.restViolationRuleId = restViolationRuleId;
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

	public List<RestViolationRuleDetail> getRestViolationRuleDetailList() {
		return restViolationRuleDetailList;
	}

	public void setRestViolationRuleDetailList(
			List<RestViolationRuleDetail> restViolationRuleDetailList) {
		this.restViolationRuleDetailList = restViolationRuleDetailList;
	}
	
	
}
