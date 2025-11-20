package com.capspay.dto.setup;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import javax.validation.constraints.NotNull;
import java.util.List;

/**
 * Request DTO for synchronizing fee type groups
 * Includes the list of fee type IDs and audit information (user ID)
 *
 * @author CAPSPay
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class SyncFeeTypeGroupsRequest {

    /**
     * List of fee type IDs to synchronize
     * Can be null or empty to soft-delete all groups
     */
    private List<Integer> feeTypeIds;

    /**
     * User ID of the user making the request
     * Used for audit fields (createUser/updateUser)
     */
    @NotNull(message = "User ID is required")
    private Integer userId;
}

