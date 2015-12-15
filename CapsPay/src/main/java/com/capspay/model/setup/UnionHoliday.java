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
	private Integer unionHolidayId;

	@Column(name = "Holiday_Def_Id")
	private Integer holidayDefinitionId;

	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Union_Local_Id")
	private Integer unionLocalId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getUnionHolidayId() {
		return unionHolidayId;
	}

	public void setUnionHolidayId(Integer unionHolidayId) {
		this.unionHolidayId = unionHolidayId;
	}

	public Integer getHolidayDefinitionId() {
		return holidayDefinitionId;
	}

	public void setHolidayDefinitionId(Integer holidayDefinitionId) {
		this.holidayDefinitionId = holidayDefinitionId;
	}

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
