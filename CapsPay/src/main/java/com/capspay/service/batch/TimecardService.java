package com.capspay.service.batch;

import java.lang.reflect.InvocationTargetException;
import java.text.ParseException;
import java.util.List;
import java.util.Map;

import com.capspay.dto.batch.ApproveBatchDto;
import com.capspay.dto.batch.LookupEmployeeData;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.eor.EorEmployeeCloneSSNListDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.projects.BatchGrossDefaultDetailDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.FileInputDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.quartz.schedule.vo.AuthResponse;

public interface TimecardService {
	
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize, String filter) throws Exception;
	
	public TimecardDto getTimecardHeaderDetails(Long batchId, Integer isClientUser) throws Exception;
	
	public TimecardDto updateBatch(Long batchId, Integer updateUser, String batchStatus, Integer isFlagged, Integer isErrored, Integer isContainTimecards, Integer isZeroGross, String action, String text) throws Exception;
	
	public TimecardDto deleteTimecards(Integer updateUser, String timecardHeaderIds, Integer isOverriden) throws Exception;
	
	public List<OccupationcodeComboDto> getOccupationCodeList(Integer projectEmployeeId) throws Exception;
	
	public void saveOrUpdateProjectEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser ) throws Exception;
	
	Map<String, String> generateTcReport(Map<String, String> parameters) throws Exception;

	public String matchEorEmployeeToTimecard(int eorId, Long batchId, Long timecardHeaderId, Integer projectEmployeeId, Integer clientEmployeeId, Integer eorEmployeeId, Integer updateUser) throws Exception;
	
	public String moveTimecardsToOtherBatch(String timecardHeaderIds, Long sourceBatchId, Long targetBatchId, Integer updateUser) throws Exception;
	

	List<BatchComboDto> getTargetBatchList(Integer isClientUser,Integer projectId, String batchType, Long batchId) throws Exception;

	
	void changeLocation(String timecardHeaderIds, Integer targetLocationId , Integer targetProjectLocationId, String targetWorkState, Integer updateUser) throws Exception;
	
	List<LookupEmployeeData> getLookupEmployeeSearchList(String ssn, String lastName, String firstName, Integer projectId, int isVenue) throws Exception;
	
	void saveOrUpdateLookupEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser, Integer contractId, Integer unionLocalId, Integer eorEmployeeId, Integer timecardTypeId, Integer isSickTimeAccrual) throws Exception;
	
	List<CrewTimecardHeaderDto> getCrewTimecardDtoList(Long batchId, Integer userId, Boolean onlyFlaggedTc) throws Exception;

	public void updateBatchStatus(Long batchId, Integer updateUserId, String batchStatus);

	public Map<String, String> auditReport(int batchId, int isOnlyFlagged) throws Exception;

	void processCrewTimecard(Integer userId, CrewTimecardHeaderDto crewTimecardDto)
			throws Exception, ParseException, IllegalAccessException, InvocationTargetException;
	
	List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId, Long batchId) throws Exception;
	
	List<TimeCardMessageDto> getErrorsListForBatch(Long batchId) throws Exception;
	
	void insertHtgMessages(List<TimeCardMessageDto> timecardMessageList) throws Exception;

	byte[] generateTcReportForEtc(Map<String, String> parameters) throws Exception;
	
	Integer getTimecardsWithNullEorEmployee(Long batchId) throws Exception;
	
	public Map<String, String> generateBatchEntryAuditReport(Map<String, Object> parameters) throws Exception;
	
	List<ApproveBatchDto> approveBatch(Long batchId, Integer userId);
	
	List<EorEmployeeCloneSSNListDto> ssnCloneTimecardSearch(Integer eorId, String ssn) throws Exception;
		
	String cloneTimecards(Long timecardHeaderId, String eorEmployeeIds, Integer updateUser) throws Exception;

	public Integer getHomePlanContract(Integer unionlocalId, Integer eorEmployeeId) throws Exception;

	public Integer isHomePlanContract(Integer contractId) throws Exception;

	public String getBatchStatus(Long batchId) throws Exception;

	public String getPreSignedURLByFileID(String fileId) throws Exception;

	public String getPayrollSourcePackageId(Long batchId) throws Exception;
	
	public Integer validateBatch(Long batchId);
	
	public Integer uploadReviewTimecardFile(String newFileName, Long batchId, Integer createdBy,String exceptionMessage) throws Exception;
	
	public  AuthResponse authenticate(String requestedBy) throws Exception ;
	
	public List<FileInputDto> getTcReviewBatchFileReferenceId(Long batchId);
	
	public String cancelledTimecardReview(String fileId, Long batchId, Integer updateUser) throws Exception;
	
	public List<TimeCardMessageDto> getWarningListForBatch(Long batchId) throws Exception;
	
	public void processSelectTcrReport(Map<String, String> resultMap, Map<String, String> parameter) throws Exception;
	
	void processUploadNotes(Map<String, String> resultMap, Map<String, String> parameter) throws Exception;

	String validateFilename(String filename) throws Exception;
	
	String getBatchTypeByBatchId(Long batchId) throws Exception;
	
	String getBatchTypeByInvoiceGroupId(Long invoiceGroupId) throws Exception;

	public String validateMoveTimecards(Long targetBatchId, Long sourceBatchId, List<Long> timecardHeaderIds);

	String getTimcardDetails(Long batchId, Long timecardHeaderId)throws Exception;

	String getTimecardDetailsByBatchId(Long batchId, Long timecardHeaderId)throws Exception;
	void isFileUploaded(Long batchId) throws Exception;


	Integer getGrossOccupationId(Long timecardHeaderId) throws Exception;

	void updateTimeCardStatus(TimecardPaidGrossHeaderDto timecardHeaderDto, Integer queueStatus) throws Exception;

	void updateTimeCardStatusFirst(TimecardPaidGrossHeaderDto timecardHeaderDto, Integer queueStatus) throws Exception;

	public  void updateTchOccupationId (Long timecardHeaderId, Integer occupationId) throws Exception;

	public List<Integer> getTimecardHeaderIdByBatchId(Long batchId);

	void insertFpsMessages(TimecardMessage timecardMessage) throws Exception;

	String getFpsTimecardWarningMessages(Integer timecardHeaderId);

}
