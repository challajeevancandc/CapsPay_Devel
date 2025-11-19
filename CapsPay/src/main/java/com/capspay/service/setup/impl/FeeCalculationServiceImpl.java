package com.capspay.service.setup.impl;

import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.model.projects.Batch;
import com.capspay.service.client.ClientFeesService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.setup.FeeCalculationService;
import com.capspay.service.setup.FeePeriodService;
import com.capspay.service.setup.FeeTypeGroupService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Optional;

@Service
public class FeeCalculationServiceImpl implements FeeCalculationService {

    private static final Logger logger = LoggerFactory.getLogger(FeeCalculationServiceImpl.class);
    private static final String DATE_FORMAT_PATTERN = "yyyy-MM-dd HH:mm:ss.SSS";

    private final FeePeriodService feePeriodService;
    private final FeeTypeGroupService feeTypeGroupService;
    private final ClientFeesService clientFeesService;
    private final BatchService batchService;

    public FeeCalculationServiceImpl(FeePeriodService feePeriodService, FeeTypeGroupService feeTypeGroupService, ClientFeesService clientFeesService, BatchService batchService) {
        this.feePeriodService = feePeriodService;
        this.feeTypeGroupService = feeTypeGroupService;
        this.clientFeesService = clientFeesService;
        this.batchService = batchService;
    }

    @Override
    public Optional<BigDecimal> getCapAmountByDateAndFeeGroup(Long batchId, Integer clientId, Integer feeTypeId) {
        if (batchId == null) {
            throw new IllegalArgumentException("Batch ID cannot be null");
        }
        if (clientId == null) {
            throw new IllegalArgumentException("Client ID cannot be null");
        }
        if (feeTypeId == null) {
            throw new IllegalArgumentException("Fee type ID cannot be null");
        }

        // Validate that the client has this fee type configured
        try {
            clientFeesService.getClientFeeByClientIdAndFeeTypeId(clientId, feeTypeId);
        } catch (Exception e) {
            logger.warn("Client fee not found for clientId: {} and feeTypeId: {}. Error: {}",
                    clientId, feeTypeId, e.getMessage());
            return Optional.empty();
        }

        // Get the fee type group for the given fee type
        FeeTypeGroupDto feeTypeGroupDto = feeTypeGroupService.getFeeTypeGroupByFeeTypeId(feeTypeId);
        if (feeTypeGroupDto == null) {
            logger.warn("Fee type group not found for feeTypeId: {}", feeTypeId);
            return Optional.empty();
        }

        // Get the batch by ID
        Batch batch;
        try {
            batch = batchService.getBatchById(batchId);
        } catch (Exception e) {
            logger.error("Failed to retrieve batch for batchId: {}", batchId, e);
            return Optional.empty();
        }

        // Validate arrival date exists
        if (batch.getArrivalDate() == null || batch.getArrivalDate().trim().isEmpty()) {
            logger.error("Arrival date is null or empty for batchId: {}", batchId);
            return Optional.empty();
        }

        // Parse the arrival date
        Date date;
        try {
            SimpleDateFormat dateFormat = new SimpleDateFormat(DATE_FORMAT_PATTERN);
            date = dateFormat.parse(batch.getArrivalDate());
        } catch (ParseException e) {
            logger.error("Failed to parse arrival date: {} for batchId: {}",
                    batch.getArrivalDate(), batchId, e);
            return Optional.empty();
        }

        // Return the cap amount
        return feePeriodService.getFeePeriodByDate(date).map(FeePeriodDto::getCapAmount);
    }
}
