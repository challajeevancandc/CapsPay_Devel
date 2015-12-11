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
@Table(name = "em_employee")
public class ClientEmployee implements Serializable {

	private static final long serialVersionUID = -3723197110555361453L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idEmployee")
	private Long clientEmployeeId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "Last_Name")
	private String lastName;
	
	@Column(name = "First_Name")
	private String firstName;
	
	@Column(name = "SSN")
	private String ssn;
	
	@Column(name = "wcomp_type_code")
	private String workersCompTypeCode;
	
	@Column(name = "am_employee_num")
	private String amEmployeeNumber;
	
	@Column(name = "email")
	private String email;
	
	@Column(name = "SUTA_state")
	private String sutaState;
	
	@Column(name = "is_Corp_ind")
	private Integer isCorpInd;
	
	@Column(name = "Deleted")
	private Integer deleted;
	
	@Column(name = "update_count")
	private Integer updateCount;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@Column(name = "ideor_employee")
	private Long eorEmployeeId;

	public Long getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Long clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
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

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Long getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Long eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	
}
