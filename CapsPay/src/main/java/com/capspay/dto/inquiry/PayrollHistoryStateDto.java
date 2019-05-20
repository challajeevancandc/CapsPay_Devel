package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class PayrollHistoryStateDto implements Serializable {

	private static final long serialVersionUID = 8737899599570270232L;

	private String state;
	private BigDecimal sutaTaxableGross;
	private BigDecimal sutaWh;
	private BigDecimal stateTaxableGross;
	private BigDecimal stateWh;
	private BigDecimal stateSDIGross;
	private BigDecimal stateSDIWh;
	private BigDecimal stateOtherTaxableGross;
	private BigDecimal stateOtherWh;
	private BigDecimal stateTaxTotal;
	private String taxType;
	private String stateDescription;
	private BigDecimal pflWh;

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public BigDecimal getSutaTaxableGross() {
		return sutaTaxableGross;
	}

	public void setSutaTaxableGross(BigDecimal sutaTaxableGross) {
		this.sutaTaxableGross = sutaTaxableGross;
	}

	public BigDecimal getSutaWh() {
		return sutaWh;
	}

	public void setSutaWh(BigDecimal sutaWh) {
		this.sutaWh = sutaWh;
	}

	public BigDecimal getStateTaxableGross() {
		return stateTaxableGross;
	}

	public void setStateTaxableGross(BigDecimal stateTaxableGross) {
		this.stateTaxableGross = stateTaxableGross;
	}

	public BigDecimal getStateWh() {
		return stateWh;
	}

	public void setStateWh(BigDecimal stateWh) {
		this.stateWh = stateWh;
	}

	public BigDecimal getStateSDIGross() {
		return stateSDIGross;
	}

	public void setStateSDIGross(BigDecimal stateSDIGross) {
		this.stateSDIGross = stateSDIGross;
	}

	public BigDecimal getStateSDIWh() {
		return stateSDIWh;
	}

	public void setStateSDIWh(BigDecimal stateSDIWh) {
		this.stateSDIWh = stateSDIWh;
	}

	public BigDecimal getStateOtherTaxableGross() {
		return stateOtherTaxableGross;
	}

	public void setStateOtherTaxableGross(BigDecimal stateOtherTaxableGross) {
		this.stateOtherTaxableGross = stateOtherTaxableGross;
	}

	public BigDecimal getStateOtherWh() {
		return stateOtherWh;
	}

	public void setStateOtherWh(BigDecimal stateOtherWh) {
		this.stateOtherWh = stateOtherWh;
	}

	public BigDecimal getStateTaxTotal() {
		return stateTaxTotal;
	}

	public void setStateTaxTotal(BigDecimal stateTaxTotal) {
		this.stateTaxTotal = stateTaxTotal;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public String getStateDescription() {
		return stateDescription;
	}

	public void setStateDescription(String stateDescription) {
		this.stateDescription = stateDescription;
	}

	public BigDecimal getPflWh() {
		return pflWh;
	}

	public void setPflWh(BigDecimal pflWh) {
		this.pflWh = pflWh;
	}
}
