package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.OneToOne;
import javax.persistence.Table;

@Entity
@Table(name ="Pr_Tax_Non_Symmetry_Location")
public class NonSymmetryTaxLocation implements Serializable {

	private static final long serialVersionUID = -601905396964889723L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Tax_Non_Symmetry_Location_Id")
	private Integer nonSymmetryTaxLocationId;
	
	@Column(name = "Tax_Non_Symmetry_Id")
	private Integer nonSymmetryTaxId;
	
	@Column(name = "Location_Id")
	private Integer locationId;
	
	@Column(name = "Location_Level")
	private int locationLevel;
	
	@Column(name = "Is_Deleted")
	private int deleted;
	
	@Column(name = "Update_Count")
	private int updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Tax_Non_Symmetry_Id", updatable = false, insertable = false)
	NonSymmetryTax nonSymmetryTaxObj;

	public Integer getNonSymmetryTaxLocationId() {
		return nonSymmetryTaxLocationId;
	}

	public void setNonSymmetryTaxLocationId(Integer nonSymmetryTaxLocationId) {
		this.nonSymmetryTaxLocationId = nonSymmetryTaxLocationId;
	}

	public Integer getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Integer nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public int getLocationLevel() {
		return locationLevel;
	}

	public void setLocationLevel(int locationLevel) {
		this.locationLevel = locationLevel;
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
