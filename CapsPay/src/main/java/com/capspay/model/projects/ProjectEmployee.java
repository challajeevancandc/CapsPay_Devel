package com.capspay.model.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ProjectEmployee implements Serializable {

	private static final long serialVersionUID = -5991817574137421511L;

	private Long projectEmployeeId;
	private Long projectId;
	private Long employeeId;
	private Long contractId;
	private Long contractUnionId;
	private Long contractUnionScheduleId;
	private Long hireLocationId;
	private String workersCompensationType;
	private Integer isOnProducerWeek;
	private Integer isOvertimeExempt;
	private Integer isRestrictTo8PerDay;
	private Integer isAllowPayBelowScale;
	private BigDecimal accrualPaidUnworkedHol;
	private String amDepartment;
	private String cardNumber;
	private Integer isActive;
	private Integer isPayExpenseSepCheck;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;
}
