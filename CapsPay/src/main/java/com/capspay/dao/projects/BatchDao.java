package com.capspay.dao.projects;

import com.capspay.dto.combo.ArrivalMethodDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.combo.PayrollSourceDto;
import com.capspay.dto.eor.PayrollInputDataDto;
import com.capspay.dto.projects.*;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.dto.timecard.TimecardDiffTotalDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.model.batch.FileInput;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.BatchDefault;
import com.capspay.model.projects.BatchGrossDefaults;
import java.util.List;
import java.util.Map;

public interface BatchDao {

	Batch findById(Long id);
	
	List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType, final Integer isClientUser, final Integer userId);
	
	List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId);
	
	List<BatchHeaderComboDto> getCurrentBatchDetailByBatchId(final Integer batchId);
	
	List<BatchDto> getBatchList(Integer clientId, Integer projectId, String batchStatus, Integer clientUser);
	
	List<BatchDefaultDto> getBatchDefaultList(Long batchId);
	
	Batch saveOrUpdateBatch(Batch batch);

	BatchDefault saveOrUpdateBatchDefault(BatchDefault batchDefault);
	
	String getBatchStatus(Long batchId);
	
	void copyBatch(Long batchId, Long batchIdTo, Integer updateUser);
	
	String checkRowInUse(Long batchId);
	
	void deleteOldPaBatchDefaults(Long batchId, Integer updateCount, Integer updateUser);
	
	void newBatchProc(Long batchId, Integer updateUser);
	
	List<BatchComboDto> getBatchComboList(Long batchId, Boolean isOpenDiffProject);

	void updateBatchStatus(Long batchId, String batchStatus, Integer updateUserId);
	
	List<PayrollSourceDto> getPayrollSourceComboList();
	
	void updateBatchArrivalDate(Long batchId, String arrivalDate, String arrivalTime);
	
	List<BatchHeaderComboDto> getWorkListBatchComboList(final Integer projectId);
	
	List<BatchLastUpdatedByDto> getBatchesLastUpdatedByComboList(String updatedBy);

	BatchDto getAutomateBatchDetails(Long payrollId, Integer userId);

	BatchDto getProjectLocationForBatch(Integer projectId);
	
	//Long getOpenBatchForProjectId(Integer projectId);
	Integer getClientActiveStatus(Integer projectId, Integer clientId);

	Integer validateBatch(Long batchId);
	
	List<BatchFileUploadDto> getFileUploadBatchDetails();
	
	List<String> getFilesForBatch(Long batchId);
	
	void updateFileRefId(String fileName, String fileRefId, Long batchId);
	
	void saveFileReviewLog(Integer fileInputId, String processType, String sourceId, String source, Integer updateUser);
	
//	public void updateReviewBatchDetails(Long batchId, Long payrollInputId, String batchStatus, Integer updateUserId);
	
	void updatedReviewLogByFileName(String fineName, String status, Long batchId, Integer updatedBy);
	
	String getBatchTypeByBatchId(Long batchId) throws Exception;
	
	String getBatchTypeByInvoiceGroupId(Long invoiceGroupId) throws Exception;

	List<Long> getBatchIdsByInvoiceGroupId(Long invoiceGroupId) throws Exception;
	
	public void updateFileRefIdByFileInputId(Integer fileInputId,String fileRefId,Integer updateUser);
	
	void updatingIsReviewedAndIsProcessedFlags(Long batchId, Integer userId);
	
	void updatingIsMasterFiledAndIsCheckKeyedFlags(Long batchId, Integer userId);

	Integer getBatchUpdateCount(Long batchId);

	List<String> validateContractType(Integer projectId);

	List<Integer> getFileInputIds(Long batchId);
	
	List<Integer> getStudioFileInputIds(Long batchId);
	
	Integer getFileInputIdByFileReferenceId (String fileReferenceId, String fileType);
	
	Long isUnclaimedBatchExist(Integer projectId, String projectName);

	List<Map<String, Object>> getBatchDetailsByBatchId(Long batchId, int outputId);

	List<Map<String, Object>>  updateBatchValidation(Long batchId);

	Map<String, Object> deleteBatchValidation(Long batchId) throws Exception;

	List<FileInput> getFileInputData(Long batchId);

	void deleteBatchFee(Long batchId,Integer updatedUser);

	List<BatchGrossDefaultHeaderDto> getBatchGrossDefaultList(Long batchId);

	void saveOrUpdateBatchGrossDefaults(BatchGrossDefaults batchGrossDefaults);

	Integer isbatchHasDefaults(Long batchId);

	void deleteBatchGrossDefaults(Integer identifier,Long batchId, Integer isDeleteAll, Integer updatedBy);

	String getWorkStartDateByBatchId(Integer batchId);

	List<TimecardPaidGrossHeaderDto> checkForExistingTimecards(Long batchId);

	Integer isProjectWhiteListed(Integer projectId);

	List<TimecardDiffTotalDto> getRoudingGrossDetails(Long batchId, Integer userId);

	Integer getIsTimecardsAvailable(Long batchId);

	List<Map<String, Object>> getFilesUploadedToFMS(Long batchId);

	List<ArrivalMethodDto> getArrivalMethodComboList();

	List<BatchDto> getBatchDefaultSetting(Integer projectId) throws Exception;

	List<Map<String, Object>> getOfficeId(Integer clientId, String email) throws Exception;

    List<Long> checkForConsolidatedBatches(Long batchId);

	Integer getMainCoordinatorOfficeId(Integer clientId) throws Exception;

	Long getInvoiceGroupIdByBatchId(Long batchId);

	List<Long> getBatchIdsByInvoice(Long invoiceGroupId, Long invoiceNumber) throws Exception;

    Integer getIsStandardTimeData(Integer projectId);

    Integer getIsStandardTimeDataFromBatch(Long batchId);

    MporOtApprovalStatusDto isLineProducerAndMpApproved(Integer projectId);

    Integer getIngestedTimecardCountByBatchId(Long batchId);
}
