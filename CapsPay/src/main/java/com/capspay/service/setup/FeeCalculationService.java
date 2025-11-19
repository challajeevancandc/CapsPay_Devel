package com.capspay.service.setup;

import java.math.BigDecimal;
import java.util.Date;
import java.util.Optional;

public interface FeeCalculationService {

    /**
     * Get cap amount for a given date only if the fee period exists in the fee group
     *
     * @param date Date to check
     * @param feeGroupId Fee group ID to validate against
     * @return Optional containing cap amount if found and valid, empty otherwise
     * @throws IllegalArgumentException if date or feeGroupId is null
     */
    Optional<BigDecimal> getCapAmountByDateAndFeeGroup(Long BatchId, Integer clientId, Integer feeGroupId);
}
