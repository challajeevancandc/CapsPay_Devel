package com.capspay.model.rules;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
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

	@Column(name = "Client_Date_Of_Joining")
	private Date clientDateOfJoining;

	@Column(name = "Current_Hours")
	private Double currentHours;

	@Column(name = "Current_Accrued")
	private Double currentAccrued;

	@Column(name = "Current_Taken")
	private Double currentTaken;

	@Column(name = "Is_Eligible")
	private Integer isEligible;

	@Column(name = "Is_Deleted")
	private Integer isDeleted;

	@Column(name = "Updated_By")
	private Integer updatedBy;

    @Column (name = "Previous_Balance")
	private BigDecimal previousBalance;

}
