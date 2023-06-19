package com.capspay.model.eor;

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
@Table(name = "Eo_Eor_Employee_W4_Fed")
public class EorEmployeeW4Federal implements Serializable {

	private static final long serialVersionUID = 4040516980615047857L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_W4_Fed_Id")
	private Long eorEmployeeW4FederalId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer w4FedEorEmployeeId;
	
	@Column(name = "Filing_Status")
	private String w4FederalFilingStatus;
	
	@Column(name = "Effective_Date")
	private String w4FederalEffectiveDate;
	
	@Column(name = "Num_Allowances")
	private Integer w4FederalNumAllowances;
	
	@Column(name = "Additional_Wh")
	private BigDecimal w4FederalAdditionalWh;
	
	@Column(name = "Is_Fwt_Exempt")
	private Integer w4FederalIsFwtExempt;
	
	@Column(name = "Exempt_Expiry")
	private String w4FederalExemptExpiry;
	
	@Column(name = "Is_Sui_Res_State")
	private Integer w4FederalIsSuiResState;
	
	@Column(name = "Is_Specify_Sui_State")
	private Integer w4FederalIsSpecifySuiState;
	
	@Column(name = "Sui_State")
	private String w4FederalSuiState;
	
	@Column(name = "Is_Irs_Status_Lock")
	private Integer w4FederalIsIrsStatusLock;
	
	@Column(name = "Is_Deleted")
	private Integer w4FederalDeleted;
	
	@Column(name = "Update_Count")
	private Integer w4FederalUpdateCount;

	@Column(name = "Created_On")
	private Date w4FederalCreateDatetime;
	
	@Column(name = "Updated_On")
	private Date w4FederalUpdateDatetime;
	
	@Column(name = "Updated_By")
	private Integer w4FederalUpdateUser;
	
	@Column(name = "Is_Latest")
	private Integer w4FederalIsLatest;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	public Long getEorEmployeeW4FederalId() {
		return eorEmployeeW4FederalId;
	}

	public void setEorEmployeeW4FederalId(Long eorEmployeeW4FederalId) {
		this.eorEmployeeW4FederalId = eorEmployeeW4FederalId;
	}

	public Integer getW4FedEorEmployeeId() {
		return w4FedEorEmployeeId;
	}

	public void setW4FedEorEmployeeId(Integer w4FedEorEmployeeId) {
		this.w4FedEorEmployeeId = w4FedEorEmployeeId;
	}

	public String getW4FederalFilingStatus() {
		return w4FederalFilingStatus;
	}

	public void setW4FederalFilingStatus(String w4FederalFilingStatus) {
		this.w4FederalFilingStatus = w4FederalFilingStatus;
	}

	public String getW4FederalEffectiveDate() {
		return w4FederalEffectiveDate;
	}

	public void setW4FederalEffectiveDate(String w4FederalEffectiveDate) {
		this.w4FederalEffectiveDate = w4FederalEffectiveDate;
	}

	public Integer getW4FederalNumAllowances() {
		return w4FederalNumAllowances;
	}

	public void setW4FederalNumAllowances(Integer w4FederalNumAllowances) {
		this.w4FederalNumAllowances = w4FederalNumAllowances;
	}

	public BigDecimal getW4FederalAdditionalWh() {
		return w4FederalAdditionalWh;
	}

	public void setW4FederalAdditionalWh(BigDecimal w4FederalAdditionalWh) {
		this.w4FederalAdditionalWh = w4FederalAdditionalWh;
	}

	public Integer getW4FederalIsFwtExempt() {
		return w4FederalIsFwtExempt;
	}

	public void setW4FederalIsFwtExempt(Integer w4FederalIsFwtExempt) {
		this.w4FederalIsFwtExempt = w4FederalIsFwtExempt;
	}

	public String getW4FederalExemptExpiry() {
		return w4FederalExemptExpiry;
	}

	public void setW4FederalExemptExpiry(String w4FederalExemptExpiry) {
		this.w4FederalExemptExpiry = w4FederalExemptExpiry;
	}

	public Integer getW4FederalIsSuiResState() {
		return w4FederalIsSuiResState;
	}

	public void setW4FederalIsSuiResState(Integer w4FederalIsSuiResState) {
		this.w4FederalIsSuiResState = w4FederalIsSuiResState;
	}

	public Integer getW4FederalIsSpecifySuiState() {
		return w4FederalIsSpecifySuiState;
	}

	public void setW4FederalIsSpecifySuiState(Integer w4FederalIsSpecifySuiState) {
		this.w4FederalIsSpecifySuiState = w4FederalIsSpecifySuiState;
	}

	public String getW4FederalSuiState() {
		return w4FederalSuiState;
	}

	public void setW4FederalSuiState(String w4FederalSuiState) {
		this.w4FederalSuiState = w4FederalSuiState;
	}

	public Integer getW4FederalIsIrsStatusLock() {
		return w4FederalIsIrsStatusLock;
	}

	public void setW4FederalIsIrsStatusLock(Integer w4FederalIsIrsStatusLock) {
		this.w4FederalIsIrsStatusLock = w4FederalIsIrsStatusLock;
	}

	public Integer getW4FederalDeleted() {
		return w4FederalDeleted;
	}

	public void setW4FederalDeleted(Integer w4FederalDeleted) {
		this.w4FederalDeleted = w4FederalDeleted;
	}

	public Integer getW4FederalUpdateCount() {
		return w4FederalUpdateCount;
	}

	public void setW4FederalUpdateCount(Integer w4FederalUpdateCount) {
		this.w4FederalUpdateCount = w4FederalUpdateCount;
	}

	public Date getW4FederalCreateDatetime() {
		return w4FederalCreateDatetime;
	}

	public void setW4FederalCreateDatetime(Date w4FederalCreateDatetime) {
		this.w4FederalCreateDatetime = w4FederalCreateDatetime;
	}

	public Date getW4FederalUpdateDatetime() {
		return w4FederalUpdateDatetime;
	}

	public void setW4FederalUpdateDatetime(Date w4FederalUpdateDatetime) {
		this.w4FederalUpdateDatetime = w4FederalUpdateDatetime;
	}

	public Integer getW4FederalUpdateUser() {
		return w4FederalUpdateUser;
	}

	public void setW4FederalUpdateUser(Integer w4FederalUpdateUser) {
		this.w4FederalUpdateUser = w4FederalUpdateUser;
	}

	public Integer getW4FederalIsLatest() {
		return w4FederalIsLatest;
	}

	public void setW4FederalIsLatest(Integer w4FederalIsLatest) {
		this.w4FederalIsLatest = w4FederalIsLatest;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}
}