package com.capspay.model.setup;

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
 * model for set up Cost Group
 * 
 * @author apuppala
 * 
 */
@NamedQueries({
	@NamedQuery(name = "CostGroup.getCostGroupListByEor",
			query = "SELECT c FROM CostGroup c WHERE c.deleted = 0 AND c.eorId = :eorId ORDER BY c.costGroup, c.description, c.accountType "),
	@NamedQuery(name = "CostGroup.getCostGroupComboListByEor",
			query = "SELECT c.costGroupId,c.costGroup FROM CostGroup c WHERE c.deleted = 0 AND c.eorId = :eorId ORDER BY c.costGroup ") 
})


@Entity
@Table(name = "cc_cost_group")
public class CostGroup implements Serializable {

	private static final long serialVersionUID = 271664276512419297L;
	
	public static final String GET_COST_GROUP_LIST_BY_EOR = "CostGroup.getCostGroupListByEor";
	public static final String GET_COST_GROUP_COMBO_LIST_BY_EOR = "CostGroup.getCostGroupComboListByEor";
	
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idcost_group")
	private Long costGroupId;

	@Column(name = "idEor")
	private Long eorId;

	@Column(name = "cost_group")
	private String costGroup;

	@Column(name = "description")
	private String description;

	@Column(name = "acct_type")
	private String accountType;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name="idcost_group")
	List<CostGroupDetail> costGroupDetails;

	public Long getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Long costGroupId) {
		if(costGroupId==null){
			this.costGroupId=0L;	
		}
		else{
		this.costGroupId = costGroupId;
		}
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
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

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

	public List<CostGroupDetail> getCostGroupDetails() {
		return costGroupDetails;
	}

	public void setCostGroupDetails(List<CostGroupDetail> costGroupDetails) {
		this.costGroupDetails = costGroupDetails;
	}

}
