package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;

public interface CategoryTypeService {

	List<CategoryTypeDto> getCategoryTypeList(Long eorId) throws Exception;

	CategoryTypeDto saveOrUpdateCategoryType(CategoryTypeDto categoryTypeDto) throws Exception;

	List<CategoryTypeComboDto> getCategoryTypeComboList(Long eorId) throws Exception;
	
	List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Long eorId, Long costGroupId) throws Exception;
}
