package com.capspay.model.setup;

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
 * model for set up WcGroup
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name = "WcGroup.getWcGroupList", 
							query = "SELECT wg FROM WcGroup wg WHERE wg.deleted = 0  ORDER BY  wg.wcGroup, wg.description, wg.revenueGlAccount"),
	@NamedQuery(name = "WcGroup.checkWcGroup", 
							query = "SELECT Count(wg) FROM WcGroup wg WHERE wg.deleted = 0 AND wg.wcGroup = :wcGroup  ") 
})


@Entity
@Table(name = "Cf_Wc_Group")
public class WcGroup implements Serializable {

	private static final long serialVersionUID = -6740122510099754225L;
	
	public static final String GET_WC_GROUP_LIST = "WcGroup.getWcGroupList";
	public static final String CHECK_WC_GROUP = "WcGroup.checkWcGroup";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Wc_Group_Id")
	private Integer wcGroupId;

	@Column(name = "Wc_Group")
	private String wcGroup;

	@Column(name = "Description")
	private String description;

	@Column(name = "Is_Ot_Premium")
	private Integer isOtPremium;

	@Column(name = "Is_Exclude_Corp")
	private Integer isExcludeCorp;

	@Column(name = "Exp_Ratio")
	private Double expenseRatio;

	@Column(name = "Exp_Gl_Acct")
	private String expenseGlAccount;

	@Column(name = "Lia_Gl_Acct")
	private String liableGlAccount;

	@Column(name = "Rev_Gl_Acct")
	private String revenueGlAccount;

	@Column(name = "Is_Active")
	private Integer isActive;

	@Column(name = "Is_deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount ;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public String getWcGroup() {
		return wcGroup;
	}

	public void setWcGroup(String wcGroup) {
		this.wcGroup = wcGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsOtPremium() {
		return isOtPremium;
	}

	public void setIsOtPremium(Integer isOtPremium) {
		this.isOtPremium = isOtPremium;
	}

	public Integer getIsExcludeCorp() {
		return isExcludeCorp;
	}

	public void setIsExcludeCorp(Integer isExcludeCorp) {
		this.isExcludeCorp = isExcludeCorp;
	}

	public Double getExpenseRatio() {
		return expenseRatio;
	}

	public void setExpenseRatio(Double expenseRatio) {
		this.expenseRatio = expenseRatio;
	}
		
	public String getExpenseGlAccount() {
		return expenseGlAccount;
	}

	public void setExpenseGlAccount(String expenseGlAccount) {
		this.expenseGlAccount = expenseGlAccount;
	}

	public String getLiableGlAccount() {
		return liableGlAccount;
	}

	public void setLiableGlAccount(String liableGlAccount) {
		this.liableGlAccount = liableGlAccount;
	}

	public String getRevenueGlAccount() {
		return revenueGlAccount;
	}

	public void setRevenueGlAccount(String revenueGlAccount) {
		this.revenueGlAccount = revenueGlAccount;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
