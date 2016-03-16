package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class PaycardDataDto implements Serializable {

	private static final long serialVersionUID = 2390565945301759265L;

	private BigDecimal periodGross;
	private BigDecimal period1XGross;
	private BigDecimal periodHours;
	private BigDecimal period1xHours;
	private BigDecimal periodTaxableGross;
	private BigDecimal periodPensionableGross;
	private BigDecimal periodScaleGross;
	private BigDecimal periodDays;
	private BigDecimal periodVac;
	private BigDecimal periodHol;

	public BigDecimal getPeriodGross() {
		return periodGross;
	}

	public void setPeriodGross(BigDecimal periodGross) {
		this.periodGross = periodGross;
	}

	public BigDecimal getPeriod1XGross() {
		return period1XGross;
	}

	public void setPeriod1XGross(BigDecimal period1xGross) {
		period1XGross = period1xGross;
	}

	public BigDecimal getPeriodHours() {
		return periodHours;
	}

	public void setPeriodHours(BigDecimal periodHours) {
		this.periodHours = periodHours;
	}

	public BigDecimal getPeriod1xHours() {
		return period1xHours;
	}

	public void setPeriod1xHours(BigDecimal period1xHours) {
		this.period1xHours = period1xHours;
	}

	public BigDecimal getPeriodTaxableGross() {
		return periodTaxableGross;
	}

	public void setPeriodTaxableGross(BigDecimal periodTaxableGross) {
		this.periodTaxableGross = periodTaxableGross;
	}

	public BigDecimal getPeriodPensionableGross() {
		return periodPensionableGross;
	}

	public void setPeriodPensionableGross(BigDecimal periodPensionableGross) {
		this.periodPensionableGross = periodPensionableGross;
	}

	public BigDecimal getPeriodScaleGross() {
		return periodScaleGross;
	}

	public void setPeriodScaleGross(BigDecimal periodScaleGross) {
		this.periodScaleGross = periodScaleGross;
	}

	public BigDecimal getPeriodDays() {
		return periodDays;
	}

	public void setPeriodDays(BigDecimal periodDays) {
		this.periodDays = periodDays;
	}

	public BigDecimal getPeriodVac() {
		return periodVac;
	}

	public void setPeriodVac(BigDecimal periodVac) {
		this.periodVac = periodVac;
	}

	public BigDecimal getPeriodHol() {
		return periodHol;
	}

	public void setPeriodHol(BigDecimal periodHol) {
		this.periodHol = periodHol;
	}

}
