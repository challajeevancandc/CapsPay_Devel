package com.capspay.model.VenueInterface;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Vi_Interface_Employee")
public class VenueInterfaceEmployee implements Serializable {

	private static final long serialVersionUID = -2897848168427395408L;
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Interface_Employee_Id")
	private Integer interfaceEmployeeId;
	
	@Column(name = "Interface_Batch_Id")
	private Long interfaceBatchId;
	
	@Column(name = "Ssn")
	private String ssn;
	
	@Column(name = "First_Name")
	private String firstName;
	
	@Column(name = "Last_Name")
	private String lastName;
	
	@Column(name = "Middle_Initial")
	private String middleInitial;
	
	@Column(name = "Employee_Type")
	private String employeeType;
	
	@Column(name = "Fed_Id")
	private String fedId;
	
	@Column(name = "Corp_Name")
	private String corpName;
	
	@Column(name = "Birth_Date")
	private Date birthDate;
	
	@Column(name = "Addr_Line_1")
	private String address1;
	
	@Column(name = "Addr_Line_2")
	private String address2;
	
	@Column(name = "City")
	private String city;
	
	@Column(name = "State")
	private String state;

	@Column(name = "Zip")
	private String zip;

	@Column(name = "Phone")
	private String phone;
	
	@Column(name = "Gender")
	private String gender;
	
	@Column(name = "Ethnicity")
	private String ethnicity;
	
	@Column(name = "EEO1_Class")
	private String EEO1Class;
	
	@Column(name = "Hire_Date")
	private Date hireDate;
	
	@Column(name = "Rehire_Date")
	private Date reHireDate;
	
	@Column(name = "Service_Date")
	private Date serviceDate;
	
	@Column(name = "Term_Date")
	private Date termDate;
	
	@Column(name = "Union_Id")
	private String unionId;

	@Column(name = "Tax_State")
	private String taxState;

	@Column(name = "Eligible_For_Rehire")
	private String eligibleForRehire;
	
	@Column(name = "Marital_Status")
	private String maritalStatus;
	
	@Column(name = "Num_Allowances")
	private Integer NumberOfAllowances;
	
	@Column(name = "Employee_Id")
	private Integer employeeId;
	
	@Column(name = "Project_Employee_Id")
	private Integer projectEmployeeId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Eor_Loan_Out_Corp_Id")
	private Integer eorLoanOutCorpId;
	
	@Column(name = "Status")
	private String status;
	
	@Column(name = "Msg")
	private String message;
	
	@Column(name = "Misc_1_Info")
	private String misc1Info;
	
	@Column(name = "Misc_2_Info")
	private String misc2Info;
	
	@Column(name = "Misc_3_Info")
	private String misc3Info;
	
	@Column(name = "Misc_4_Info")
	private String misc4Info;
	
	@Column(name = "Department")
	private String department;
	
	@Column(name = "Team_Area")
	private String teamArea;
	
	@Column(name = "Wt_Gl_Pr_Code")
	private String wtGlPr_Code;
	
	@Column(name = "Pay_Rate")
	private BigDecimal payRate;
	
	@Column(name = "Performance_Type")
	private String performanceType;
	
	@Column(name = "Pay_Frequency")
	private String payFrequency;
	
	@Column(name = "Email")
	private String email;
	
	@Column(name = "Citizen_Status")
	private String citizenStatus;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Created_On")
	private Date createdDatetime;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getInterfaceEmployeeId() {
		return interfaceEmployeeId;
	}

	public void setInterfaceEmployeeId(Integer interfaceEmployeeId) {
		this.interfaceEmployeeId = interfaceEmployeeId;
	}

	public Long getInterfaceBatchId() {
		return interfaceBatchId;
	}

	public void setInterfaceBatchId(Long interfaceBatchId) {
		this.interfaceBatchId = interfaceBatchId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getMiddleInitial() {
		return middleInitial;
	}

	public void setMiddleInitial(String middleInitial) {
		this.middleInitial = middleInitial;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public String getFedId() {
		return fedId;
	}

	public void setFedId(String fedId) {
		this.fedId = fedId;
	}

	public String getCorpName() {
		return corpName;
	}

	public void setCorpName(String corpName) {
		this.corpName = corpName;
	}

	public Date getBirthDate() {
		return birthDate;
	}

	public void setBirthDate(Date birthDate) {
		this.birthDate = birthDate;
	}

	public String getAddress1() {
		return address1;
	}

	public void setAddress1(String address1) {
		this.address1 = address1;
	}

	public String getAddress2() {
		return address2;
	}

	public void setAddress2(String address2) {
		this.address2 = address2;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getZip() {
		return zip;
	}

	public void setZip(String zip) {
		this.zip = zip;
	}

	public String getPhone() {
		return phone;
	}

	public void setPhone(String phone) {
		this.phone = phone;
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

	public String getEEO1Class() {
		return EEO1Class;
	}

	public void setEEO1Class(String eEO1Class) {
		EEO1Class = eEO1Class;
	}

	public Date getHireDate() {
		return hireDate;
	}

	public void setHireDate(Date hireDate) {
		this.hireDate = hireDate;
	}

	public Date getReHireDate() {
		return reHireDate;
	}

	public void setReHireDate(Date reHireDate) {
		this.reHireDate = reHireDate;
	}

	public Date getServiceDate() {
		return serviceDate;
	}

	public void setServiceDate(Date serviceDate) {
		this.serviceDate = serviceDate;
	}

	public Date getTermDate() {
		return termDate;
	}

	public void setTermDate(Date termDate) {
		this.termDate = termDate;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getTaxState() {
		return taxState;
	}

	public void setTaxState(String taxState) {
		this.taxState = taxState;
	}

	public String getEligibleForRehire() {
		return eligibleForRehire;
	}

	public void setEligibleForRehire(String eligibleForRehire) {
		this.eligibleForRehire = eligibleForRehire;
	}

	public String getMaritalStatus() {
		return maritalStatus;
	}

	public void setMaritalStatus(String maritalStatus) {
		this.maritalStatus = maritalStatus;
	}

	public Integer getNumberOfAllowances() {
		return NumberOfAllowances;
	}

	public void setNumberOfAllowances(Integer numberOfAllowances) {
		NumberOfAllowances = numberOfAllowances;
	}

	public Integer getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(Integer employeeId) {
		this.employeeId = employeeId;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getEorLoanOutCorpId() {
		return eorLoanOutCorpId;
	}

	public void setEorLoanOutCorpId(Integer eorLoanOutCorpId) {
		this.eorLoanOutCorpId = eorLoanOutCorpId;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getMisc1Info() {
		return misc1Info;
	}

	public void setMisc1Info(String misc1Info) {
		this.misc1Info = misc1Info;
	}

	public String getMisc2Info() {
		return misc2Info;
	}

	public void setMisc2Info(String misc2Info) {
		this.misc2Info = misc2Info;
	}

	public String getMisc3Info() {
		return misc3Info;
	}

	public void setMisc3Info(String misc3Info) {
		this.misc3Info = misc3Info;
	}

	public String getMisc4Info() {
		return misc4Info;
	}

	public void setMisc4Info(String misc4Info) {
		this.misc4Info = misc4Info;
	}

	public String getDepartment() {
		return department;
	}

	public void setDepartment(String department) {
		this.department = department;
	}

	public String getTeamArea() {
		return teamArea;
	}

	public void setTeamArea(String teamArea) {
		this.teamArea = teamArea;
	}

	public String getWtGlPr_Code() {
		return wtGlPr_Code;
	}

	public void setWtGlPr_Code(String wtGlPr_Code) {
		this.wtGlPr_Code = wtGlPr_Code;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public String getPerformanceType() {
		return performanceType;
	}

	public void setPerformanceType(String performanceType) {
		this.performanceType = performanceType;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getCitizenStatus() {
		return citizenStatus;
	}

	public void setCitizenStatus(String citizenStatus) {
		this.citizenStatus = citizenStatus;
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

	public Date getCreatedDatetime() {
		return createdDatetime;
	}

	public void setCreatedDatetime(Date createdDatetime) {
		this.createdDatetime = createdDatetime;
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
