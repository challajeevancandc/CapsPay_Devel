package com.capspay.model.rules;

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
 * model for rules - ConsecDayPayBand
 * 
 * @author svangara
 * 
 */
@NamedQueries({
  	@NamedQuery(name="ConsecDayPayBand.getConsecDayPayBandComboListByRules" , 
  	                      query="SELECT cpb FROM ConsecDayPayBand cpb WHERE cpb.deleted = 0 ORDER BY consecutiveDayPayBandId, payBandName, description ")
})

@Entity
@Table(name = "Hg_Consec_Day_Pay_Band")
public class ConsecDayPayBand implements Serializable {

	private static final long serialVersionUID = 455605796696167995L;

	public static final String GET_CONSEC_DAY_PAY_BAND_COMBO_LIST_BY_RULES = "ConsecDayPayBand.getConsecDayPayBandComboListByRules";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Consec_Day_Pay_Band_Id")
	private Integer consecutiveDayPayBandId;

	@Column(name = "Pay_Band_Name")
	private String payBandName;

	@Column(name = "Description")
	private String description;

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

	public Integer getConsecutiveDayPayBandId() {
		return consecutiveDayPayBandId;
	}

	public void setConsecutiveDayPayBandId(Integer consecutiveDayPayBandId) {
		this.consecutiveDayPayBandId = consecutiveDayPayBandId;
	}

	public String getPayBandName() {
		return payBandName;
	}

	public void setPayBandName(String payBandName) {
		this.payBandName = payBandName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

}
