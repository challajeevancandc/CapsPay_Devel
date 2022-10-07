package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * @author apuppala
 *
 */
public class FeeTypeComboDto implements Serializable {

	private static final long serialVersionUID = -960406703968387669L;
	
	private Integer feeTypeId;
	private String feeType;
	private String description;
	private BigDecimal techFeeRate;
	private Integer isTechFee;
	
	public Integer getFeeTypeId() {
		return feeTypeId;
	}
	public void setFeeTypeId(Integer feeTypeId) {
		this.feeTypeId = feeTypeId;
	}
	public String getFeeType() {
		return feeType;
	}
	public void setFeeType(String feeType) {
		this.feeType = feeType;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public BigDecimal getTechFeeRate() {
		return techFeeRate;
	}
	public void setTechFeeRate(BigDecimal techFeeRate) {
		this.techFeeRate = techFeeRate;
	}
	public Integer getIsTechFee() {
		return isTechFee;
	}
	public void setIsTechFee(Integer isTechFee) {
		this.isTechFee = isTechFee;
	}

}
