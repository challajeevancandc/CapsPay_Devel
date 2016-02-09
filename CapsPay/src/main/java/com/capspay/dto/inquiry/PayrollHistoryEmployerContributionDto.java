package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class PayrollHistoryEmployerContributionDto implements Serializable {

	private static final long serialVersionUID = -173602780932960130L;

	private BigDecimal futaTaxableAmount;
	private BigDecimal futaWHAmount;
	private BigDecimal ficaAmount;
	private BigDecimal mediAmount;
	private BigDecimal ficaWHAmount;
	private BigDecimal mediWHAmount;
	
	public BigDecimal getFutaTaxableAmount() {
		return futaTaxableAmount;
	}

	public void setFutaTaxableAmount(BigDecimal futaTaxableAmount) {
		this.futaTaxableAmount = futaTaxableAmount;
	}

	public BigDecimal getFutaWHAmount() {
		return futaWHAmount;
	}

	public void setFutaWHAmount(BigDecimal futaWHAmount) {
		this.futaWHAmount = futaWHAmount;
	}

	public BigDecimal getFicaAmount() {
		return ficaAmount;
	}

	public void setFicaAmount(BigDecimal ficaAmount) {
		this.ficaAmount = ficaAmount;
	}

	public BigDecimal getMediAmount() {
		return mediAmount;
	}

	public void setMediAmount(BigDecimal mediAmount) {
		this.mediAmount = mediAmount;
	}

	public BigDecimal getFicaWHAmount() {
		return ficaWHAmount;
	}

	public void setFicaWHAmount(BigDecimal ficaWHAmount) {
		this.ficaWHAmount = ficaWHAmount;
	}

	public BigDecimal getMediWHAmount() {
		return mediWHAmount;
	}

	public void setMediWHAmount(BigDecimal mediWHAmount) {
		this.mediWHAmount = mediWHAmount;
	}
}
