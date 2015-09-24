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
@Table(name = "pr_deduction_class")
public class DeductionClass implements Serializable {

	private static final long serialVersionUID = 1997858561097915631L;
	
	public static String GET_DEDUCTION_CLASS_COMBO_LIST = "DeductionClass.getDeductionClassComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "iddeduction_class")
	private Long deductionClassId;

	@Column(name = "symmetry_tax_id")
	private Long symmetryTaxId;

	@Column(name = "description")
	private String description;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getDeductionClassId() {
		return deductionClassId;
	}

	public void setDeductionClassId(Long deductionClassId) {
		this.deductionClassId = deductionClassId;
	}

	public Long getSymmetryTaxId() {
		return symmetryTaxId;
	}

	public void setSymmetryTaxId(Long symmetryTaxId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
