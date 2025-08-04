package com.capspay.service.timecard;

import java.util.List;

import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.combo.W2CodeTypeDto;
import com.capspay.model.eor.BillingDeduction;
import java.util.Map;

public interface DeductionService {

	public List<TimecardDeductionDto> getTimecardDeductionList( Long timecardHeaderId ) throws Exception;	
	
	public List<DeductionTypeComboDto> getTimecardDeductionTypeComboList(String deductionTypeSearch, Integer isBillableDeduction) throws Exception;
	
	public TimecardDeductionDto saveOrUpdateTimecardDeduction(TimecardDeductionDto timecardDeductionDto) throws Exception;

	void saveOrUpdateBillingDeduction(BillingDeduction billingDeduction);

	public TimecardDeductionDto saveOrUpdateTimecardDeduction(TimecardDeductionDto timecardDeductionDto, boolean skipConcurrencyCheck) throws Exception;

	public List<W2CodeTypeDto> getW2CodeTypeDtoList();

	String saveModifiedTkValues(String params);

	List<Map<String, Object>> getDeductionsTypes(String deduction,String calcBy) throws Exception;
	
}
