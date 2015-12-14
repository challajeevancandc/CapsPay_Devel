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
	private Long nonSymmetryTaxLocationId;
	
	@Column(name = "Tax_Non_Symmetry_Id")
	private Long nonSymmetryTaxId;
	
	@Column(name = "Location_Id")
	private Long locationId;
	
	@Column(name = "Location_Level")
	private int locationLevel;
	
	@Column(name = "Deleted")
	private int deleted;
	
	@Column(name = "Update_Count")
	private int updateCount;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@Column(name = "update_user")
	private Integer updateUser;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Tax_Non_Symmetry_Id", updatable = false, insertable = false)
	NonSymmetryTax nonSymmetryTaxObj;

	public Long getNonSymmetryTaxLocationId() {
		return nonSymmetryTaxLocationId;
	}

	public void setNonSymmetryTaxLocationId(Long nonSymmetryTaxLocationId) {
		this.nonSymmetryTaxLocationId = nonSymmetryTaxLocationId;
	}

	public Long getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Long nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Long getLocationId() {
		return locationId;
	}

	public void setLocationId(Long locationId) {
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
