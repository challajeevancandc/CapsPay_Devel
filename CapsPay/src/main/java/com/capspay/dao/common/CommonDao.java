package com.capspay.dao.common;


import com.capspay.dto.common.ImportErrorsDto;
import com.capspay.dto.eor.InvoiceNumberSageExportDto;
import java.util.List;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.dto.gtn.GtnCalculatedTaxData;
import com.capspay.model.batch.FileInput;
import com.capspay.model.batch.FileReviewLog;
import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.ExternalAppProperties;
import com.capspay.model.common.ImportErrors;
import com.capspay.quartz.schedule.vo.FileDataVO;

public interface CommonDao {

	List<Country> getCountryList(String filterParam);

	List<StateDto> getStateList(Integer isEorGarnishment);
	
	List<DeductionClass> getDeductionClassComboList(String filterParam);
	
	List<EmployeeTypeComboDto> getEmployeeTypeComboList();
	
	<T> T getEntityById(Class<T> entity, Integer id);
	
	<T> T getEntityById(Class<T> entity, Long id);
	
	public void saveScheduleJobLog(String param, String jobType, String message);
	
	List<Country> getCountryListByName (String country);

	List<OriginalCheckFMSDto> getInvoiceGroupList();
	public void updateFileReference(Long invoiceGrpId, String referenceId);

	void saveAPILog(String methodName, String step, String msg, String createdBy);
	
	public UploadBatchFMSDto getBatchFileMetaData(Long batch);

	List<String> getFileFormatTypeList(String category);
	public void uploadReportFileReference (Long invoiceGrpId,String referenceId,Integer reportId, String reportFileName,Integer userId);

	void updateAuthToken(ExternalAppProperties tokenDetails);
	
	ExternalAppProperties getAuthToken(String appName, Integer appId);

	FileReviewLog saveFileReviewLog(FileReviewLog fileReviewLog);

	FileInput saveFileInputData(FileInput fileInput);

	List<FileDataVO> getClientMissingFMSOrgDetails();

	List<FileDataVO> getProjectMissingFMSOrgDetails();

	void jobStartedTime(String scheduleJob);

	List<InvoiceNumberSageExportDto> getInvoiceNumbersForSageExport();

	List<FileDataVO> getDeleteFMSOrgDetails(Boolean isClient);

	List<ImportErrorsDto> getImportErrorsList(Long sourceId, String sourceType, String severity);

	ImportErrors saveOrUpdateImportErrors(ImportErrors importErrors);

	public void saveTaxLog(String taxDataJson,Integer eorEmployeeId, Long invoiceGroupId,Long timecardHeaderId) ;

	Map<String, Object> getClientAndProjectFMSOrgDetails(Integer projectId);
}
