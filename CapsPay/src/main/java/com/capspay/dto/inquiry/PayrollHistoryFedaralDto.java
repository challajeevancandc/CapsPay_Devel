package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class PayrollHistoryFedaralDto implements Serializable {

	private static final long serialVersionUID = -1259087696497639823L;

	private BigDecimal federalTaxableAmount;
	private BigDecimal federalWHAmount;
	private BigDecimal ficaTaxableAmount;
	private BigDecimal ficaWHAmount;
	private BigDecimal mediTaxableAmount;
	private BigDecimal mediWHAmount;
	/*private BigDecimal medi2TaxableAmount;
	private BigDecimal medi2WHAmount;*/
	private BigDecimal totalFederal;
	private BigDecimal totalFederalAmount;
	/*private BigDecimal futaTaxableAmount;
	private BigDecimal futaWHAmount;
	private BigDecimal ficaAmount;
	private BigDecimal mediAmount;*/

	public BigDecimal getFederalTaxableAmount() {
		return federalTaxableAmount;
	}

	public void setFederalTaxableAmount(BigDecimal federalTaxableAmount) {
		this.federalTaxableAmount = federalTaxableAmount;
	}

	public BigDecimal getFederalWHAmount() {
		return federalWHAmount;
	}

	public void setFederalWHAmount(BigDecimal federalWHAmount) {
		this.federalWHAmount = federalWHAmount;
	}

	public BigDecimal getFicaTaxableAmount() {
		return ficaTaxableAmount;
	}

	public void setFicaTaxableAmount(BigDecimal ficaTaxableAmount) {
		this.ficaTaxableAmount = ficaTaxableAmount;
	}

	public BigDecimal getFicaWHAmount() {
		return ficaWHAmount;
	}

	public void setFicaWHAmount(BigDecimal ficaWHAmount) {
		this.ficaWHAmount = ficaWHAmount;
	}

	public BigDecimal getMediTaxableAmount() {
		return mediTaxableAmount;
	}

	public void setMediTaxableAmount(BigDecimal mediTaxableAmount) {
		this.mediTaxableAmount = mediTaxableAmount;
	}

	public BigDecimal getMediWHAmount() {
		return mediWHAmount;
	}

	public void setMediWHAmount(BigDecimal mediWHAmount) {
		this.mediWHAmount = mediWHAmount;
	}

	/*public BigDecimal getMedi2TaxableAmount() {
		return medi2TaxableAmount;
	}

	public void setMedi2TaxableAmount(BigDecimal medi2TaxableAmount) {
		this.medi2TaxableAmount = medi2TaxableAmount;
	}

	public BigDecimal getMedi2WHAmount() {
		return medi2WHAmount;
	}

	public void setMedi2WHAmount(BigDecimal medi2whAmount) {
		medi2WHAmount = medi2whAmount;
	}*/

	public BigDecimal getTotalFederal() {
		return totalFederal;
	}

	public void setTotalFederal(BigDecimal totalFederal) {
		this.totalFederal = totalFederal;
	}

	public BigDecimal getTotalFederalAmount() {
		return totalFederalAmount;
	}

	public void setTotalFederalAmount(BigDecimal totalFederalAmount) {
		this.totalFederalAmount = totalFederalAmount;
	}

	/*public BigDecimal getFutaTaxableAmount() {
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
	}*/

}
