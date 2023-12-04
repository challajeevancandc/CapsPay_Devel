package com.capspay.dao.common;

import java.util.Date;
import java.util.List;
import java.util.Map;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.ExternalAppProperties;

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
	Map<String,Object> validateToken(String appName,Integer appId);
	void updateToken(String appName,Integer appId,String token,Long propertyID);

	ExternalAppProperties validateAuthToken(String appName, Integer appId);

	void updateAuthToken(String appName, Integer appId, String token, Long propertyID, Date expiryDateTime, String requestedBy);
}
