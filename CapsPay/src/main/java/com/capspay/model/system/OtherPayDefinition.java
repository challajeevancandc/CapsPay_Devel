package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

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

@NamedQueries({
	@NamedQuery(name = "OtherPayDefinition.getOtherPayDefinitionList", 
						 	query = "SELECT o FROM OtherPayDefinition o WHERE o.deleted = 0 ORDER BY o.description"),
	@NamedQuery(name = "OtherPayDefinition.getOtherPayDefinitionListById", 
						 	query = "SELECT o FROM OtherPayDefinition o WHERE o.deleted = 0 AND o.otherPayDefinitionId =:otherPayDefinitionId")
})

@Entity
@Table(name = "as_other_pay_definition")
public class OtherPayDefinition implements Serializable {
	private static final long serialVersionUID = -9207705371927589080L;

	public static final String GET_OTHER_PAY_DEFINITION_LIST = "OtherPayDefinition.getOtherPayDefinitionList";
	
	public static final String GET_OTHER_PAY_DEFINITION_LIST_BY_ID = "OtherPayDefinition.getOtherPayDefinitionListById";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idother_pay_definition")
	private Long otherPayDefinitionId;

	@Column(name = "other_pay_code")
	private String otherPayCode;

	@Column(name = "description")
	private String description;

	@Column(name = "OtherPay_Description")
	private String otherPayDescription;

	@Column(name = "am_pay_code")
	private String amPayCode;

	@Column(name = "scale_rate")
	private Double scaleRate;

	@Column(name = "affects_OT_rate")
	private Integer isAffectsOtRate = 0;

	@Column(name = "pay_using_occ_scale_rate")
	private Integer isPayUsingOccScaleRate = 0;

	@Column(name = "deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Integer updateUser;

	@Column(name = "is_supplemental_pay")
	private Integer isSupplementalPay;

	@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idother_pay_definition")
	List<OtherPayScaleRate> otherPayScaleRates;

	public Long getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Long otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public String getOtherPayCode() {
		return otherPayCode;
	}

	public void setOtherPayCode(String otherPayCode) {
		this.otherPayCode = otherPayCode;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getOtherPayDescription() {
		return otherPayDescription;
	}

	public void setOtherPayDescription(String otherPayDescription) {
		this.otherPayDescription = otherPayDescription;
	}

	public String getAmPayCode() {
		return amPayCode;
	}

	public void setAmPayCode(String amPayCode) {
		this.amPayCode = amPayCode;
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

	public Integer getIsPayUsingOccScaleRate() {
		return isPayUsingOccScaleRate;
	}

	public void setIsPayUsingOccScaleRate(Integer isPayUsingOccScaleRate) {
		this.isPayUsingOccScaleRate = isPayUsingOccScaleRate;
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

	public Integer getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(Integer isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}

	public List<OtherPayScaleRate> getOtherPayScaleRates() {
		return otherPayScaleRates;
	}

	public void setOtherPayScaleRates(List<OtherPayScaleRate> otherPayScaleRates) {
		this.otherPayScaleRates = otherPayScaleRates;
	}
}
