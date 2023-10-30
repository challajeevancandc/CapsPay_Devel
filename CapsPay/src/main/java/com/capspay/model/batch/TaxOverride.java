package com.capspay.model.batch;
        
import java.io.Serializable;
import java.math.BigDecimal;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Tc_Tax_Override")
public class TaxOverride implements Serializable {
	
	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Tc_tax_Override_Id")
	private Integer tcTaxOverrideId;
	
	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;
	
	@Column(name = "Tax_Type_Id")
	private Integer taxTypeId;
	
	@Column (name = "Tax_Override_Amount")
	private BigDecimal taxOverrideAmount;
	
	@Column(name = "Created_By")
	private Integer updateUser;
	
	@Column(name = "Calculated_Tax")
	private BigDecimal calculatedTax;
	
	@Column(name = "Is_Deleted")
	private Integer isDeleted;
	

	public Integer getTcTaxOverrideId() {
		return tcTaxOverrideId;
	}

	public void setTcTaxOverrideId(Integer tcTaxOverrideId) {
		this.tcTaxOverrideId = tcTaxOverrideId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public BigDecimal getTaxOverrideAmount() {
		return taxOverrideAmount;
	}

	public void setTaxOverrideAmount(BigDecimal taxOverrideAmount) {
		this.taxOverrideAmount = taxOverrideAmount;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public static long getSerialversionuid() {
		return serialVersionUID;
	}

	public BigDecimal getCalculatedTax() {
		return calculatedTax;
	}

	public void setCalculatedTax(BigDecimal calculatedTax) {
		this.calculatedTax = calculatedTax;
	}

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}

		
	
	
}