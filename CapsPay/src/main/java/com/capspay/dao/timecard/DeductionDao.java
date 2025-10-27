package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.combo.W2CodeTypeDto;
import com.capspay.model.batch.TimecardDeduction;
import com.capspay.model.eor.BillingDeduction;
import java.util.Map;

public interface DeductionDao {
	
	public List<TimecardDeductionDto> getTimecardDeductionList(Long timecardHeaderId);
	
	public List<DeductionTypeComboDto> getTimecardDeductionTypeComboList(String deductionTypeSearch, Integer isBillableDeduction);
	
	public TimecardDeduction saveOrUpdateTimecardDeduction(TimecardDeduction timecardDeduction);

	void saveOrUpdateBillingDeduction(BillingDeduction billingDeduction);

	public List<W2CodeTypeDto> getW2CodeTypeDtoList();

	List<Map<String, Object>> getDeductionsTypes(String deduction,String calcBy) throws Exception;

    Integer verifyNegativeAdjustment(Long timecardHeaderId);	
}
