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
	private Long otherPayScaleRateId;

	@Column(name = "Other_Pay_Definition_Id")
	private Long otherPayDefinitionId;

	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "Scale_Rate")
	private Double scaleRate;

	@Column(name = "Is_Affects_Ot_Rate")
	private Integer isAffectsOtRate;

	@Column(name = "deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getOtherPayScaleRateId() {
		return otherPayScaleRateId;
	}

	public void setOtherPayScaleRateId(Long otherPayScaleRateId) {
		this.otherPayScaleRateId = otherPayScaleRateId;
	}

	public Long getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Long otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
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
}
