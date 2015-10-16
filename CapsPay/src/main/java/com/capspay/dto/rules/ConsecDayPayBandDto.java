package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

/**
 * @author apuppala
 *
 */
public class ConsecDayPayBandDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private Long consecutiveDayPayBandId;
	private String payBandName;
	private String description;
	private Integer isActive;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private Long updateUser;
	private List<ConsecDayPayBandDetailDto> consecDayPayBandDetailList;
	
	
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
	public Long getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	public List<ConsecDayPayBandDetailDto> getConsecDayPayBandDetailList() {
		return consecDayPayBandDetailList;
	}
	public void setConsecDayPayBandDetailList(List<ConsecDayPayBandDetailDto> consecDayPayBandDetailList) {
		this.consecDayPayBandDetailList = consecDayPayBandDetailList;
	}
	

}
