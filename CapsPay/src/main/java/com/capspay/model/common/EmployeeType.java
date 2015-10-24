package com.capspay.model.common;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * model for EmployeeType
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "aa_employee_type")
public class EmployeeType implements Serializable {

	private static final long serialVersionUID = -3732182883868934867L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idemployee_type")
	private Long employeeTypeId;
	
	@Column(name = "employee_type")
	private String employeeType;
	
	@Column(name = "description")
	private String employeeTypeDescription;
	
	@Column(name = "is_corp")
	private Integer isCorporation;
	
	@Column(name = "exempt_fwt")
	private Integer exemptFwt;
	
	@Column(name = "exempt_swt")
	private Integer exemptSwt;
	
	@Column(name = "exempt_lwt")
	private Integer exemptLwt;
	
	@Column(name = "exempt_fica")
	private Integer exemptFica;
	
	@Column(name = "exempt_medi")
	private Integer exemptMedi;
	
	@Column(name = "exempt_futa")
	private Integer exemptFuta;
	
	@Column(name = "exempt_suta")
	private Integer exemptSuta;
	
	@Column(name = "exempt_sdi")
	private Integer exemptSdi;
	
	@Column(name = "symmetry_nra")
	private Integer symmetryNra;
	
	@Column(name = "allow_fed_w4_override")
	private Integer allowFedW4Override;
	
	@Column(name = "display_order")
	private Integer displayOrder;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
}
