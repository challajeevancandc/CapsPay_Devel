package com.capspay.model.system;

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
@Table(name = "pr_tax_non_symmetry")
public class NonSymmetryTax implements Serializable {
	
	private static final long serialVersionUID = 6645214309684350773L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idtax_non_symmetry")
	private Long nonSymmetryTaxId;
	
	@Column(name = "idTax_type")
	private Long taxTypeId;
	
	@Column(name = "idTax_type_to_replace")
	private Long taxTypeToReplaceId;
	
	@Column(name = "idEor")
	private Long eorId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "is_all_employee_types_except_corps")
	private int isAllEmployeeTypesExceptCorp = 0;
	
	@Column(name = "idemployee_type")
	private Long employeTypeId;

	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "calc_on")
	private String calculatedOn;
	
	@Column(name = "calc_by")
	private String calculatedBy;
	
	@Column(name = "is_flat")
	private int isFlat = 0;
	
	@Column(name = "is_eor_tax")
	private int isEorTax = 0;
	
	@Column(name = "is_billing_tax")
	private int isBillingTax = 0;
	
	@Column(name = "is_exclude_client")
	private int isExcludeClient = 0;
	
	@Column(name = "tax_rate")
	private BigDecimal taxRate;
	
	@Column(name = "wage_min_d")
	private BigDecimal wageMinimumDay;
	
	@Column(name = "wage_min_w")
	private BigDecimal wageMinimumWeek;
	
	@Column(name = "wage_min_bw")
	private BigDecimal wageMinimumByWeekly;
	
	@Column(name = "wage_min_sm")
	private BigDecimal wageMinimumSemiMonthly;
	
	@Column(name = "wage_min_m")
	private BigDecimal wageMinimumMonthly;
	
	@Column(name = "wage_min_q")
	private BigDecimal wageMinimumQuarterly;
	
	@Column(name = "wage_min_sa")
	private BigDecimal wageMinimumSemiAnnual;
	
	@Column(name = "wage_min_a")
	private BigDecimal wageMinimumAnnual;
	
	@Column(name = "wage_base_d")
	private BigDecimal wageBaseDay;
	
	@Column(name = "wage_base_w")
	private BigDecimal wageBaseWeek;
	
	@Column(name = "wage_base_bw")
	private BigDecimal wageBaseByWeekly;
	
	@Column(name = "wage_base_sm")
	private BigDecimal wageBaseSemiMonthly;
	
	@Column(name = "wage_base_m")
	private BigDecimal wageBaseMonthly;
	
	@Column(name = "wage_base_q")
	private BigDecimal wageBaseQuarterly;
	
	@Column(name = "wage_base_sa")
	private BigDecimal wageBaseSemiAnnual;
	
	@Column(name = "wage_base_a")
	private BigDecimal wageBaseAnnual;
	
	@Column(name = "is_based_on_location")
	private int isBasedOnLocation = 0;
	
	@Column(name = "is_credit_FWT")
	private int isCreditFWT = 0;
	
	@Column(name = "is_replace_other_local_tax")
	private int isReplaceOtherLocalTax = 0;
	
	@Column(name = "country")
	private String country = "US";//Default
	
	@Column(name = "state")
	private String state = "";
	
	@Column(name = "wcomp_type_code")
	private String workersCompTypeCode;
	
	@Column(name = "exclude_wcomp_type_code")
	private String excludeWorkerscompTypeCode;
	
	@Column(name = "is_active")
	private int isActive = 1;//Default
	
	@Column(name = "Deleted")
	private int deleted = 0;
	
	@Column(name = "update_count")
	private int updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date(); 
	
	@Column(name = "update_user")
	private Integer updateUser = 0;

}
