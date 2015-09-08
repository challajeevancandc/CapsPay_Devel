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
 * model for System Hire Location
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="HireLocation.getAllHireLocationsDetails" , 
	                      query="SELECT h FROM HireLocation h WHERE h.deleted = 0"),
  	@NamedQuery(name="HireLocation.getHireLocationComboList" , 
  	                      query="SELECT h.hireLocationId,h.hireLocationCode,h.hireLocationName"
  	                      		+ " FROM HireLocation h WHERE h.deleted = 0 ORDER BY h.hireLocationCode,h.hireLocationName")	                      
})

@Entity
@Table(name = "su_union_jurisdiction")
public class HireLocation implements Serializable {

	private static final long serialVersionUID = -8113413928059938016L;
	
	public static final String GET_HIRE_LOCATION_DETAILS_LIST = "HireLocation.getAllHireLocationsDetails";
	public static final String GET_HIRE_LOCATION_COMBO_LIST = "HireLocation.getHireLocationComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idUnion_jurisdiction")
	private Long hireLocationId;

	@Column(name = "uj_code")
	private String hireLocationCode;

	@Column(name = "uj_name")
	private String hireLocationName;

	@Column(name = "deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;


	public Long getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Long hireLocationId) {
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		if (updateDatetime == null) {
			this.updateDatetime = new Date();
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
}