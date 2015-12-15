package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.ProductionFeeAssignmentDto;

public interface ProductionFeeAssignmentService {

	List<ProductionFeeAssignmentDto> getProductionFeeAssignmentList(Integer contractId) throws Exception;

	ProductionFeeAssignmentDto saveOrUpdateProductionFeeAssignment(ProductionFeeAssignmentDto productionFeeAssignmentDto) throws Exception;
	
}
