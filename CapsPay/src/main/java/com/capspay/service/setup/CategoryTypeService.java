package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;

public interface CategoryTypeService {

	List<CategoryTypeDto> getCategoryTypeList(Long eorId);

	CategoryTypeDto saveOrUpdateCategoryType(CategoryTypeDto categoryTypeDto);

	List<CategoryTypeComboDto> getCategoryTypeComboList(Long eorId);
	
	List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Long eorId, Long costGroupid);
}
