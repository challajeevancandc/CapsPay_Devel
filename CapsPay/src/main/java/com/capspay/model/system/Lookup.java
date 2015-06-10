package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "SU_LOOKUP")
public class Lookup implements Serializable {
	private static final long serialVersionUID = -6858006300379165373L;
	
	@Id
	@GeneratedValue(strategy  = GenerationType.IDENTITY)
	@Column(name = "idlookup")
	private	Long id;
	//private	Long lookupId;
	
	
	@Column(name = "lookup_name")
	private String	lookupName;
	
	@Column(name = "value")
	private String	value;
	
	@Column(name = "value_number")
	private Double 	valueNumber;
	
	@Column(name = "description")
	private String	description;
	
	@Column(name = "deleted")
	private Integer	deleted;
	
	@Column(name = "update_count")
	private Integer	updateCount;
	
	@Column(name = "update_datetime")
	private Date	updateDateTime;
	
	@Column(name = "update_user")
	private	Long	updateUser;
	
	
	/*public Long getLookupId() {
		return lookupId;
	}
	public void setLookupId(Long lookupId) {
		this.lookupId = lookupId;
	}*/
	public Long getId() {
		return id;
	}
	public void setId(Long id) {
		this.id = id;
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
		this.deleted = deleted;
	}
	public Integer getUpdateCount() {
		return updateCount;
	}
	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}
	public Date getUpdateDateTime() {
		return updateDateTime;
	}
	public void setUpdateDateTime(Date updateDateTime) {
		this.updateDateTime = updateDateTime;
	}
	public Long getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
}
