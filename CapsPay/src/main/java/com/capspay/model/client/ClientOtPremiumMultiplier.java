package com.capspay.model.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * model for client - Client Ot Premium Multiplier
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="ClientOtPremiumMultiplier.getClientOtPremiumMultiplierListByOT" , 
	                      query="SELECT c FROM ClientOtPremiumMultiplier c WHERE c.deleted = 0"
	                      		+ " AND c.clientId = :clientId AND c.otPremiumBasedOn = :otPremiumBasedOn "
	                      		+ "ORDER BY c.clientOtPremiumMultiplierId, c.htgMultiplier, c.otPremiumMultiplier ")
})


@Entity
@Table(name = "cl_client_ot_prem_mult")
public class ClientOtPremiumMultiplier implements Serializable {

	private static final long serialVersionUID = 6764187436579279957L;

	public static final String GET_CLIENT_OT_PREMIUM_MULTIPLIER_LIST_BY_OT = "ClientOtPremiumMultiplier.getClientOtPremiumMultiplierListByOT";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idClient_ot_prem_mult")
	private Long clientOtPremiumMultiplierId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "ot_premium_based_on")
	private Integer otPremiumBasedOn;
	
	@Column(name = "g_mult")
	private Integer htgMultiplier;
	
	@Column(name = "ot_prem_mult")
	private Integer otPremiumMultiplier;
	
	@Column(name = "ot_prem_mult_dec", precision = 9, scale = 2)
	private BigDecimal otPremiumMultiplierDecimal;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getClientOtPremiumMultiplierId() {
		return clientOtPremiumMultiplierId;
	}

	public void setClientOtPremiumMultiplierId(Long clientOtPremiumMultiplierId) {
		if (clientOtPremiumMultiplierId == null) {
			this.clientOtPremiumMultiplierId = 0L;
		} else {
			this.clientOtPremiumMultiplierId = clientOtPremiumMultiplierId;
		}
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
