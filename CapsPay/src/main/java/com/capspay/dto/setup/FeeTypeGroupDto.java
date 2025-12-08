package com.capspay.dto.setup;

import lombok.Data;

import java.io.Serializable;
import java.util.Date;

/**
 * DTO for FeeTypeGroup entity
 *
 * @author CAPSPay
 */
@Data
public class FeeTypeGroupDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer feeTypeGroupId;
	private Integer feeTypeId;
    private String feeType;
    private String description;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Integer createUser;
	private Date updateDatetime;
	private Integer updateUser;

}

