package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeeClientRehireDto implements Serializable {

	private static final long serialVersionUID = -7723861158134267012L;

	private Integer eorEmployeeClientRehireId;
	private Integer eorEmployeeId;
	private Integer clientId;
	private String clientName;
	private String clientHireDate;
	private String rehireDate;
	private String clientTermDate1;
	private String clientTermDate2;
	private Integer deleted;
	private Integer updateUser;
	private Date updateDatetime;
	private Integer clientEmployeeAlternateID;

	public Integer getEorEmployeeClientRehireId() {
		return eorEmployeeClientRehireId;
	}

	public void setEorEmployeeClientRehireId(Integer eorEmployeeClientRehireId) {
		this.eorEmployeeClientRehireId = eorEmployeeClientRehireId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getClientHireDate() {
		return clientHireDate;
	}

	public void setClientHireDate(String clientHireDate) {
		this.clientHireDate = clientHireDate;
	}

	public String getRehireDate() {
		return rehireDate;
	}

	public void setRehireDate(String rehireDate) {
		this.rehireDate = rehireDate;
	}

	public String getClientTermDate1() {
		return clientTermDate1;
	}

	public void setClientTermDate1(String clientTermDate1) {
		this.clientTermDate1 = clientTermDate1;
	}

	public String getClientTermDate2() {
		return clientTermDate2;
	}

	public void setClientTermDate2(String clientTermDate2) {
		this.clientTermDate2 = clientTermDate2;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getClientEmployeeAlternateID() {
		return clientEmployeeAlternateID;
	}

	public void setClientEmployeeAlternateID(Integer clientEmployeeAlternateID) {
		this.clientEmployeeAlternateID = clientEmployeeAlternateID;
	}

}