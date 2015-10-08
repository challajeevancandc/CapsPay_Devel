package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.OneToOne;
import javax.persistence.Table;

/**
 * @author jgosala
 *
 */
@Entity
@Table(name = "cc_cost_group_detail")
public class CostGroupDetail implements Serializable {
	
	/**
	 * 
	 */
	private static final long serialVersionUID = 69047939483754083L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idcost_group_detail")
	private Long costGroupDetailId;
	
	@Column(name = "idcost_group")
	private Long costGroupId;
	
	@Column(name = "idcost_code")
	private Long costCodeId;
	
	@Column(name = "description")
	private String description;
	
	@Column(name = "idCat_type")
	private Long catTypeId;
	
	@Column(name = "zz_ccostgrp")
	private String costGrp;
	
	@Column(name = "zz_ccostcode")
	private String costCode;
	
	@Column(name = "zz_ccattype")
	private String catType;
	
	@Column(name = "Deleted")
	private int Deleted;
	
	@Column(name = "update_count")
	private int updateCount;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idcost_code", updatable = false, insertable = false)
	CostCode costCodeObj;
	
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "idCat_type", updatable = false, insertable = false)
	CategoryType catTypeObj;

	public Long getCostGroupDetailId() {
		return costGroupDetailId;
	}

	public void setCostGroupDetailId(Long costGroupDetailId) {
		this.costGroupDetailId = costGroupDetailId;
	}

	public Long getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Long costGroupId) {
		this.costGroupId = costGroupId;
	}

	public Long getCostCodeId() {
		return costCodeId;
	}

	public void setCostCodeId(Long costCodeId) {
		this.costCodeId = costCodeId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Long getCatTypeId() {
		return catTypeId;
	}

	public void setCatTypeId(Long catTypeId) {
		this.catTypeId = catTypeId;
	}

	public String getCostGrp() {
		return costGrp;
	}

	public void setCostGrp(String costGrp) {
		this.costGrp = costGrp;
	}

	public String getCostCode() {
		return costCode;
	}

	public void setCostCode(String costCode) {
		this.costCode = costCode;
	}

	public String getCatType() {
		return catType;
	}

	public void setCatType(String catType) {
		this.catType = catType;
	}

	public int getDeleted() {
		return Deleted;
	}

	public void setDeleted(int deleted) {
		Deleted = deleted;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public CostCode getCostCodeObj() {
		return costCodeObj;
	}

	public void setCostCodeObj(CostCode costCodeObj) {
		this.costCodeObj = costCodeObj;
	}

	public CategoryType getCatTypeObj() {
		return catTypeObj;
	}

	public void setCatTypeObj(CategoryType catTypeObj) {
		this.catTypeObj = catTypeObj;
	}
	
}
