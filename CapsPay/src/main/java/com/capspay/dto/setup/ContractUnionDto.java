package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class ContractUnionDto implements Serializable {

	private static final long serialVersionUID = 5041094747182662680L;
	
	private Long contractUnionId;
	private Long contractId;
	private Long unionLocalId;
	private int deleted = 0;
	private int updateCount = 0;
	private Date updateDatetime;
	private long updateUser;
	
	List<UnionDto> unionList;
	
	public Long getContractUnionId() {
		return contractUnionId;
	}
	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}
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
	public List<UnionDto> getUnionList() {
		return unionList;
	}
	public void setUnionList(List<UnionDto> unionList) {
		this.unionList = unionList;
	}

}
