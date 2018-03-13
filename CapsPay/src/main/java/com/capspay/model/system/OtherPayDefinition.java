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
						 	query = "SELECT o FROM OtherPayDefinition o WHERE o.deleted = 0 ORDER BY o.description")
})

@Entity
@Table(name = "As_Other_Pay_Definition")
public class OtherPayDefinition implements Serializable {

	private static final long serialVersionUID = -9207705371927589080L;

	public static final String GET_OTHER_PAY_DEFINITION_LIST = "OtherPayDefinition.getOtherPayDefinitionList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Other_Pay_Definition_Id")
	private Integer otherPayDefinitionId;

	@Column(name = "Other_Pay_Code")
	private String otherPayCode;

	@Column(name = "Description")
	private String description;
/*
	@Column(name = "OtherPay_Description")
	private String otherPayDescription;*/

	@Column(name = "Am_Pay_Code")
	private String amPayCode;

	@Column(name = "Scale_Rate")
	private Double scaleRate;

	@Column(name = "Is_Affects_Ot_Rate")
	private Integer isAffectsOtRate;

	@Column(name = "Is_Affects_Night_Premium")
	private Integer isAffectsNightPremium;
	
	@Column(name = "Is_Pay_Using_Occ_Scale_Rate")
	private Integer isPayUsingOccScaleRate;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Is_Supplemental_Pay")
	private Integer isSupplementalPay;

	@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Other_Pay_Definition_Id")
	List<OtherPayScaleRate> otherPayScaleRates;

	public Integer getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Integer otherPayDefinitionId) {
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

/*	public String getOtherPayDescription() {
		return otherPayDescription;
	}

	public void setOtherPayDescription(String otherPayDescription) {
		this.otherPayDescription = otherPayDescription;
	}*/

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

	public Integer getIsAffectsNightPremium() {
		return isAffectsNightPremium;
	}

	public void setIsAffectsNightPremium(Integer isAffectsNightPremium) {
		this.isAffectsNightPremium = isAffectsNightPremium;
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
