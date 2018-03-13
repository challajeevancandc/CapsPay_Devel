package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "As_Other_Pay_Scale_Rate")
public class OtherPayScaleRate implements Serializable {

	private static final long serialVersionUID = 6151397260532957584L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Other_Pay_Scale_Rate_Id")
	private Integer otherPayScaleRateId;

	@Column(name = "Other_Pay_Definition_Id")
	private Integer otherPayDefinitionId;

	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Scale_Rate")
	private Double scaleRate;

	@Column(name = "Is_Affects_Ot_Rate")
	private Integer isAffectsOtRate;
	
	@Column(name = "Is_Affects_Night_Premium")
	private Integer isAffectsNightPremium;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getOtherPayScaleRateId() {
		return otherPayScaleRateId;
	}

	public void setOtherPayScaleRateId(Integer otherPayScaleRateId) {
		this.otherPayScaleRateId = otherPayScaleRateId;
	}

	public Integer getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Integer otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Double getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(Double scaleRate) {
		this.scaleRate = scaleRate;
	}

	public Integer getIsAffectsOtRate() {
		return isAffectsOtRate;
	}

	public void setIsAffectsOtRate(Integer isAffectsOtRate) {
		this.isAffectsOtRate = isAffectsOtRate;
	}

	public Integer getIsAffectsNightPremium() {
		return isAffectsNightPremium;
	}

	public void setIsAffectsNightPremium(Integer isAffectsNightPremium) {
		this.isAffectsNightPremium = isAffectsNightPremium;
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
