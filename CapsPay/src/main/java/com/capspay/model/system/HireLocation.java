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
@Table(name = "su_union_jurisdiction")
public class HireLocation implements Serializable {
	
	/**
	 * 
	 */
	private static final long serialVersionUID = -8113413928059938016L;

	//private static final long serialVersionUID = -3989565038785753152L;

	@Id
	@GeneratedValue(strategy  = GenerationType.IDENTITY)
	@Column(name = "idUnion_jurisdiction")
	private	Long id;
	
	@Column(name = "uj_code")
	private String	hireLocationCode;
	
	@Column(name = "uj_name")
	private String	hireLocationName;
	
	@Column(name = "deleted")
	private Integer	deleted;
	
	@Column(name = "update_count")
	private Integer	updateCount;
	
	@Column(name = "update_datetime")
	private Date	updateDateTime;
	
	@Column(name = "update_user")
	private	Long	updateUser;
	
	public Long getId() {
		return id;
	}
	public void setId(Long id) {
		this.id = id;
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