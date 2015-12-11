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
 * model for rules - Fringe Rule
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
@Table(name = "fr_fringe_rule")
public class FringeRule implements Serializable {

	private static final long serialVersionUID = -1748504269596692504L;
	
	public static final String GET_FRINGE_RULE_LIST_BY_RULES = "FringeRule.getFringeRuleListByRules";
	public static final String GET_FRINGE_RULE_COMBO_LIST_BY_RULES = "FringeRule.getFringeRuleComboListByRules";
	

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idfr_fringe_rule")
	private Long fringeRuleId;

	@Column(name = "fringe_code")
	private String fringeCode;

	@Column(name = "fringe_description")
	private String fringeDescription;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;


	public Long getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Long fringeRuleId) {
	   if(fringeRuleId==null){
		   this.fringeRuleId=0L; 
	   }
	   else{
		this.fringeRuleId = fringeRuleId;
	   }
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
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
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
