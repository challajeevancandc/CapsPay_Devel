package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToOne;
import javax.persistence.Table;


@NamedQueries({
	@NamedQuery(name = "ContractUnion.getContractUnionList", 
				            query = "SELECT c FROM ContractUnion c WHERE c.deleted = 0 AND c.contractId = :contractId  ORDER BY c.unionLocalId")
		
})

@Entity
@Table(name = "Hg_Union_Contract")
public class ContractUnion implements Serializable {

	private static final long serialVersionUID = -3374875618531030350L;

	public static final String GET_CONTRACT_UNION_LIST = "ContractUnion.getContractUnionList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;

	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Union_Local_Id")
	private Integer unionLocalId;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Union_Local_Id", insertable = false, updatable = false)
	Union union;

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public Union getUnion() {
		return union;
	}

	public void setUnion(Union union) {
		this.union = union;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;

	}

}
