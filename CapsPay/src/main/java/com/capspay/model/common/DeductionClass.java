package com.capspay.model.common;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * model for DeductionClass
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="DeductionClass.getDeductionClassComboList" , 
	                      query="SELECT d FROM DeductionClass d WHERE d.deleted = 0 ORDER BY d.description, d.symmetryTaxId, d.deductionClassId ")
})

@Entity
@Table(name = "Pr_Deduction_Class")
public class DeductionClass implements Serializable {

	private static final long serialVersionUID = 1997858561097915631L;
	
	public static String GET_DEDUCTION_CLASS_COMBO_LIST = "DeductionClass.getDeductionClassComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Deduction_Class_Id")
	private Integer deductionClassId;

	@Column(name = "Symmetry_Tax_Id")
	private Integer symmetryTaxId;

	@Column(name = "Description")
	private String description;
	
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

	public Integer getDeductionClassId() {
		return deductionClassId;
	}

	public void setDeductionClassId(Integer deductionClassId) {
		this.deductionClassId = deductionClassId;
	}

	public Integer getSymmetryTaxId() {
		return symmetryTaxId;
	}

	public void setSymmetryTaxId(Integer symmetryTaxId) {
		this.symmetryTaxId = symmetryTaxId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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
