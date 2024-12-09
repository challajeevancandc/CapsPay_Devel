package com.capspay.dao.batch;

import java.util.List;
import java.util.Map;

import com.capspay.dto.batch.ApproveBatchDto;
import com.capspay.dto.batch.LookupEmployeeData;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.batch.TimecardHeaderDetailsDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.SagTypeDto;
import com.capspay.dto.common.TimecardDetailsResponseDto;
import com.capspay.dto.eor.EorEmployeeCloneSSNListDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.projects.ETCProjectAdminDataDto;
import com.capspay.dto.security.ClientUserEmailDto;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.FileInputDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.timecard.TimecardHeader;

public interface TimecardDao {
	
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize, String filterParams);
	
	public TimecardHeaderDetailsDto getBatchTotals(Long batchId);
	
	public TimecardHeaderDetailsDto getTimecardFlagsAndErrorCount(Long batchId);
	
	public TimecardHeaderDetailsDto getTimecardStatus(Long batchId, Integer isClientUser);
	
	public Integer approveBatch(Long batchId, Integer updateUser);
	
	public Integer reOpenBatch(Long batchId, Integer updateUser);
	
	public Integer submitBatch(Long batchId, Integer updateUser);
	
	public Integer completeBatch(Long batchId, Integer updateUser);
	
	public Integer reviewBatch(Long batchId, Integer updateUser);
	
	public Integer deleteTimecards(Integer updateUser, String timecardHeaderIds, Integer isOverriden);
	
	public List<OccupationcodeComboDto> getOccupationCodeList(Integer projectEmployeeId);
	
	public TimecardHeader saveOrUpdateTimecardHeader(TimecardHeader timecardHeader);

	public TimecardHeader getTimecardHeaderById(Long timecardHeaderId);

	public void updateTimecardHeaderProjectEmployeeId(Long timecardHeaderId, int projectEmployeeId, int eorEmployeeId, int updateUser);
	
	public Integer moveTimecardsToOtherBatch(String timecardHeaderIds, Long targetBatchId, Integer updateUser);
	
	List<BatchComboDto> getTargetBatchList(Integer isClientUser,Integer projectId, String batchType, Long batchId) throws Exception;
	
	SagTypeDto checkHavingSagTimecards(Long targetBatchId, Long sourceBatchId);
	
	void changeLocation(String timecardHeaderIds, Integer targetLocationId , Integer targetProjectLocationId, String targetWorkState, Integer updateUser);
	
	List<LookupEmployeeData> getLookupEmployeeSearchList(String sscn, String lastName, String firstName, Integer projectId, int isVenue);
	
	public List<TimecardDto> getBatchStatus(Long batchId);
	
	public Integer rejectBatch(Long batchId, Integer updateUser);
	
	public List<ETCProjectAdminDataDto> rejectEtcBatch(Long batchId, Integer updateUser) throws Exception;
	
	Integer getTimecardsWithNullEorEmployee(Long batchId);
	
	void updateTchOccupation(Integer occupationId, Integer updateUser, Long timecardHeaderId);
	
	List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId, Long batchId);
	
	List<TimeCardMessageDto> getErrorsListForBatch(Long batchId);
	
	ClientUserEmailDto getBatchDetails(Long batchId);
	
	List<ApproveBatchDto> getBatchErrors(Long batchId);
	
	void updateSubmittedDateInBatch(Long batchId);
	
	List<EorEmployeeCloneSSNListDto> getSSNListForCloneTimecards(String sscn, Integer eorId);
	
	String cloneTimecards(Long timecardHeaderId, String eorEmployeeIds, Integer updateUser);

	public Integer getHomePlanContract(Integer unionlocalId, Integer eorEmployeeId);

	public Integer isHomePlanContract(Integer contractId);

	String checkBatchIsAdjustment(Long batchId);
	
	void updatePayrollSourceForETCBatch(Long batchId);

	public String getPayrollSourcePackageId(Long batchId);
	
	public List<AutomationInput> getUnprocessedPayrollIds();
	
	public Integer uploadReviewTimecardFile(String newFileName, Long batchId, Integer createdBy, String fileType, String sourceType, String processType ,String exceptionMessage) throws Exception;
	
	public Integer reOpenCancelledBatch(Long batchId, Integer updateUser);
	
	public List<FileInputDto> getTcReviewBatchFileReferenceId(Long batchId);
	
	public List<TimeCardMessageDto> getWarningListForBatch(Long batchId);

	Integer submitInternalBatch(Long batchId, Integer updateUser);
	
	void updatingIsCalcError(String ssn, Long batchId, Integer updateUser, String fileKeys);

	List<CrewTimecardHeaderDto> checkJobTitleExpiry(Long timecardHeaderId);

	void updateIsCalcError(Long timecardHeaderId);

	List<CrewTimecardHeaderDto> checkJobTitleExpiryForHourCard(Long timecardHeaderId);

	Map<String, Integer> isBatchesValid(Long targetBatchId, Long sourceBatchId, String timecardHeaderIds);

	List<Map<String, Object>> getTimcardDetails(Long batchId, Long timecardHeaderId, Integer outputId);

	Integer getTimecardCountByTimecardHeaderId(Long batchId, String timecardHedaerIds);

	Integer validateTimecardHeaderId(Long timecardHedaerId);

	List<Map<String, Object>> getTimecardDetailsByBatchId(Long batchId, Long timecardHeaderId, Integer outputId);

	Integer isFileUploaded(Long batchId);

	void saveTimecardHeader(TimecardHeader timecardHeader);
	public ClientUserEmailDto getBatchDetailsForClientAdmin(Long batchId, Integer userId);

    Integer getGrossOccupationId(Long timecardHeaderId,List<Long> timecardGrossId);

	Integer getFileInputIdByFileName(String fileName) throws  Exception;

	List<Map<String, Object>> getTimecardHedaerIdList(Long batchId) throws Exception;

	Map<String, Integer> checkTimecardsComputed(Long batchId) throws Exception;

	public  void updateTchOccupation (Long timecardHeaderId, Integer occupationId) throws Exception;
}
