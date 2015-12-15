package com.capspay.model.common;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * model for EmployeeType
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "Aa_Employee_Type")
public class EmployeeType implements Serializable {

	private static final long serialVersionUID = -3732182883868934867L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Employee_Type_Id")
	private Integer employeeTypeId;
	
	@Column(name = "Employee_Type")
	private String employeeType;
	
	@Column(name = "Description")
	private String employeeTypeDescription;
	
	@Column(name = "Is_Exempt_Fwt")
	private Integer exemptFwt;
	
	@Column(name = "Is_Exempt_Swt")
	private Integer exemptSwt;
	
	@Column(name = "Is_Exempt_Lwt")
	private Integer exemptLwt;
	
	@Column(name = "Is_Exempt_Fica")
	private Integer exemptFica;
	
	@Column(name = "Is_Exempt_Medi")
	private Integer exemptMedi;
	
	@Column(name = "Is_Exempt_Futa")
	private Integer exemptFuta;
	
	@Column(name = "Is_Exempt_Suta")
	private Integer exemptSuta;
	
	@Column(name = "Is_Exempt_Sdi")
	private Integer exemptSdi;
	
	@Column(name = "Is_Symmetry_Nra")
	private Integer symmetryNra;
	
	@Column(name = "Is_Allow_Fed_W4_Override")
	private Integer allowFedW4Override;
	
	@Column(name = "Display_Order")
	private Integer displayOrder;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public String getEmployeeTypeDescription() {
		return employeeTypeDescription;
	}

	public void setEmployeeTypeDescription(String employeeTypeDescription) {
		this.employeeTypeDescription = employeeTypeDescription;
	}

	public Integer getExemptFwt() {
		return exemptFwt;
	}

	public void setExemptFwt(Integer exemptFwt) {
		this.exemptFwt = exemptFwt;
	}

	public Integer getExemptSwt() {
		return exemptSwt;
	}

	public void setExemptSwt(Integer exemptSwt) {
		this.exemptSwt = exemptSwt;
	}

	public Integer getExemptLwt() {
		return exemptLwt;
	}

	public void setExemptLwt(Integer exemptLwt) {
		this.exemptLwt = exemptLwt;
	}

	public Integer getExemptFica() {
		return exemptFica;
	}

	public void setExemptFica(Integer exemptFica) {
		this.exemptFica = exemptFica;
	}

	public Integer getExemptMedi() {
		return exemptMedi;
	}

	public void setExemptMedi(Integer exemptMedi) {
		this.exemptMedi = exemptMedi;
	}

	public Integer getExemptFuta() {
		return exemptFuta;
	}

	public void setExemptFuta(Integer exemptFuta) {
		this.exemptFuta = exemptFuta;
	}

	public Integer getExemptSuta() {
		return exemptSuta;
	}

	public void setExemptSuta(Integer exemptSuta) {
		this.exemptSuta = exemptSuta;
	}

	public Integer getExemptSdi() {
		return exemptSdi;
	}

	public void setExemptSdi(Integer exemptSdi) {
		this.exemptSdi = exemptSdi;
	}

	public Integer getSymmetryNra() {
		return symmetryNra;
	}

	public void setSymmetryNra(Integer symmetryNra) {
		this.symmetryNra = symmetryNra;
	}

	public Integer getAllowFedW4Override() {
		return allowFedW4Override;
	}

	public void setAllowFedW4Override(Integer allowFedW4Override) {
		this.allowFedW4Override = allowFedW4Override;
	}

	public Integer getDisplayOrder() {
		return displayOrder;
	}

	public void setDisplayOrder(Integer displayOrder) {
		this.displayOrder = displayOrder;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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
