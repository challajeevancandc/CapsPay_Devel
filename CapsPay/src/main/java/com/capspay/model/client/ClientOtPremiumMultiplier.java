package com.capspay.model.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * model for client - Client Ot Premium Multiplier
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "Cl_Client_Ot_Prem_Mult")
public class ClientOtPremiumMultiplier implements Serializable {

	private static final long serialVersionUID = 6764187436579279957L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Ot_Prem_Mult_Id")
	private Integer clientOtPremiumMultiplierId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Ot_Premium_Based_On")
	private Integer otPremiumBasedOn;

	@Column(name = "G_Mult")
	private Integer htgMultiplier;

	@Column(name = "Ot_Prem_Mult")
	private Integer otPremiumMultiplier;

	@Column(name = "Ot_Prem_Mult_Dec", precision = 9, scale = 2)
	private BigDecimal otPremiumMultiplierDecimal;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getClientOtPremiumMultiplierId() {
		return clientOtPremiumMultiplierId;
	}

	public void setClientOtPremiumMultiplierId(Integer clientOtPremiumMultiplierId) {
		this.clientOtPremiumMultiplierId = clientOtPremiumMultiplierId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getOtPremiumBasedOn() {
		return otPremiumBasedOn;
	}

	public void setOtPremiumBasedOn(Integer otPremiumBasedOn) {
		this.otPremiumBasedOn = otPremiumBasedOn;
	}

	public Integer getHtgMultiplier() {
		return htgMultiplier;
	}

	public void setHtgMultiplier(Integer htgMultiplier) {
		this.htgMultiplier = htgMultiplier;
	}

	public Integer getOtPremiumMultiplier() {
		return otPremiumMultiplier;
	}

	public void setOtPremiumMultiplier(Integer otPremiumMultiplier) {
		this.otPremiumMultiplier = otPremiumMultiplier;
	}

	public BigDecimal getOtPremiumMultiplierDecimal() {
		return otPremiumMultiplierDecimal;
	}

	public void setOtPremiumMultiplierDecimal(BigDecimal otPremiumMultiplierDecimal) {
		this.otPremiumMultiplierDecimal = otPremiumMultiplierDecimal;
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

}
