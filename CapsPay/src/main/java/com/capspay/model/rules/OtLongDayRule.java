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
 * model for rules - OtLongDayRule
 * 
 * @author bpatil
 * 
 */
@NamedQueries({
  	@NamedQuery(name="OtLongDayRule.getOtLongDayRuleComboListByRules" , 
  	                      query="SELECT ot FROM OtLongDayRule ot WHERE ot.deleted = 0 ORDER BY longDayName, description ")	                      
})


@Entity
@Table(name = "hg_rule_long_day")
public class OtLongDayRule implements Serializable {

	private static final long serialVersionUID = 4224142993718574179L;

	public static final String GET_OT_LONG_DAY_RULE_COMBO_LIST_BY_RULES = "OtLongDayRule.getOtLongDayRuleComboListByRules";
	
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idrule_long_day")
	private Long otLongDayRuleId;

	@Column(name = "long_day_name")
	private String longDayName;

	@Column(name = "description")
	private String description;

	@Column(name = "number_of_hours")
	private Double numberOfHours;

	@Column(name = "penalty_start_hours")
	private Double penaltyStartHours;

	@Column(name = "elapsed_hours")
	private Integer elapsedHours;

	@Column(name = "include_travel")
	private Integer includeTravel;

	@Column(name = "replace_hours_after_penalty")
	private Integer replaceHoursAfterPenalty;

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
	@JoinColumn(name="idrule_long_day")
	List<OtLongDayRuleDetail> otLongDayRuleDetailList;

	public Long getOtLongDayRuleId() {
		return otLongDayRuleId;
	}

	public void setOtLongDayRuleId(Long otLongDayRuleId) {
		this.otLongDayRuleId = otLongDayRuleId;
	}

	public String getLongDayName() {
		return longDayName;
	}

	public void setLongDayName(String longDayName) {
		this.longDayName = longDayName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Double getNumberOfHours() {
		return numberOfHours;
	}

	public void setNumberOfHours(Double numberOfHours) {
		this.numberOfHours = numberOfHours;
	}

	public Double getPenaltyStartHours() {
		return penaltyStartHours;
	}

	public void setPenaltyStartHours(Double penaltyStartHours) {
		this.penaltyStartHours = penaltyStartHours;
	}

	public Integer getElapsedHours() {
		return elapsedHours;
	}

	public void setElapsedHours(Integer elapsedHours) {
		this.elapsedHours = elapsedHours;
	}

	public Integer getIncludeTravel() {
		return includeTravel;
	}

	public void setIncludeTravel(Integer includeTravel) {
		this.includeTravel = includeTravel;
	}

	public Integer getReplaceHoursAfterPenalty() {
		return replaceHoursAfterPenalty;
	}

	public void setReplaceHoursAfterPenalty(Integer replaceHoursAfterPenalty) {
		this.replaceHoursAfterPenalty = replaceHoursAfterPenalty;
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

	public List<OtLongDayRuleDetail> getOtLongDayRuleDetailList() {
		return otLongDayRuleDetailList;
	}

	public void setOtLongDayRuleDetailList (List<OtLongDayRuleDetail> otLongDayRuleDetailList) {
		this.otLongDayRuleDetailList = otLongDayRuleDetailList;
	}
}
