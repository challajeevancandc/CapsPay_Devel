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
@Table(name = "Eo_Eor_Employee_Master")
public class EorEmployeeMaster implements Serializable {

	private static final long serialVersionUID = -833642178145119759L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Master_Id")
	private Integer eorEmployeeMasterId;
	
	@Column(name = "Last_Name")
	private String lastName;
	
	@Column(name = "First_Name")
	private String firstName;
	
	@Column(name = "Middle_Initial")
	private String middleInitial;
	
	@Column(name = "SSN")
	private String ssn;
	
	@Column(name = "Alternate_Employee_ID")
	private String alternateEmployeeID;
	
	@Column(name = "Gender")
	private String gender;
	
	@Column(name = "Ethnicity")
	private String ethnicity;
	
	@Column(name = "Citizen_Status")
	private String citizenStatus;
	
	@Column(name = "Birth_Date")
	private String birthDate;
	
	@Column(name = "Email")
	private String email;
	
	@Column(name = "Phone1")
	private String phone1;
	
	@Column(name = "Phone2")
	private String phone2;
	
	@Column(name = "Home_Venue")
	private String homeVenue;
	
	@Column(name = "Home_Division")
	private String homeDivision;
	
	@Column(name = "Home_Department")
	private String homeDepartment;
	
	@Column(name = "Is_Ssn_Verified")
	private Integer isSsnVerified;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Paystub_Notification_Opt_In")
	private Integer paystubNotificationOptIn;
	
	@Column(name = "Is_Paperless_W2_Opt_In")
	private Integer isPaperlessW2OptIn;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	@Column(name = "Is_Non_Binary")
	private Integer isNonBinary;

	public Integer getIsNonBinary() {
		return isNonBinary;
	}

	public void setIsNonBinary(Integer isNonBinary) {
		this.isNonBinary = isNonBinary;
	}

	public Integer getEorEmployeeMasterId() {
		return eorEmployeeMasterId;
	}

	public void setEorEmployeeMasterId(Integer eorEmployeeMasterId) {
		this.eorEmployeeMasterId = eorEmployeeMasterId;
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

	public String getMiddleInitial() {
		return middleInitial;
	}

	public void setMiddleInitial(String middleInitial) {
		this.middleInitial = middleInitial;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getAlternateEmployeeID() {
		return alternateEmployeeID;
	}

	public void setAlternateEmployeeID(String alternateEmployeeID) {
		this.alternateEmployeeID = alternateEmployeeID;
	}

	public String getGender() {
		return gender;
	}

	public void setGender(String gender) {
		this.gender = gender;
	}

	public String getEthnicity() {
		return ethnicity;
	}

	public void setEthnicity(String ethnicity) {
		this.ethnicity = ethnicity;
	}

	public String getCitizenStatus() {
		return citizenStatus;
	}

	public void setCitizenStatus(String citizenStatus) {
		this.citizenStatus = citizenStatus;
	}

	public String getBirthDate() {
		return birthDate;
	}

	public void setBirthDate(String birthDate) {
		this.birthDate = birthDate;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getPhone1() {
		return phone1;
	}

	public void setPhone1(String phone1) {
		this.phone1 = phone1;
	}

	public String getPhone2() {
		return phone2;
	}

	public void setPhone2(String phone2) {
		this.phone2 = phone2;
	}

	public String getHomeVenue() {
		return homeVenue;
	}

	public void setHomeVenue(String homeVenue) {
		this.homeVenue = homeVenue;
	}

	public String getHomeDivision() {
		return homeDivision;
	}

	public void setHomeDivision(String homeDivision) {
		this.homeDivision = homeDivision;
	}

	public String getHomeDepartment() {
		return homeDepartment;
	}

	public void setHomeDepartment(String homeDepartment) {
		this.homeDepartment = homeDepartment;
	}

	public Integer getIsSsnVerified() {
		return isSsnVerified;
	}

	public void setIsSsnVerified(Integer isSsnVerified) {
		this.isSsnVerified = isSsnVerified;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getPaystubNotificationOptIn() {
		return paystubNotificationOptIn;
	}

	public void setPaystubNotificationOptIn(Integer paystubNotificationOptIn) {
		this.paystubNotificationOptIn = paystubNotificationOptIn;
	}

	public Integer getIsPaperlessW2OptIn() {
		return isPaperlessW2OptIn;
	}

	public void setIsPaperlessW2OptIn(Integer isPaperlessW2OptIn) {
		this.isPaperlessW2OptIn = isPaperlessW2OptIn;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

}