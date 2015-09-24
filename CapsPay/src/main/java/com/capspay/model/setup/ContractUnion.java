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
@Table(name = "hg_union_contract")
public class ContractUnion implements Serializable {

	private static final long serialVersionUID = -3374875618531030350L;
	
	public static final String GET_CONTRACT_UNION_LIST = "ContractUnion.getContractUnionList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name ="idUnionContract")
	private Long contractUnionId;
	
	@Column(name ="idContract")
	private Long contractId;
	
	@Column(name ="idUnionLocal")
	private Long unionLocalId;
	
	@Column(name ="Deleted")
	private int deleted = 0;
	
	@Column(name ="update_count")
	private int updateCount = 0;
	
	@Column(name ="update_datetime")
	private Date updateDatetime;
	
	@Column(name ="update_user")
	private long updateUser;
	
	//@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name="idUnionLocal",insertable = false,updatable = false)
	Union union;
	//List<Union> unionList;

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Long getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Long unionLocalId) {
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

	public long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(long updateUser) {
		this.updateUser = updateUser;
	}
	
	public Union getUnion() {
		return union;
	}

	public void setUnion(Union union) {
		this.union = union;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
		
	}
	
	

}
