package com.capspay.model.system;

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
 * 
 * @author svangara
 * 
 */

@NamedQueries({
  	@NamedQuery(name="HireLocation.getHireLocationComboList" , 
  	                      query="SELECT h FROM HireLocation h WHERE h.deleted = 0 ORDER BY h.hireLocationCode,h.hireLocationName")	                      
})

@Entity
@Table(name = "Su_Hire_Location")
public class HireLocation implements Serializable {

	private static final long serialVersionUID = -8113413928059938016L;

	public static final String GET_HIRE_LOCATION_COMBO_LIST = "HireLocation.getHireLocationComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Hire_Location_Id")
	private Integer hireLocationId;

	@Column(name = "Hire_Location_Code")
	private String hireLocationCode;

	@Column(name = "Hire_Location_Name")
	private String hireLocationName;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public String getHireLocationCode() {
		return hireLocationCode;
	}

	public void setHireLocationCode(String hireLocationCode) {
		this.hireLocationCode = hireLocationCode;
	}

	public String getHireLocationName() {
		return hireLocationName;
	}

	public void setHireLocationName(String hireLocationName) {
		this.hireLocationName = hireLocationName;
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