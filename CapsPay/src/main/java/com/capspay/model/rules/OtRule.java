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
  	@NamedQuery(name="OtRule.getOtRuleList" , 
      query="SELECT ot FROM OtRule ot WHERE ot.deleted = 0 ORDER BY ruleName ")
})

@Entity
@Table(name = "Hg_Ot_Rule")
public class OtRule implements Serializable {

	private static final long serialVersionUID = -9160397323391209881L;

	public static final String GET_OT_RULE_LIST = "OtRule.getOtRuleList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Hg_Ot_Rule_Id")
	private Long otRuleId;

	@Column(name = "Rule_Name")
	private String ruleName;

	@Column(name = "Description")
	private String description;

	@Column(name = "Is_Standard_Rule")
	private Integer isStandardRule;

	@Column(name = "Is_Active")
	private Integer isActive;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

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

}
