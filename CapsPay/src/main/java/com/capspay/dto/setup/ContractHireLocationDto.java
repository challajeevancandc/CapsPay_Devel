package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class ContractHireLocationDto implements Serializable {

	private static final long serialVersionUID = -5089227871412995005L;

	private Long id;
	private String locCode;
	private String locName;
	private Integer idunionJurisdiction;
	private Integer idcontract;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getLocCode() {
		return locCode;
	}

	public void setLocCode(String locCode) {
		this.locCode = locCode;
	}

	public String getLocName() {
		return locName;
	}

	public void setLocName(String locName) {
		this.locName = locName;
	}

	public Integer getIdunionJurisdiction() {
		return idunionJurisdiction;
	}

	public void setIdunionJurisdiction(Integer idunionJurisdiction) {
		this.idunionJurisdiction = idunionJurisdiction;
	}

	public Integer getIdcontract() {
		return idcontract;
	}

	public void setIdcontract(Integer idcontract) {
		this.idcontract = idcontract;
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
