package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.model.setup.CategoryType;

public interface CategoryTypeDao {

	List<CategoryType> getCategoryTypeList(Long eorId);

	CategoryType saveOrUpdateCategoryType(CategoryType categoryType);

	List<CategoryTypeComboDto> getCategoryTypeComboList(Long eorId);
	
	List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Long eorId, Long costGroupId);
}
