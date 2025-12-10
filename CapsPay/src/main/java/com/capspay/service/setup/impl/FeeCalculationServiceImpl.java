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
import org.apache.commons.lang3.ObjectUtils;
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
    public Optional<BigDecimal> getFeePeriodCapAmount(Long batchId, Integer clientId, Integer feeTypeId) {
        try {
            commonDao.saveAPILog("getCapAmount", "INVOICE", "reviewing getCapAmount " + batchId + ", " + clientId + " ," + feeTypeId, null);
            // Validate required parameters
            Objects.requireNonNull(batchId, "Batch ID cannot be null");
            Objects.requireNonNull(clientId, "Client ID cannot be null");
            Objects.requireNonNull(feeTypeId, "Fee type ID cannot be null");

            // Validate client has this fee type configured
            if (!isClientFeeConfiguredAsDefault(clientId, feeTypeId)) {
                commonDao.saveAPILog("getCapAmount", "INVOICE", "client fee not set as default: client:" + clientId +" feeTypeId: " + feeTypeId, null);
                return Optional.empty();
            }

            // Validate fee type group exists and is active
            FeeTypeGroupDto feeTypeGroup = feeTypeGroupService.getFeeTypeGroupByFeeTypeId(feeTypeId);
            if (!isValidFeeTypeGroup(feeTypeGroup)) {
                commonDao.saveAPILog("getCapAmount", "INVOICE", "unable to find active fee type group for feeTypeId: " + feeTypeId, null);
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
     * Validates that the client has the specified fee type configured as default
     */
    private boolean isClientFeeConfiguredAsDefault(Integer clientId, Integer feeTypeId) {
        try {
            ClientFeesDto clientFee = clientFeesService.getClientFeeByClientIdAndFeeTypeId(clientId, feeTypeId);
            if (clientFee == null) {
                commonDao.saveAPILog("getCapAmount", "INVOICE", "unable to find client fee with values " + clientId + " , " + feeTypeId, null);
                return false;
            }
            return clientFee.getIsDefault() == 1;
        } catch (Exception e) {
            commonDao.saveAPILog("getCapAmount", "INVOICE", "error client fee " + clientId + " , " + feeTypeId + " : " + ExceptionUtils.getStackTrace(e), null);
            return false;
        }
    }

    /**
     * Validates that the fee type group exists and is not deleted
     */
    private boolean isValidFeeTypeGroup(FeeTypeGroupDto feeTypeGroup) {
        if (feeTypeGroup == null) {
            return false;
        }
        Integer deletedFlag = ObjectUtils.defaultIfNull(feeTypeGroup.getDeleted(), 0);
        return deletedFlag != 1;
    }

    /**
     * Retrieves and parses the arrival date from the batch
     */
    private Optional<Date> parseBatchArrivalDate(Long batchId) {
        try {
            Batch batch = batchService.getBatchById(batchId);
            String arrivalDate = batch.getArrivalDate();

            if (arrivalDate == null || arrivalDate.trim().isEmpty()) {
                commonDao.saveAPILog("getCapAmount", "INVOICE", "unable to batch arrival date for batch id" + batchId, null);
                return Optional.empty();
            }

            SimpleDateFormat dateFormat = new SimpleDateFormat(DATE_FORMAT_PATTERN);
            return Optional.of(dateFormat.parse(arrivalDate));
        } catch (ParseException e) {
            commonDao.saveAPILog("getCapAmount", "INVOICE", "error parsing date for batch id " + batchId + " : " + ExceptionUtils.getStackTrace(e), null);
            return Optional.empty();
        } catch (Exception e) {
            commonDao.saveAPILog("getCapAmount", "INVOICE", "error getting date for batch id " + batchId + " : " + ExceptionUtils.getStackTrace(e), null);
            return Optional.empty();
        }
    }
}
