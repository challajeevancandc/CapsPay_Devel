package com.capspay.service.setup;

import java.math.BigDecimal;
import java.util.Optional;

public interface FeeCalculationService {

    /**
     * Get cap amount for a given date only if the fee period exists in the fee group
     *
     * @param batchId
     * @param clientId
     * @param feeTypeId
     * @return Optional containing cap amount if found and valid, empty otherwise
     * @throws IllegalArgumentException if date or feeGroupId is null
     */
    Optional<BigDecimal> getFeePeriodCapAmount(Long batchId, Integer clientId, Integer feeTypeId);
}
