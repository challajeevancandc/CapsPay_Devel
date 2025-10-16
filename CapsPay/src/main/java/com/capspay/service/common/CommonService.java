package com.capspay.service.common;

import com.capspay.dto.eor.InvoiceNumberSageExportDto;
import java.util.List;

import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.FileFormatTypeDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.dto.timecard.HourTimecardDto;

public interface CommonService {

	List<CountryDto> getCountryList(String filterParam);

	List<StateDto> getStateList(Integer isEorGarnishment);

	List<DeductionClassComboDto> getDeductionClassComboList(String filterParam);
	
	List<EmployeeTypeComboDto> getEmployeeTypeComboList() throws Exception;
	public List<OriginalCheckFMSDto> getInvoiceGroupList();
	public void updateFileReference(Long invoiceGrpId,String referenceId);
	
	public UploadBatchFMSDto getBatchFileMetaData(Long batch);
	
	List<String> getFileFormatTypeList(String category) throws Exception;

	List<InvoiceNumberSageExportDto> getInvoiceNumbersForSageExport();

	void updateInvoiceNumberTImestamp(Long invoiceId) throws Exception;
    void mapImportTimeCardEmployee(HourTimecardDto hourTimecard);
}

