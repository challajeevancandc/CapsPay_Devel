package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import javax.persistence.CascadeType;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToMany;
import javax.persistence.Table;

/**
 * model for rules - ConsecDayPayBand
 * 
 * @author svangara
 * 
 */
@NamedQueries({
  	@NamedQuery(name="ConsecDayPayBand.getConsecDayPayBandComboListByRules" , 
  	                      query="SELECT cpb FROM ConsecDayPayBand cpb WHERE cpb.deleted = 0 ORDER BY consecutiveDayPayBandId, payBandName, description "),
  	@NamedQuery(name="ConsecDayPayBand.getConsecDayPayBandList" , 
	                      query="SELECT cpb FROM ConsecDayPayBand cpb WHERE cpb.deleted = 0 ORDER BY payBandName")
})


@Entity
@Table(name = "hg_consec_day_pay_band")
public class ConsecDayPayBand implements Serializable {

	private static final long serialVersionUID = 455605796696167995L;

	public static final String GET_CONSEC_DAY_PAY_BAND_COMBO_LIST_BY_RULES = "ConsecDayPayBand.getConsecDayPayBandComboListByRules";
	
	public static final String GET_CONSEC_DAY_PAY_BAND_LIST = "ConsecDayPayBand.getConsecDayPayBandList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idconsec_day_pay_band")
	private Long consecutiveDayPayBandId;
	
	@Column(name = "pay_band_name")
	private String payBandName;
	
	@Column(name = "description")
	private String description;
	
	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToMany(orphanRemoval = true, fetch = FetchType.LAZY, cascade =  CascadeType.PERSIST)
	@JoinColumn(name="consecutiveDayPayBandId")
	List<ConsecDayPayBandDetail> consecDayPayBandDetailList;

	public Long getConsecutiveDayPayBandId() {
		return consecutiveDayPayBandId;
	}

	public void setConsecutiveDayPayBandId(Long consecutiveDayPayBandId) {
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
			this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public List<ConsecDayPayBandDetail> getConsecDayPayBandDetailList() {
		return consecDayPayBandDetailList;
	}

	public void setConsecDayPayBandDetailList(List<ConsecDayPayBandDetail> consecDayPayBandDetailList) {
		this.consecDayPayBandDetailList = consecDayPayBandDetailList;
	}

}
