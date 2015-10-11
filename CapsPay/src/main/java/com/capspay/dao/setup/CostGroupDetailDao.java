package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.CostGroupDetailDto;

/**
 * @author jgosala
 *
 */
public interface CostGroupDetailDao {
	
	List<CostGroupDetailDto> getCostGroupDetailList(Long costGroupId, String costCode, Long categoryTypeId);
}
