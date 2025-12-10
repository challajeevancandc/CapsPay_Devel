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
@Table(name = "Eo_Eor_Loan_Out_Corp_State")
public class EorEmployeeCorporationState implements Serializable {

	private static final long serialVersionUID = 2280590734533160633L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Loan_Out_Corp_State_Id")
	private Integer eorEmployeeCorporationStateId;
	
	@Column(name = "Eor_Loan_Out_Corp_Id")
	private Integer eorEmployeeCorporationId;
	
	@Column(name = "State")
	private String state;
	
	@Column(name = "State_Registration_Id")
	private String stateRegistrationId;
	
	@Column(name = "Status")
	private String status;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	@Column(name = "EDD_Registration_Number")
	private String eddRegistrationNumber;

	@Column(name = "Verification_Effective_Date")
	private String verificationEffectiveDate;

	@Column(name = "Verification_Expiry_Date")
	private String verificationExpiryDate;

	public Integer getEorEmployeeCorporationStateId() {
		return eorEmployeeCorporationStateId;
	}

	public void setEorEmployeeCorporationStateId(
			Integer eorEmployeeCorporationStateId) {
		this.eorEmployeeCorporationStateId = eorEmployeeCorporationStateId;
	}

	public Integer getEorEmployeeCorporationId() {
		return eorEmployeeCorporationId;
	}

	public void setEorEmployeeCorporationId(Integer eorEmployeeCorporationId) {
		this.eorEmployeeCorporationId = eorEmployeeCorporationId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getStateRegistrationId() {
		return stateRegistrationId;
	}

	public void setStateRegistrationId(String stateRegistrationId) {
		this.stateRegistrationId = stateRegistrationId;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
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

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

	public String getEddRegistrationNumber() {
		return eddRegistrationNumber;
	}

	public void setEddRegistrationNumber(String eddRegistrationNumber) {
		this.eddRegistrationNumber = eddRegistrationNumber;
	}

	public String getVerificationEffectiveDate() {
		return verificationEffectiveDate;
	}

	public void setVerificationEffectiveDate(String verificationEffectiveDate) {
		this.verificationEffectiveDate = verificationEffectiveDate;
	}

	public String getVerificationExpiryDate() {
		return verificationExpiryDate;
	}

	public void setVerificationExpiryDate(String verificationExpiryDate) {
		this.verificationExpiryDate = verificationExpiryDate;
	}
}
