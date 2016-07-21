package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class SagExpenseDataDto implements Serializable {

	private static final long serialVersionUID = -2533012657368853469L;

	private BigDecimal wardrobe = BigDecimal.ZERO;
	private BigDecimal miles = BigDecimal.ZERO;
	private BigDecimal mileage = BigDecimal.ZERO;
	private BigDecimal props = BigDecimal.ZERO;
	private BigDecimal auto = BigDecimal.ZERO;
	private Integer isAuto;
	
	
	private BigDecimal bump = BigDecimal.ZERO;
	private BigDecimal additionalSpot = BigDecimal.ZERO;
	private BigDecimal adjustment = BigDecimal.ZERO;
	private BigDecimal foreignUse = BigDecimal.ZERO;
	private BigDecimal integrationFee = BigDecimal.ZERO;
	private BigDecimal allowance = BigDecimal.ZERO;
	

	public BigDecimal getWardrobe() {
		return wardrobe;
	}

	public void setWardrobe(BigDecimal wardrobe) {
		this.wardrobe = wardrobe;
	}

	public BigDecimal getMiles() {
		return miles;
	}

	public void setMiles(BigDecimal miles) {
		this.miles = miles;
	}

	public BigDecimal getMileage() {
		return mileage;
	}

	public void setMileage(BigDecimal mileage) {
		this.mileage = mileage;
	}

	public BigDecimal getProps() {
		return props;
	}

	public void setProps(BigDecimal props) {
		this.props = props;
	}

	public BigDecimal getAuto() {
		return auto;
	}

	public void setAuto(BigDecimal auto) {
		this.auto = auto;
	}

	public Integer getIsAuto() {
		return isAuto;
	}

	public void setIsAuto(Integer isAuto) {
		this.isAuto = isAuto;
	}

	public BigDecimal getBump() {
		return bump;
	}

	public void setBump(BigDecimal bump) {
		this.bump = bump;
	}

	public BigDecimal getAdditionalSpot() {
		return additionalSpot;
	}

	public void setAdditionalSpot(BigDecimal additionalSpot) {
		this.additionalSpot = additionalSpot;
	}

	public BigDecimal getAdjustment() {
		return adjustment;
	}

	public void setAdjustment(BigDecimal adjustment) {
		this.adjustment = adjustment;
	}

	public BigDecimal getForeignUse() {
		return foreignUse;
	}

	public void setForeignUse(BigDecimal foreignUse) {
		this.foreignUse = foreignUse;
	}

	public BigDecimal getIntegrationFee() {
		return integrationFee;
	}

	public void setIntegrationFee(BigDecimal integrationFee) {
		this.integrationFee = integrationFee;
	}

	public BigDecimal getAllowance() {
		return allowance;
	}

	public void setAllowance(BigDecimal allowance) {
		this.allowance = allowance;
	}

}
