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
	private Long clientBenefitGroupId;

	@Column(name = "Client_Id")
	private Long clientId;

	@Column(name = "Benefit_Group_Id")
	private Long benefitGroupId;

	@Column(name = "Benefit_Grp_Id")
	private String benefitGrpId;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Benefit_Group_Id", updatable = false, insertable = false)
	BenefitGroup benefitGroupObj;

	public Long getClientBenefitGroupId() {
		return clientBenefitGroupId;
	}

	public void setClientBenefitGroupId(Long clientBenefitGroupId) {
		this.clientBenefitGroupId = clientBenefitGroupId;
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

	public BenefitGroup getBenefitGroupObj() {
		return benefitGroupObj;
	}

	public void setBenefitGroupObj(BenefitGroup benefitGroupObj) {
		this.benefitGroupObj = benefitGroupObj;
	}

}
