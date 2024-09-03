package com.capspay.dao.common;



import java.sql.Timestamp;

import java.util.Date;
import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.eor.InvoiceNumberSageExportDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.model.batch.FileInput;
import com.capspay.model.batch.FileReviewLog;
import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.ExternalAppProperties;
import com.capspay.quartz.schedule.vo.FileDataVO;

import java.util.List;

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
	
	public void uploadReportFileReference (Long invoiceGrpId,String referenceId,Integer reportId, String reportFileName,Integer userId);
	
	public UploadBatchFMSDto getBatchFileMetaData(Long batch);

	List<String> getFileFormatTypeList(String category);


	void saveAPILog(String methodName, String step, String msg, String createdBy);
	
	ExternalAppProperties getAuthToken(String appName, Integer appId);

	void updateAuthToken(ExternalAppProperties tokenDetails);

	List<FileDataVO> getClientMissingFMSOrgDetails();

	List<FileDataVO> getProjectMissingFMSOrgDetails();

	FileReviewLog saveFileReviewLog(FileReviewLog fileReviewLog);

	FileInput saveFileInputData(FileInput fileInput);

	List<InvoiceNumberSageExportDto> getInvoiceNumbersForSageExport();

	void updateInvoiceNumberTImestamp(Integer invoiceNumber);

	void jobStartedTime(String scheduleJob);

	//Map<String,Object> validateToken(String appName,Integer appId);
	//void updateToken(String appName,Integer appId,String token,Long propertyID);
	ExternalAppProperties validateAuthToken(String appName, Integer appId);
}
