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
 * model for set up Cost Group
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "CostGroup.getCostGroupList", query = "SELECT costGrp FROM CostGroup costGrp WHERE costGrp.deleted = 0  "),
	@NamedQuery(name = "CostGroup.getCostGroupComboList", query = "SELECT id,costGroup FROM CostGroup costGrp WHERE costGrp.deleted = 0 AND ideor = 1 ORDER BY costGroup ") })
@Entity
@Table(name = "cc_cost_group")
public class CostGroup implements Serializable {

	private static final long serialVersionUID = 271664276512419297L;
	public static final String GET_COST_GROUP_LIST = "CostGroup.getCostGroupList";
	public static final String GET_COST_GROUP_COMBO_LIST = "CostGroup.getCostGroupComboList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idcost_group")
	private Long id;

	@Column(name = "idEor")
	private Long ideor;

	@Column(name = "cost_group")
	private String costGroup;

	@Column(name = "description")
	private String description;

	@Column(name = "acct_type")
	private String acctType;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public Long getIdeor() {
		return ideor;
	}

	public void setIdeor(Long ideor) {
		this.ideor = ideor;
	}

	public String getCostGroup() {
		return costGroup;
	}

	public void setCostGroup(String costGroup) {
		this.costGroup = costGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getAcctType() {
		return acctType;
	}

	public void setAcctType(String acctType) {
		this.acctType = acctType;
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
