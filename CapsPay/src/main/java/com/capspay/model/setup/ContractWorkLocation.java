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
@Table(name = "hg_contract_work_location")
public class ContractWorkLocation implements Serializable {

	
	private static final long serialVersionUID = 6669989610937487808L;

	@Id
	@GeneratedValue(strategy=GenerationType.IDENTITY)
	@Column(name = "IDCONTRACT_WORK_LOCATION")
	private Long id;
	
	@Column(name = "LOC_CODE")
	private String locCode;
	
	@Column(name = "LOC_NAME")
	private String locName;
	
	@Column(name = "IDLOCATION")
	private Integer idLocation;
	
	@Column(name = "IDCONTRACT")
	private Integer idContract ;
	
	@Column(name = "DELETED")
	private Integer deleted = 0;
	
	@Column(name = "UPDATE_COUNT")
	private Integer updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDateTime = new Date();
	
	@Column(name = "UPDATE_USER")
	private Long updateUser ;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getLocCode() {
		return locCode;
	}

	public void setLocCode(String locCode) {
		this.locCode = locCode;
	}

	public String getLocName() {
		return locName;
	}

	public void setLocName(String locName) {
		this.locName = locName;
	}

	public Integer getIdLocation() {
		return idLocation;
	}

	public void setIdLocation(Integer idLocation) {
		this.idLocation = idLocation;
	}

	public Integer getIdContract() {
		return idContract;
	}

	public void setIdContract(Integer idContract) {
		this.idContract = idContract;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		if(deleted == null){
			this.deleted = 0;
		}
		else{
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if(updateCount == null){
			this.updateCount = 0;
		}
		else{
			this.updateCount = updateCount+1;
		}
	}

	public Date getUpdateDateTime() {
		return updateDateTime;
	}

	public void setUpdateDateTime(Date updateDateTime) {
		if(updateDateTime  == null){
			this.updateDateTime = new Date();
		}
		else{
			this.updateDateTime = updateDateTime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
}
