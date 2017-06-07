package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class NonSymmetryTaxEmployeeTypeDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer nonSymmetryTaxEmployeeTypeId;
	private Integer nonSymmetryTaxId;
	private Integer employeeTypeId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime = new Date();
	private Integer updateUser;

	public Integer getNonSymmetryTaxEmployeeTypeId() {
		return nonSymmetryTaxEmployeeTypeId;
	}

	public void setNonSymmetryTaxEmployeeTypeId(Integer nonSymmetryTaxEmployeeTypeId) {
		this.nonSymmetryTaxEmployeeTypeId = nonSymmetryTaxEmployeeTypeId;
	}

	public Integer getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Integer nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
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
