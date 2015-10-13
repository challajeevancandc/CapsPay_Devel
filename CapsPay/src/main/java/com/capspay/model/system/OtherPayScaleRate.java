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
@Table(name = "as_other_pay_scale_rate")
public class OtherPayScaleRate implements Serializable {
	
	private static final long serialVersionUID = 6151397260532957584L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idother_pay_scale_rate")
	private Long	otherPayScaleRateId;
	
	@Column(name = "idother_pay_definition")
	private Long	otherPayDefinitionId;
	
	@Column(name = "idContract")
	private Long 	contractId;
	
	@Column(name = "scale_rate")
	private Double	scaleRate;
	
	@Column(name = "affects_OT_rate")
	private Integer isAffectsOtRate = 0;
	
	@Column(name = "deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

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
