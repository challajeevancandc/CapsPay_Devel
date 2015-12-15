package com.capspay.model.client;

import java.io.Serializable;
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

import com.capspay.model.setup.BenefitGroup;


/**
 * model for client - Client Benefit Group
 * 
 * @author pdevi
 * 
 */


@Entity
@Table(name = "Cl_Client_Benefit_Grp")
public class ClientBenefitGroup implements Serializable {

	private static final long serialVersionUID = -7473025154729741409L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Benefit_Grp_Id")
	private Integer clientBenefitGroupId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Benefit_Group_Id")
	private Integer benefitGroupId;

	@Column(name = "Benefit_Grp_Id")
	private String benefitGrpId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Benefit_Group_Id", updatable = false, insertable = false)
	BenefitGroup benefitGroupObj;

	public Integer getClientBenefitGroupId() {
		return clientBenefitGroupId;
	}

	public void setClientBenefitGroupId(Integer clientBenefitGroupId) {
		this.clientBenefitGroupId = clientBenefitGroupId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getBenefitGroupId() {
		return benefitGroupId;
	}

	public void setBenefitGroupId(Integer benefitGroupId) {
		this.benefitGroupId = benefitGroupId;
	}

	public String getBenefitGrpId() {
		return benefitGrpId;
	}

	public void setBenefitGrpId(String benefitGrpId) {
		this.benefitGrpId = benefitGrpId;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public BenefitGroup getBenefitGroupObj() {
		return benefitGroupObj;
	}

	public void setBenefitGroupObj(BenefitGroup benefitGroupObj) {
		this.benefitGroupObj = benefitGroupObj;
	}

}
