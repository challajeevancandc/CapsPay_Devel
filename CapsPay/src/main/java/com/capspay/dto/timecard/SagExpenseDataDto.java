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

}
