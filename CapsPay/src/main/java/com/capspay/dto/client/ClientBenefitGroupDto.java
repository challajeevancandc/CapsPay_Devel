package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import com.capspay.dto.setup.BenefitGroupDto;


public class ClientBenefitGroupDto implements Serializable{

	private static final long serialVersionUID = 3070238321235359716L;
	private Long clientBenefitGroupId;
	private Long clientId;
	private Long benefitGroupId;
	private String benefitGroup;
	private String benefitGrpId;
	private String description;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime;
	private Long updateUser;
	
	private List<BenefitGroupDto> benefitGroupList;
	
	public Long getClientBenefitGroupId() {
		return clientBenefitGroupId;
	}
	public void setClientBenefitGroupId(Long clientBenefitGroupId) {
		this.clientBenefitGroupId = clientBenefitGroupId;
	}
	public List<BenefitGroupDto> getBenefitGroupList() {
		return benefitGroupList;
	}
	public void setBenefitGroupList(List<BenefitGroupDto> benefitGroupList) {
		this.benefitGroupList = benefitGroupList;
	}
	public Long getClientId() {
		return clientId;
	}
	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}
	public Long getBenefitGroupId() {
		return benefitGroupId;
	}
	public void setBenefitGroupId(Long benefitGroupId) {
		this.benefitGroupId = benefitGroupId;
	}
	public String getBenefitGrpId() {
		return benefitGrpId;
	}
	public void setBenefitGrpId(String benefitGrpId) {
		this.benefitGrpId = benefitGrpId;
	}
	public String getBenefitGroup() {
		return benefitGroup;
	}
	public void setBenefitGroup(String benefitGroup) {
		this.benefitGroup = benefitGroup;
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
	public Date getCreateDatetime() {
		return createDatetime;
	}
	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	
	

}
