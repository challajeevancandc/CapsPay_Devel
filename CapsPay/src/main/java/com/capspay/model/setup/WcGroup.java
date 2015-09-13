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
	@NamedQuery(name = "WcGroup.getWcGroupComboList", 
							query = "SELECT wg FROM WcGroup wg WHERE wg.deleted = 0  ORDER BY wg.wcGroupId, wg.wcGroup") ,
	@NamedQuery(name = "WcGroup.checkWcGroup", 
							query = "SELECT Count(wg) FROM WcGroup wg WHERE wg.deleted = 0 AND wg.wcGroup = :wcGroup  ") 
})


@Entity
@Table(name = "cf_wc_group")
public class WcGroup implements Serializable {

	private static final long serialVersionUID = -6740122510099754225L;
	
	public static final String GET_WC_GROUP_LIST = "WcGroup.getWcGroupList";
	public static final String GET_WC_GROUP_COMBO_LIST = "WcGroup.getWcGroupComboList";
	public static final String CHECK_WC_GROUP = "WcGroup.checkWcGroup";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idwc_group")
	private Long wcGroupId;

	@Column(name = "wc_group")
	private String wcGroup;

	@Column(name = "description")
	private String description;

	@Column(name = "is_ot_premium")
	private Integer isOtPremium;

	@Column(name = "is_exclude_corp")
	private Integer isExcludeCorp;

	@Column(name = "exp_ratio")
	private Double expenseRatio;

	@Column(name = "exp_gl_acct")
	private String expenseGlAccount;

	@Column(name = "lia_gl_acct")
	private String liableGlAccount;

	@Column(name = "rev_gl_acct")
	private String revenueGlAccount;

	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount ;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	

	public Long getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Long wcGroupId) {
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
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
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
