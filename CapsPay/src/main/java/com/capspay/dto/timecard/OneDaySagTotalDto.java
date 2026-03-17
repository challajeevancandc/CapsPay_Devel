package com.capspay.dto.timecard;

import lombok.Data;

import java.io.Serializable;
import java.math.BigDecimal;

@Data
public class OneDaySagTotalDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private int sortOrder;
	private String keyField;
	private BigDecimal valueField;
	private String account;

	// Comma-separated source record IDs from SP
	private String sourceIds;

	// Source type: GROSS, EXPENSE, OTHER_PAY, TOTAL
	private String sourceType;

	// Individual Tk values (positional, from SP)
	private String tk1Val;
	private String tk2Val;
	private String tk3Val;
	private String tk4Val;
	private String tk5Val;
	private String tk6Val;
	private String tk7Val;
	private String tk8Val;
	private String tk9Val;
	private String tk10Val;

}
