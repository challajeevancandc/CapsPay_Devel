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
 * model for System Lookup Table
 * 
 * @author svangara
 * 
 */


@NamedQueries({
	@NamedQuery(name="Lookup.getLookupList" , 
	                      query="SELECT l FROM Lookup l WHERE l.deleted = 0 "),
  	@NamedQuery(name="Lookup.getLookupComboListByLookupName" , 
  	                      query="SELECT l FROM Lookup l WHERE l.deleted = 0 AND l.lookupName = :lookupName ORDER BY l.lookupName, l.value ")	                      
})

@Entity
@Table(name = "SU_LOOKUP")
public class Lookup implements Serializable {
	private static final long serialVersionUID = -6858006300379165373L;
	
	public static final String GET_LOOK_UP_LIST = "Lookup.getLookupList";
	public static final String GET_LOOK_UP_COMBO_LIST_BY_LOOKUPNAME = "Lookup.getLookupComboListByLookupName";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idlookup")
	private Long lookupId;

	@Column(name = "lookup_name")
	private String lookupName;

	@Column(name = "value")
	private String value;

	@Column(name = "value_number")
	private Double valueNumber;

	@Column(name = "description")
	private String description;

	@Column(name = "deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getLookupId() {
		return lookupId;
	}

	public void setLookupId(Long lookupId) {
		if (lookupId == null) {
			this.lookupId = 0L;
		} else {
			this.lookupId = lookupId;
		}
	}

	public String getLookupName() {
		return lookupName;
	}

	public void setLookupName(String lookupName) {
		this.lookupName = lookupName;
	}

	public String getValue() {
		return value;
	}

	public void setValue(String value) {
		this.value = value;
	}

	public Double getValueNumber() {
		return valueNumber;
	}

	public void setValueNumber(Double valueNumber) {
		this.valueNumber = valueNumber;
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
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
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
