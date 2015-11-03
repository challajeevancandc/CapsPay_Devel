package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class UnionHolidayDto implements Serializable {

	private static final long serialVersionUID = -946006839395202468L;

	private Long unionHolidayId;
	private Long holidayDefinitionId;
	private Long contractId;
	private Long unionLocalId;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private Long updateUser;
	private String holidayCode;
	private String holidayName;
	private String userId;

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

	public String getHolidayCode() {
		return holidayCode;
	}

	public void setHolidayCode(String holidayCode) {
		this.holidayCode = holidayCode;
	}

	public String getHolidayName() {
		return holidayName;
	}

	public void setHolidayName(String holidayName) {
		this.holidayName = holidayName;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
