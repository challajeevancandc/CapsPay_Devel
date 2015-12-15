package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class MpRuleDto implements Serializable {

	private static final long serialVersionUID = -8795856347823799253L;

	private Integer mpRuleId;
	private Integer mpRuleNum;
	private String mpName;
	private String description;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	
	private MpRuleHeaderDto mpRuleHeaderDto;

	public Integer getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Integer mpRuleId) {
		this.mpRuleId = mpRuleId;
	}

	public Integer getMpRuleNum() {
		return mpRuleNum;
	}

	public void setMpRuleNum(Integer mpRuleNum) {
		this.mpRuleNum = mpRuleNum;
	}

	public String getMpName() {
		return mpName;
	}

	public void setMpName(String mpName) {
		this.mpName = mpName;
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

	public MpRuleHeaderDto getMpRuleHeaderDto() {
		return mpRuleHeaderDto;
	}

	public void setMpRuleHeaderDto(MpRuleHeaderDto mpRuleHeaderDto) {
		this.mpRuleHeaderDto = mpRuleHeaderDto;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
