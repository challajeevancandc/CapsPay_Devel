package com.capspay.model.rules;

import lombok.Data;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;
@Entity
@Table(name = "Vacation_Accrual")
@Data
public class VacationAccrual implements Serializable {

	private static final long serialVersionUID = -6971822176582448436L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Vacation_Accrual_Id")
	private Integer vacationAccrualId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Wait_Period")
	private Integer waitPeriod;

	@Column(name = "Band1_Duration")
	private Integer band1Duration;

	@Column(name = "Band1_Accrual_Hours")
	private Integer band1AccrualHours;

	@Column(name = "Band1_Max_Accrual_Hours")
	private Integer band1MaxAccrualHours;

	@Column(name = "Band2_Duration")
	private Integer band2Duration;

	@Column(name = "Band2_Accrual_Hours")
	private Integer band2AccrualHours;

	@Column(name = "Band2_Max_Accrual_Hours")
	private Integer band2MaxAccrualHours;

	@Column(name = "Band3_Duration")
	private Integer band3Duration;

	@Column(name = "Band3_Accrual_Hours")
	private Integer band3AccrualHours;

	@Column(name = "Band3_Max_Accrual_Hours")
	private Integer band3MaxAccrualHours;

	@Column(name = "Band4_Duration")
	private Integer band4Duration;

	@Column(name = "Band4_Accrual_Hours")
	private Integer band4AccrualHours;

	@Column(name = "Band4_Max_Accrual_Hours")
	private Integer band4MaxAccrualHours;

	@Column(name = "Is_Deleted")
	private Integer isDeleted;

	@Column(name = "Updated_By")
	private Integer updatedBy;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Is_Active")
	private Integer isActive;

	@Column(name = "Band1_Accrual_Rate")
	private Double band1AccrualRate;

	@Column(name = "Band2_Accrual_Rate")
	private Double band2AccrualRate;

	@Column(name = "Band3_Accrual_Rate")
	private Double band3AccrualRate;

	@Column(name = "Band4_Accrual_Rate")
	private Double band4AccrualRate;

	@Column(name = "Valid_From")
	@Transient
	private Date updateDatetime;

    @Transient
	private String updateUser;

	@Column(name = "Is_Override")
	private Integer isOverride;

	@Column(name = "Band1_Override_Accrual_Rate")
	private Double band1OverrideAccrualRate;

	@Column(name = "Band2_Override_Accrual_Rate")
	private Double band2OverrideAccrualRate;

	@Column(name = "Band3_Override_Accrual_Rate")
	private Double band3OverrideAccrualRate;

	@Column(name = "Band4_Override_Accrual_Rate")
	private Double band4OverrideAccrualRate;

	@Column(name = "Band5_Duration")
	private Integer band5Duration;

	@Column(name = "Band5_Accrual_Hours")
	private Integer band5AccrualHours;

	@Column(name = "Band5_Max_Accrual_Hours")
	private Integer band5MaxAccrualHours;

	@Column(name = "Band5_Accrual_Rate")
	private Double band5AccrualRate;

	@Column(name = "Band5_Override_Accrual_Rate")
	private Double band5OverrideAccrualRate;
}
