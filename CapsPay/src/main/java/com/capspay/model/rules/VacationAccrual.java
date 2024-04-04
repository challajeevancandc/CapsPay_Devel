package com.capspay.model.rules;

import lombok.Data;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;
@Entity
@Table(name = "Vacation_Accural")
@Data
public class VacationAccrual implements Serializable {

	private static final long serialVersionUID = -6971822176582448436L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Vacation_Accural_Id")
	private Integer vacationAccuralId;

	@Column(name = "Wait_Period")
	private Integer waitPeriod;

	@Column(name = "Duration")
	private Integer duration;

	@Column(name = "Band")
	private Integer band;

	@Column(name = "Client_Id")
	private Integer ClientId;

	@Column(name = "Accural_Hours")
	private Integer accuralHours;

	@Column(name = "Max_Accural_Hours")
	private Integer maxAccuralHours;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Updated_By")
	private Integer updatedBy;

}
