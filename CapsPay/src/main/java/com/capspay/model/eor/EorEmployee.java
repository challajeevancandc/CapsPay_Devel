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

/**
 * @author JGosala
 * 
 */
@Entity
@Table(name = "Eo_Eor_Employee")
public class EorEmployee implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = -2989013646969405374L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;

	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "Employee_Type_Id")
	private Integer employeeTypeId;

	@Column(name = "Eor_Loan_Out_Corp_Id")
	private Integer eorLoadOutCorpId;

	@Column(name = "Pay_Frequency")
	private String payFrequency;

	@Column(name = "Eor_Hire_Date")
	private Date eorHireDate;

	@Column(name = "Is_Pay_To_Agent")
	private boolean isPayToAgent;

	@Column(name = "Is_Direct_Deposit")
	private boolean isDirectDeposit;

	@Column(name = "Is_Expense_On_Sep_Check")
	private boolean isExpenseOnSepCheck;

	@Column(name = "Agent_Id")
	private Integer agentId;

	@Column(name = "Agent_Commission")
	private BigDecimal agentCommission;

	@Column(name = "Term_Date")
	private Date termDate;

	@Column(name = "Warning_Message")
	private String warningMessage;

	@Column(name = "Check_Memo")
	private String checkMemo;

	@Column(name = "Is_Deleted")
	private boolean isDeleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On")
	private Date createdOn;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
	private Integer updatedBy;

	@Column(name = "Eor_Employee_Master_Id")
	private Integer eorEmployeeMasterId;
}
