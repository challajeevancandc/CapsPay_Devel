package com.capspay.model.eor;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Eo_Eor_Employee_Client_Rehire")
public class EorEmployeeClientRehire implements Serializable {

	private static final long serialVersionUID = 9091480168247251647L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Client_Rehire_Id")
	private Integer eorEmployeeClientRehireId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Client_Id")
	private Integer clientId;
	
	@Column(name = "Client_Hire_Date")
	private String clientHireDate;
	
	@Column(name = "Rehire_Date")
	private String rehireDate;
	
	@Column(name = "Client_Term_Date_1")
	private String clientTermDate1;
	
	@Column(name = "Client_Term_Date_2")
	private String clientTermDate2;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Source")
	private String source;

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

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

}