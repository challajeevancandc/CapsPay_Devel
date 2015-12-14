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
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="ClientTruckLoadingDate.getClientTruckLoadingDateListByYear" , 
	                      query="SELECT c FROM ClientTruckLoadingDate c WHERE c.deleted = 0 AND c.clientId = :clientId AND year(c.loadDate) = :yearKey ")
})


@Entity
@Table(name = "Cl_Client_Venue_Load_Detail")
public class ClientTruckLoadingDate implements Serializable {

	private static final long serialVersionUID = -4800949768341880025L;

	public static final String GET_CLIENT_TRUCK_LOADING_DATE_LIST_BY_YEAR = "ClientTruckLoadingDate.getClientTruckLoadingDateListByYear";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Venue_Load_Date_Id")
	private Long clientTruckLoadingDateId;

	@Column(name = "Client_Id")
	private Long clientId;

	@Column(name = "Load_Date")
	private String loadDate;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getClientTruckLoadingDateId() {
		return clientTruckLoadingDateId;
	}

	public void setClientTruckLoadingDateId(Long clientTruckLoadingDateId) {
		this.clientTruckLoadingDateId = clientTruckLoadingDateId;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
