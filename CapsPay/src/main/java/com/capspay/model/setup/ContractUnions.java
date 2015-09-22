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


@NamedQueries({
	@NamedQuery(name = "ContractUnions.getContractUnionList", 
				            query = "SELECT c FROM ContractUnions c WHERE c.deleted = 0 AND c.contractId =:contractId ")
		
})

@Entity
@Table(name = "hg_union_contract")
public class ContractUnions implements Serializable {

	private static final long serialVersionUID = -3374875618531030350L;
	
	public static final String GET_CONTRACT_UNION_LIST = "ContractUnions.getContractUnionList";
	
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
	
	@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name="idUnionLocal")
	List<Union> unionList;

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

	public List<Union> getUnionList() {
		return unionList;
	}

	public void setUnionList(List<Union> unionList) {
		this.unionList = unionList;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		if(contractUnionId == null){
			this.contractUnionId = 0L;
		}else{
			this.contractUnionId = contractUnionId;
		}
		
	}
	
	

}
