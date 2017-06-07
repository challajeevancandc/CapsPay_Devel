package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Pr_Tax_Non_Symmetry_Employee_Type")
public class NonSymmetryTaxEmployeeType implements Serializable {

	private static final long serialVersionUID = 9008975011471560979L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Tax_Non_Symmetry_Employee_Type_Id")
	private Integer nonSymmetryTaxEmployeeTypeId;

	@Column(name = "Tax_Non_Symmetry_Id")
	private Integer nonSymmetryTaxId;

	@Column(name = "Employee_Type_Id")
	private Integer employeeTypeId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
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
