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
@Table(name = "Cc_Cost_Group_Overhead")
public class CostGroupOverHead implements Serializable {

	private static final long serialVersionUID = -5628593348247979102L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Cost_Overhead_Id")
	private Integer costGroupOverheadTypeId;

	@Column(name = "Cost_Group_Id")
	private Integer costGroupId;

	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "Cat_Type_Id")
	private Integer categoryTypeId;

	@Column(name = "Overhead_Type_Id")
	private Integer overheadTypeId;

	@Column(name = "Tk1_Val")
	private String tk1Value;

	@Column(name = "Tk2_Val")
	private String tk2Value;

	@Column(name = "Tk3_Val")
	private String tk3Value;

	@Column(name = "Tk4_Val")
	private String tk4Value;

	@Column(name = "Tk5_Val")
	private String tk5Value;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getCostGroupOverheadTypeId() {
		return costGroupOverheadTypeId;
	}

	public void setCostGroupOverheadTypeId(Integer costGroupOverheadTypeId) {
		this.costGroupOverheadTypeId = costGroupOverheadTypeId;
	}

	public Integer getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Integer costGroupId) {
		this.costGroupId = costGroupId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getCategoryTypeId() {
		return categoryTypeId;
	}

	public void setCategoryTypeId(Integer categoryTypeId) {
		this.categoryTypeId = categoryTypeId;
	}

	public Integer getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Integer overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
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
