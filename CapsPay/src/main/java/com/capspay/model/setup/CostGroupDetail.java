package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * @author jgosala
 * 
 */
@Entity
@Table(name = "Cc_Cost_Group_Detail")
public class CostGroupDetail implements Serializable {

	private static final long serialVersionUID = 69047939483754083L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Cost_Group_Detail_Id")
	private Integer costGroupDetailId;

	@Column(name = "Cost_Group_Id")
	private Integer costGroupId;

	@Column(name = "Cost_Code_Id")
	private Integer costCodeId;

	@Column(name = "Description")
	private String description;

	@Column(name = "Cat_Type_Id")
	private Integer categoryTypeId;

	@Column(name = "Is_Deleted")
	private int Deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;



	public Integer getCostGroupDetailId() {
		return costGroupDetailId;
	}

	public void setCostGroupDetailId(Integer costGroupDetailId) {
		this.costGroupDetailId = costGroupDetailId;
	}

	public Integer getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Integer costGroupId) {
		this.costGroupId = costGroupId;
	}

	public Integer getCostCodeId() {
		return costCodeId;
	}

	public void setCostCodeId(Integer costCodeId) {
		this.costCodeId = costCodeId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getCategoryTypeId() {
		return categoryTypeId;
	}

	public void setCategoryTypeId(Integer categoryTypeId) {
		this.categoryTypeId = categoryTypeId;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	
}
