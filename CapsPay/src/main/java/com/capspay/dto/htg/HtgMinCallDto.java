package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgMinCallDto implements Serializable {

	private static final long serialVersionUID = 1L;

	// Minimum Call Setup
	private BigDecimal minimumCallHours = BigDecimal.ZERO;
	
	private BigDecimal rpvMinCallHours = BigDecimal.ZERO;
	
	private BigDecimal rpvMinCallMultiplier = BigDecimal.ZERO;

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
	}

	public BigDecimal getRpvMinCallHours() {
		return rpvMinCallHours;
	}

	public void setRpvMinCallHours(BigDecimal rpvMinCallHours) {
		this.rpvMinCallHours = rpvMinCallHours;
	}

	public BigDecimal getRpvMinCallMultiplier() {
		return rpvMinCallMultiplier;
	}

	public void setRpvMinCallMultiplier(BigDecimal rpvMinCallMultiplier) {
		this.rpvMinCallMultiplier = rpvMinCallMultiplier;
	}

}
