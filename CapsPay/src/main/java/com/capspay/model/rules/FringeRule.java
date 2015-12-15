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
	@NamedQuery(name="FringeRule.getFringeRuleListByRules" , 
	                      query="SELECT fr FROM FringeRule fr WHERE fr.deleted = 0 ORDER BY fringeCode, fringeDescription "),
  	@NamedQuery(name="FringeRule.getFringeRuleComboListByRules" , 
  	                      query="SELECT fr FROM FringeRule fr WHERE fr.deleted = 0 ORDER BY fringeCode ")	                      
})

@Entity
@Table(name = "Fr_Fringe_Rule")
public class FringeRule implements Serializable {

	private static final long serialVersionUID = -1748504269596692504L;

	public static final String GET_FRINGE_RULE_LIST_BY_RULES = "FringeRule.getFringeRuleListByRules";
	public static final String GET_FRINGE_RULE_COMBO_LIST_BY_RULES = "FringeRule.getFringeRuleComboListByRules";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Fr_Fringe_Rule_Id")
	private Integer fringeRuleId;

	@Column(name = "Fringe_Code")
	private String fringeCode;

	@Column(name = "Fringe_Description")
	private String fringeDescription;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Integer fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}

	public String getFringeCode() {
		return fringeCode;
	}

	public void setFringeCode(String fringeCode) {
		this.fringeCode = fringeCode;
	}

	public String getFringeDescription() {
		return fringeDescription;
	}

	public void setFringeDescription(String fringeDescription) {
		this.fringeDescription = fringeDescription;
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
