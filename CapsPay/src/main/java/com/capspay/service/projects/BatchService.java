package com.capspay.service.projects;

import com.capspay.dto.combo.ArrivalMethodDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.combo.PayrollSourceDto;
import com.capspay.dto.projects.*;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.model.projects.Batch;
import org.json.simple.JSONObject;

import java.util.List;
import com.capspay.model.projects.BatchGrossDefaults;
import java.util.Map;

public interface BatchService {

	List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType, final Integer isClientUser, final Integer userId) throws Exception;

	List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId) throws Exception;
	
	List<BatchHeaderComboDto> getCurrentBatchDetailByBatchId(final Integer batchId) throws Exception;

	List<BatchDto> getBatchList(Integer clientId, Integer projectId, String batchStatus, Integer clientUser) throws Exception;
	
	List<BatchDefaultDto> getBatchDefaultList(Long batchId) throws Exception;

	BatchDto saveOrUpdateBatch(BatchDto batchDto) throws Exception;

	List<BatchComboDto> getBatchComboList(Long batchId, Boolean isOpenDiffProject) throws Exception;
	
	List<PayrollSourceDto> getPayrollSourceComboList() throws Exception;
	
	List<BatchHeaderComboDto> getWorkListBatchComboList(final Integer projectId) throws Exception;
	
	List<BatchLastUpdatedByDto> getBatchesLastUpdatedByComboList(String updatedBy) throws Exception;
	
	Long automateSaveOrUpdateBatch(Long payrollId, Integer userId) throws Exception;
	
	Integer getClientActiveStatus(Integer projectId, Integer clientId);

	public void updateFileRefIdByFileInputId(Integer fileInputId, String fileRefId,Integer updateUser);
	
	void updatingIsReviewedAndIsProcessedFlags(Long batchId,Integer userId);
	
	void updatingIsMasterFiledAndIsCheckKeyedFlags(Long batchId,Integer userId);

	String validateDeleteTimecard(Long batchId, List<Long> timecardHeaderIds) throws Exception;

	String batchServiceValidations(BatchDto batchDto, String step) throws Exception;

	BatchDto SetBatchDefaults(BatchDto batchDto, String step) throws Exception;

	public String getBatchStatusByBatchId(Long batchId);

	public String updateBatchValidation(Long batchId,String batchStatus);

	JSONObject uploadToFMSPayrollBackupTemplate(BatchFileUploadDto batchFileUploadDto ) throws Exception;

	String deleteBatch(Long batchId, Integer updateUser) throws Exception;

    List<BatchGrossDefaultHeaderDto> getBatchGrossDefaultList(Long batchId);

	BatchGrossDefaultDetailDto saveOrUpdateBatchGrossHeader(BatchGrossDefaultDetailDto batchGrossDefaultDetailDto) throws Exception;

	List<BatchGrossDefaultsDto>  saveOrUpdateBatchDefaultDetail (List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception;

	List<BatchGrossDefaultsDto> deleteBatchGrossDefaults(List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception;

	List<TimecardPaidGrossHeaderDto> checkForExistingTimecards(Long  batchId) throws Exception;

	void updatePaidGrossForTimecards(List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtos) throws Exception;

	Map<String,Object> getBatchDetailsByBatchId(Long batchId)throws Exception;

	Integer getIsTimecardsAvailable(Long batchId) throws Exception;

	List<Map<String, Object>> getFilesUploadedToFMS(Long batchId) throws Exception;

	List<ArrivalMethodDto> getArrivalMethodComboList()  throws Exception;

	List<BatchDto> getBatchDefaultSetting(Integer projectId) throws Exception;

	List<Map<String, Object>> getOfficeId(Integer clientId, String email) throws Exception;

	List<Long> getBatchIdsByInvoiceGroupId(Long invoiceGroupId) throws Exception;

	public String calculateDueDate(String arrivalDate, String arrivalTime) throws Exception;

	void updateTaxFrequenciesForTimecards(Long batchId, String taxFrequency) throws Exception;

	Integer getMainCoordinatorOfficeId(Integer clientId) throws Exception;

	void updateCheckPrintDate(List<Long> batchId, String checkPrintDate, int fromBatch) throws Exception;

    Integer getIsStandardTimeData(Integer projectId);

    Batch getBatchById(Long batchId) throws Exception;

    MporOtApprovalStatusDto isLineProducerAndMpApproved(Integer projectId);
}
