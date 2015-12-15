package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.ProductionFeeAssignmentDto;
import com.capspay.model.rules.ProductionFeeAssignment;

public interface ProductionFeeAssignmentDao {

	List<ProductionFeeAssignmentDto> getProductionFeeAssignmentList(Integer contractId);

	ProductionFeeAssignment saveOrUpdateProductionFeeAssignment(ProductionFeeAssignment productionFeeAssignment);
	
}
