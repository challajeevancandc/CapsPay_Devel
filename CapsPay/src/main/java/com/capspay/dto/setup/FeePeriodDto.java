package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.validation.constraints.DecimalMin;
import javax.validation.constraints.NotNull;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

/**
 * DTO for FeePeriod entity
 * Includes JSR-303 Bean Validation annotations for declarative validation
 *
 * @author CAPSPay
 */
@Data
public class FeePeriodDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer feePeriodId;

	@NotNull(message = "Start date is required")
	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
	private Date startDate;

	@NotNull(message = "End date is required")
	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
	private Date endDate;

	@NotNull(message = "Cap amount is required")
	@DecimalMin(value = "0.0", message = "Cap amount must be non-negative")
	private BigDecimal capAmount;

	private Integer deleted = 0;

	private Integer updateCount = 0;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss")
	private Date createDatetime;

	private Integer createUser;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss")
	private Date updateDatetime;

	private Integer updateUser;

}

