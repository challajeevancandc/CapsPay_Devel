package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Ax_Union_Holiday")
public class UnionHoliday implements Serializable {

	private static final long serialVersionUID = -6733686621771016983L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Union_Holiday_Id")
	private Long unionHolidayId;
	
	@Column(name = "Holiday_Def_Id")
	private Long holidayDefinitionId;
	
	@Column(name = "Contract_Id")
	private Long contractId;
	
	@Column(name = "Union_Local_Id")
	private Long unionLocalId;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "update_count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Long updateUser;

	
	public Long getUnionHolidayId() {
		return unionHolidayId;
	}

	public void setUnionHolidayId(Long unionHolidayId) {
		this.unionHolidayId = unionHolidayId;
	}

	public Long getHolidayDefinitionId() {
		return holidayDefinitionId;
	}

	public void setHolidayDefinitionId(Long holidayDefinitionId) {
		this.holidayDefinitionId = holidayDefinitionId;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
