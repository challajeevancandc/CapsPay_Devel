package com.capspay.controller.eor;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.AdjustmentBatchComboDto;
import com.capspay.dto.eor.VoidAdjustmentDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.service.eor.VoidAdjustmentService;
import com.capspay.utils.ResponseList;

@RestController
public class VoidAdjustmentController extends ErrorHandlingController{
	
	private static final Logger logger = LoggerFactory.getLogger(VoidAdjustmentController.class);
	
	@Autowired
	VoidAdjustmentService voidAdjustmentService;
	
	@RequestMapping(value = "/voidAdjustmentController/getVoidAdjustmentList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
			ResponseList<List<VoidAdjustmentDto>> getVoidAdjustmentList(Integer eorEmployeeId, Integer clientId,
					Integer projectId, Integer officeId, Integer bankId, Long invoiceGroupIdFrom, Long invoiceGroupIdTo,
					Long batchIdFrom, Long batchIdTo, Integer checkNumberFrom, Integer checkNumberTo,
					String payDateFrom, String payDateTo, Integer isReIssuechecks, Integer startIndex, Integer pageSize)
					throws Exception {
		logger.info("VoidAdjustmentController -> getVoidAdjustmentList");
		Integer totalRecords = 0;
		try {
			payDateFrom = escapeHtml(payDateFrom);
			payDateTo = escapeHtml(payDateTo);
			List<VoidAdjustmentDto> voidAdjustmentList = this.voidAdjustmentService.getVoidAdjustmentList(eorEmployeeId, clientId, projectId, officeId, bankId, invoiceGroupIdFrom, invoiceGroupIdTo, batchIdFrom, batchIdTo, checkNumberFrom, checkNumberTo, payDateFrom, payDateTo, isReIssuechecks, startIndex, pageSize);
			VoidAdjustmentDto voidAdjustmentDto = new VoidAdjustmentDto();
//			Integer totalRecords = this.voidAdjustmentService.getVoidAdjustmentListTotalCount(eorEmployeeId, clientId, projectId, officeId, bankId, invoiceGroupIdFrom, invoiceGroupIdTo, batchIdFrom, batchIdTo, checkNumberFrom, checkNumberTo, payDateFrom, payDateTo, isReIssuechecks);
//			ResponseList<List<VoidAdjustmentDto>> response = new ResponseList<List<VoidAdjustmentDto>>(voidAdjustmentList, totalRecords, true);
			voidAdjustmentDto = voidAdjustmentList.get(voidAdjustmentList.size() - 1);
			voidAdjustmentList.remove(voidAdjustmentList.size() - 1);
			totalRecords = voidAdjustmentDto.getOffsetRecordCount();
			ResponseList<List<VoidAdjustmentDto>> responseTimecardList = new ResponseList<List<VoidAdjustmentDto>>(voidAdjustmentList, totalRecords, true);
			return responseTimecardList;
		} catch (Exception e) {
			return new ResponseList<List<VoidAdjustmentDto>>(null, 0, false);
		}
	}
	
	@RequestMapping(value = "/voidAdjustmentController/getAdjustmentBatchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<AdjustmentBatchComboDto> getAdjustmentBatchList(Integer projectId) throws Exception {
		logger.info("VoidAdjustmentController -> getAdjustmentBatchList");
		return this.voidAdjustmentService.getAdjustmentBatchList(projectId);
	}

	@RequestMapping(value = "/voidAdjustmentController/performWageMove", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	String performWageMove(String paySheetId, Integer userId, String adjustmentType, String batchNotes, String customerNotes, Integer targetEorEmployeeId, String targetSns) throws Exception {
		logger.info("VoidAdjustmentController -> performWageMove");
		paySheetId = escapeHtml(paySheetId);
		adjustmentType = escapeHtml(adjustmentType);
		targetSns = escapeHtml(targetSns);
		batchNotes = escapeHtml(batchNotes);
		customerNotes = escapeHtml(customerNotes);
		batchNotes = unescapeHtml(batchNotes);
		customerNotes = unescapeHtml(customerNotes);
		return voidAdjustmentService.performWageMove(paySheetId, userId, batchNotes, adjustmentType, customerNotes, targetEorEmployeeId, targetSns);
	}
	
	@RequestMapping(value = "/voidAdjustmentController/performWrongEmployee", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	String performWrongEmployee(Long batchId, String paySheetId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4,
			Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isForceGarnishmentsRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isNetReturned, String voidType, String batchNotes, String customerNotes, Integer targetEorEmployeeId, String targetSns, Integer isPensionAdjustment, String adjustmentReason) throws Exception {
		logger.info("VoidAdjustmentController -> performWrongEmployee");
		String message = null;
		message = voidAdjustmentService.validatePensionAdjustments(batchId, isPensionAdjustment);
		if (message == null) {
			voidAdjustmentService.performWrongEmployee(batchId, paySheetId, userId, isNegativeOnly, negativeType, adjustmentType, isUseOriginalResidentGeoCode, isUseOriginalFederalStateW4, isRefundOriginalFees, isForceMtfRefund, isForceGarnishmentsRefund, isReduceFwtToAvoidRecoup, isReduceSwtToAvoidRecoup, isNetReturned, voidType, batchNotes, customerNotes, targetEorEmployeeId, targetSns, isPensionAdjustment, adjustmentReason);
		}
		return message;
	}
	
	@RequestMapping(value = "/voidAdjustmentController/performVoidAdjustment", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
			String performVoidAdjustment(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly,
					String negativeType, String adjustmentType, Integer isForceGarnishmentsRefund,
					Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4,
					Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup,
					Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId,
					String targetSns, String voidType, String batchNotes, String customerNotes, Integer isPensionAdjustment, Integer isDoNotReCalculateEmployerTaxes,
					Integer isDoNotReCalculateEmployeeTaxes, Integer isDoNotReCalculateWorkersComp, Integer isDoNotReCalculateHandlingFees, String adjustmentReason) throws Exception {
		
		logger.info("VoidAdjustmentController -> performVoidAdjustment");
		paySheetIds = escapeHtml(paySheetIds);
		negativeType = escapeHtml(negativeType);
		adjustmentType = escapeHtml(adjustmentType);
		targetSns = escapeHtml(targetSns);
		voidType = escapeHtml(voidType);
		batchNotes = escapeHtml(batchNotes);
		customerNotes = escapeHtml(customerNotes);
		batchNotes = unescapeHtml(batchNotes);
		customerNotes = unescapeHtml(customerNotes);
		adjustmentReason = escapeHtml(adjustmentReason);
		String message = null;
		message = voidAdjustmentService.validatePensionAdjustments(batchId, isPensionAdjustment);
		if (message == null) {
			message = this.voidAdjustmentService.performVoidAdjustment(paySheetIds, batchId, userId, isNegativeOnly, negativeType, adjustmentType, isForceGarnishmentsRefund, isUseOriginalResidentGeoCode, isUseOriginalFederalStateW4, isRefundOriginalFees, isForceMtfRefund, isReduceFwtToAvoidRecoup, isReduceSwtToAvoidRecoup, isCheckReissue, isNetReturned, targetEorEmployeeId, targetSns, voidType, batchNotes, customerNotes, isPensionAdjustment, isDoNotReCalculateEmployerTaxes, isDoNotReCalculateEmployeeTaxes, isDoNotReCalculateWorkersComp, isDoNotReCalculateHandlingFees, adjustmentReason);
			List<TimecardHeaderDto> positiveTimecards = new ArrayList<TimecardHeaderDto>();
			
			if ("CREDIT_DEBIT".equalsIgnoreCase(adjustmentType) && isPensionAdjustment == 1) {
				positiveTimecards = voidAdjustmentService.getPositiveTimecardsByBatch(batchId);
				if (positiveTimecards != null) {
					voidAdjustmentService.recalcFringesForPensionAdjustments(positiveTimecards);
				}
			}
		}
		return message;
	}
}
