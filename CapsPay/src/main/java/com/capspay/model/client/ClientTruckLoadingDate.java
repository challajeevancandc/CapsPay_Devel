package com.capspay.model.client;

import java.io.Serializable;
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
 * model for client - Client Truck Loading Date
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="ClientTruckLoadingDate.getClientTruckLoadingDateListByYear" , 
	                      query="SELECT c FROM ClientTruckLoadingDate c WHERE c.deleted = 0 AND c.clientId = :clientId AND year(c.loadDate) = :yearKey ")
})


@Entity
@Table(name = "cl_client_venue_load_date")
public class ClientTruckLoadingDate implements Serializable {

	private static final long serialVersionUID = -4800949768341880025L;

	public static final String GET_CLIENT_TRUCK_LOADING_DATE_LIST_BY_YEAR = "ClientTruckLoadingDate.getClientTruckLoadingDateListByYear";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idClientVenueLoadDate")
	private Long clientTruckLoadingDateId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "load_date")
	private String loadDate;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	public Long getClientTruckLoadingDateId() {
		return clientTruckLoadingDateId;
	}

	public void setClientTruckLoadingDateId(Long clientTruckLoadingDateId) {
		if (clientTruckLoadingDateId == null) {
			this.clientTruckLoadingDateId = 0L;
		} else {
			this.clientTruckLoadingDateId = clientTruckLoadingDateId;
		}
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public String getLoadDate() {
		return loadDate;
	}

	public void setLoadDate(String loadDate) {
		this.loadDate = loadDate;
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
