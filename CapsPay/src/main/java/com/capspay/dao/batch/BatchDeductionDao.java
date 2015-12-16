package com.capspay.dao.batch;

import java.util.List;

import com.capspay.dto.batch.BatchDeductionDto;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.model.batch.BatchDeduction;

public interface BatchDeductionDao {
	
	public List<DeductionTypeDto> getDeductionTypeComboList(String lookup, Integer isUnionDeduction, Integer isAllowForBatch, Integer isAllowForTc, Integer isRestrictToClient);
	
	public List<BatchDeductionDto> getBatchDeductionList(Long batchId);
	
	public BatchDeduction saveOrUpdateBatchDeduction(BatchDeduction batchDeduction);
	
	public Integer updateTimecardFlatRateDeduction(TimecardDeductionDto timecardDeductionDto);
	
	public Integer insertTimecardFlatRateDeduction(TimecardDeductionDto timecardDeductionDto);
	
	public Integer updateTimecardPercentageRateDeduction(TimecardDeductionDto timecardDeductionDto);
	
	public Integer insertTimecardPercentageRateDeduction(TimecardDeductionDto timecardDeductionDto);
	
	public String getBatchStatusById(Long batchId);

}
