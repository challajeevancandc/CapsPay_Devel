package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;

public interface CategoryTypeService {

	List<CategoryTypeDto> getCategoryTypeList(Integer eorId) throws Exception;

	CategoryTypeDto saveOrUpdateCategoryType(CategoryTypeDto categoryTypeDto) throws Exception;

	List<CategoryTypeComboDto> getCategoryTypeComboList(Integer eorId) throws Exception;

	List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Integer eorId, Integer costGroupId) throws Exception;
}
