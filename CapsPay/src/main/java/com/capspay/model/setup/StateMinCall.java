package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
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

import com.capspay.model.system.Location;


/**
 * 
 * @author varun.malempati
 * 
 */

@Entity
@Table(name = "Hg_State_Min_Call")
public class StateMinCall implements Serializable {

	private static final long serialVersionUID = 1895165035307143804L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "State_Min_Call_Id")
	private Integer stateMinCallId;
	
	@Column(name = "Union_Local_Id")
	private Integer unionLocalId;
	
	@Column(name = "State_Code")
	private String stateCode;
	
	@Column(name = "Location_Id")
	private Integer locationId;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;
	
	@Column(name = "Min_Call", precision = 9, scale = 2) 
	private BigDecimal minCall;
	
	@Column(name = "Is_Active")
	private Integer isActive;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Location_Id", updatable = false, insertable = false, nullable = true)
	Location locationObj;

	public Integer getStateMinCallId() {
		return stateMinCallId;
	}

	public void setStateMinCallId(Integer stateMinCallId) {
		this.stateMinCallId = stateMinCallId;
	}
	
	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getStateCode() {
		return stateCode;
	}

	public void setStateCode(String stateCode) {
		this.stateCode = stateCode;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getMinCall() {
		return minCall;
	}

	public void setMinCall(BigDecimal minCall) {
		this.minCall = minCall;
	}
	
	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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

	public Location getLocationObj() {
		return locationObj;
	}

	public void setLocationObj(Location locationObj) {
		this.locationObj = locationObj;
	}
	

}
