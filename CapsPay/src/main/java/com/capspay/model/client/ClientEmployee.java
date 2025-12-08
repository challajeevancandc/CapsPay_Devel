package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * @author apuppala
 * 
 */

@Entity
@Table(name = "Em_Employee")
public class ClientEmployee implements Serializable {

	private static final long serialVersionUID = -3723197110555361453L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Employee_Id")
	private Integer clientEmployeeId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Last_Name")
	private String lastName;

	@Column(name = "First_Name")
	private String firstName;

	@Column(name = "Ssn")
	private String sscn;

	@Column(name = "Wcomp_Type_Code")
	private String workersCompTypeCode;

	@Column(name = "Am_Employee_Num")
	private String amEmployeeNumber;

	@Column(name = "Email")
	private String email;

	@Column(name = "Suta_State")
	private String sutaState;

	@Column(name = "Is_Corp_Ind")
	private Integer isCorpInd;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Source")
	private String source;
	
	@Column(name = "Is_Draft")
	private Integer isCEDraft;

	@Column(name = "Client_Employee_Alternate_Id")
	private Integer clientEmployeeAlternateId;

	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getSscn() {
		return sscn;
	}

	public void setSscn(String ssn) {
		this.sscn = ssn;
	}

	public String getWorkersCompTypeCode() {
		return workersCompTypeCode;
	}

	public void setWorkersCompTypeCode(String workersCompTypeCode) {
		this.workersCompTypeCode = workersCompTypeCode;
	}

	public String getAmEmployeeNumber() {
		return amEmployeeNumber;
	}

	public void setAmEmployeeNumber(String amEmployeeNumber) {
		this.amEmployeeNumber = amEmployeeNumber;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getSutaState() {
		return sutaState;
	}

	public void setSutaState(String sutaState) {
		this.sutaState = sutaState;
	}

	public Integer getIsCorpInd() {
		return isCorpInd;
	}

	public void setIsCorpInd(Integer isCorpInd) {
		this.isCorpInd = isCorpInd;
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

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

	public Integer getIsCEDraft() {
		return isCEDraft;
	}

	public void setIsCEDraft(Integer isCEDraft) {
		this.isCEDraft = isCEDraft;
	}

	public Integer getClientEmployeeAlternateId() {
		return clientEmployeeAlternateId;
	}

	public void setClientEmployeeAlternateId(Integer clientEmployeeAlternateId) {
		this.clientEmployeeAlternateId = clientEmployeeAlternateId;
	}
}
