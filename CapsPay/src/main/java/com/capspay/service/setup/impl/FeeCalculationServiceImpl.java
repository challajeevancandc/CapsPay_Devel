package com.capspay.service.setup.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.client.ClientFeesDto;
import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.model.projects.Batch;
import com.capspay.service.client.ClientFeesService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.setup.FeeCalculationService;
import com.capspay.service.setup.FeePeriodService;
import com.capspay.service.setup.FeeTypeGroupService;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Objects;
import java.util.Optional;

@Service
public class FeeCalculationServiceImpl implements FeeCalculationService {

    private static final Logger logger = LoggerFactory.getLogger(FeeCalculationServiceImpl.class);
    private static final String DATE_FORMAT_PATTERN = "yyyy-MM-dd HH:mm:ss.SSS";

    private final FeePeriodService feePeriodService;
    private final FeeTypeGroupService feeTypeGroupService;
    private final ClientFeesService clientFeesService;
    private final BatchService batchService;
    private final CommonDao commonDao;

    public FeeCalculationServiceImpl(FeePeriodService feePeriodService, FeeTypeGroupService feeTypeGroupService, ClientFeesService clientFeesService, BatchService batchService, CommonDao commonDao) {
        this.feePeriodService = feePeriodService;
        this.feeTypeGroupService = feeTypeGroupService;
        this.clientFeesService = clientFeesService;
        this.batchService = batchService;
        this.commonDao = commonDao;
    }

    @Override
    public Optional<BigDecimal> getCapAmount(Long batchId, Integer clientId, Integer feeTypeId) {
        try {
            // Validate required parameters
            Objects.requireNonNull(batchId, "Batch ID cannot be null");
            Objects.requireNonNull(clientId, "Client ID cannot be null");
            Objects.requireNonNull(feeTypeId, "Fee type ID cannot be null");

            // Validate client has this fee type configured
            if (!isClientFeeConfigured(clientId, feeTypeId)) {
                return Optional.empty();
            }

            // Validate fee type group exists
            FeeTypeGroupDto feeTypeGroup = feeTypeGroupService.getFeeTypeGroupByFeeTypeId(feeTypeId);
            if (feeTypeGroup == null) {
                logger.warn("Fee type group not found for feeTypeId: {}", feeTypeId);
                return Optional.empty();
            }

            // Parse batch arrival date and return cap amount for the fee period
            Optional<BigDecimal> capAmount = parseBatchArrivalDate(batchId)
                    .flatMap(feePeriodService::getFeePeriodByDate)
                    .map(FeePeriodDto::getCapAmount);
            capAmount.ifPresent(bigDecimal -> commonDao.saveAPILog("getCapAmount", "INVOICE", "cap amount: " + bigDecimal.toString(), null));
            return capAmount;
        } catch (Exception e) {
            commonDao.saveAPILog("getCapAmount", "INVOICE", "error getting cap amount " + ExceptionUtils.getStackTrace(e), null);
            return Optional.empty();
        }
    }

    /**
     * Validates that the client has the specified fee type configured
     */
    private boolean isClientFeeConfigured(Integer clientId, Integer feeTypeId) {
        try {
            ClientFeesDto clientFee = clientFeesService.getClientFeeByClientIdAndFeeTypeId(clientId, feeTypeId);
            if (clientFee == null) {
                logger.warn("Client fee not found for clientId: {} and feeTypeId: {}", clientId, feeTypeId);
                return false;
            }
            return true;
        } catch (Exception e) {
            logger.warn("Client fee not found for clientId: {} and feeTypeId: {}. Error: {}",
                    clientId, feeTypeId, e.getMessage());
            return false;
        }
    }

    /**
     * Retrieves and parses the arrival date from the batch
     */
    private Optional<Date> parseBatchArrivalDate(Long batchId) {
        try {
            Batch batch = batchService.getBatchById(batchId);
            String arrivalDate = batch.getArrivalDate();

            if (arrivalDate == null || arrivalDate.trim().isEmpty()) {
                logger.error("Arrival date is null or empty for batchId: {}", batchId);
                return Optional.empty();
            }

            SimpleDateFormat dateFormat = new SimpleDateFormat(DATE_FORMAT_PATTERN);
            return Optional.of(dateFormat.parse(arrivalDate));
        } catch (ParseException e) {
            logger.error("Failed to parse arrival date for batchId: {}", batchId, e);
            return Optional.empty();
        } catch (Exception e) {
            logger.error("Failed to retrieve batch for batchId: {}", batchId, e);
            return Optional.empty();
        }
    }
}
