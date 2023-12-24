package com.capspay.model.common;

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

@NamedQueries({
	@NamedQuery(name="State.getStateList" , 
	                      query="SELECT s FROM State s ORDER BY s.name")
})

@Entity
@Table(name = "Pr_Tax_States")
public class State implements Serializable {

	private static final long serialVersionUID = 6008944594536669518L;
	
	public static final String GET_STATE_LIST = "State.getStateList";
	
	@Id
	@GeneratedValue(strategy=GenerationType.IDENTITY)
	@Column(name = "Pr_Tax_States_Id")
	private Integer taxStateId;
	
	@Column(name = "State_Num")
	private String stateNum;
	
	@Column(name = "State_Code")
	private String state;
	
	@Column(name = "State_Name")
	private String name;
	
	@Column(name = "Is_Default_Fed_W4")
	private int isDefaultFedW4;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Updated_On")
	private Date updateDateTime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Created_On")
	private Date createDateTime;
	
	@Column(name = "Is_Nondiscretionary")
	private Integer isNondiscretionary;
	
	@Column(name = "Is_Affects_MP_Rule")
	private Integer isAffectsMpRule;
	
	@Column(name = "Is_Affects_OT_Rule")
	private Integer isAffectsOtRule;
	


	public Integer getTaxStateId() {
		return taxStateId;
	}

	public void setTaxStateId(Integer taxStateId) {
		this.taxStateId = taxStateId;
	}

	public String getStateNum() {
		return stateNum;
	}

	public void setStateNum(String stateNum) {
		this.stateNum = stateNum;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getName() {
		return this.state + " - " + name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public int getIsDefaultFedW4() {
		return isDefaultFedW4;
	}

	public void setIsDefaultFedW4(int isDefaultFedW4) {
		this.isDefaultFedW4 = isDefaultFedW4;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
	public Date getUpdateDateTime() {
		return updateDateTime;
	}

	public void setUpdateDateTime(Date updateDateTime) {
		this.updateDateTime = updateDateTime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getCreateDateTime() {
		return createDateTime;
	}

	public void setCreateDateTime(Date createDateTime) {
		this.createDateTime = createDateTime;
	}

	public Integer getIsNondiscretionary() {
		return isNondiscretionary;
	}

	public void setIsNondiscretionary(Integer isNondiscretionary) {
		this.isNondiscretionary = isNondiscretionary;
	}

	public Integer getIsAffectsMpRule() {
		return isAffectsMpRule;
	}

	public void setIsAffectsMpRule(Integer isAffectsMpRule) {
		this.isAffectsMpRule = isAffectsMpRule;
	}

	public Integer getIsAffectsOtRule() {
		return isAffectsOtRule;
	}

	public void setIsAffectsOtRule(Integer isAffectsOtRule) {
		this.isAffectsOtRule = isAffectsOtRule;
	}
		
 
}
