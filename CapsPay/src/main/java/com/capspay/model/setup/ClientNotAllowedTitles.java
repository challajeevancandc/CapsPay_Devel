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
@Table(name = "Cl_Client_Not_Allowed_Title")

public class ClientNotAllowedTitles implements Serializable {
	
	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Not_Allowed_Title_Id")
    private Integer clientNotAllowedTitleId;
   
	@Column(name= "client_Id")
	private Integer clientId;
	
	@Column(name ="Union_Contract_Id")
	private Integer clientUnionContractId;
	
	@Column(name ="Schedule_Id")
	private Integer clientScheduleId;
	
	@Column(name = "Schedule_Occupation_Id")
	private Integer clientScheduleOccupationId;
	
	@Column(name="Is_Not_Allowed_For_Corp")
    private Integer isNotAllowedForCorp;
  
    @Column(name ="Is_Deleted")
    private Integer deleted;
    
    @Column(name ="Created_By")
    private Integer createdUser;
    
    @Column(name = "Created_On")
    private Date createdOn;
    
    @Column(name ="Updated_By")
    private Integer updatedBy;
    
    @Column(name = "Updated_on")
    private Date updateTime;
    
    @Column(name = "Update_count")
    private Integer updateCount;
    
   
	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
	public Integer getClientUnionContractId() {
		return clientUnionContractId;
	}

	public void setClientUnionContractId(Integer clientUnionContractId) {
		this.clientUnionContractId = clientUnionContractId;
	}

	public Integer getClientScheduleId() {
		return clientScheduleId;
	}

	public void setClientScheduleId(Integer clientScheduleId) {
		this.clientScheduleId = clientScheduleId;
	}

	public Integer getClientScheduleOccupationId() {
		return clientScheduleOccupationId;
	}

	public void setClientScheduleOccupationId(Integer clientScheduleOccupationId) {
		this.clientScheduleOccupationId = clientScheduleOccupationId;
	}

	public Integer getIsNotAllowedForCorp() {
		return isNotAllowedForCorp;
	}

	public void setIsNotAllowedForCorp(Integer isNotAllowedForCorp) {
		this.isNotAllowedForCorp = isNotAllowedForCorp;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
	
	public Integer getCreatedUser() {
		return createdUser;
	}

	public void setCreatedUser(Integer createdUser) {
		this.createdUser = createdUser;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public Integer getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}

	public Date getUpdateTime() {
		return updateTime;
	}

	public void setUpdateTime(Date updateTime) {
		this.updateTime = updateTime;
	}


	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getClientNotAllowedTitleId() {
		return clientNotAllowedTitleId;
	}

	public void setClientNotAllowedTitleId(Integer clientNotAllowedTitleId) {
		this.clientNotAllowedTitleId = clientNotAllowedTitleId;
	}	
	
}
