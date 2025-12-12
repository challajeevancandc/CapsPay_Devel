package com.capspay.model.rules;

import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

@Entity
@Table(name = "vacation_accrual_employee")
@Setter
@Getter
public class VacationAccrualEmployee implements Serializable {

	private static final long serialVersionUID = -6971822176582448436L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Vacation_Accrual_Employee_Id")
	private Integer vacationAccrualEmployeeId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;

	@Column(name = "Last_Paysheet_Id")
	private BigDecimal lastPaysheetId;

	@Column(name = "Hire_Date")
	private String hireDate;

	@Column(name = "Worked_Hours")
	private Double workedHours;

	@Column(name = "Vacation_Accrued")
	private Double vacationAccrued;

	@Column(name = "Vacation_Taken")
	private Double vacationTaken;

	@Column(name = "Is_Eligible")
	private Integer isEligible;

	@Column(name = "Is_Deleted")
	private Integer isDeleted;

	@Column(name = "Updated_By")
	private Integer updatedBy;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Is_Exclude_From_Calculation")
	private Integer isExcludeFromCalculation;

	@Column(name = "Is_Front_Loaded")
	private Integer isFrontLoaded;

	@Column(name = "Front_Load_Hours")
	private Double frontLoadHours;

	@Transient
	private Date updateDatetime;

	@Transient
	private String updateUser;

    @Column(name = "Is_Per_Pay_Period")
    private Integer isPerPayPeriod;

    @Column(name = "Flat_Units")
    private BigDecimal flatUnits;
}