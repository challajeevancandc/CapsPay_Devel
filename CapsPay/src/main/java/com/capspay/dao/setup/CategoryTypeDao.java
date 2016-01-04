package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;
import com.capspay.model.setup.CategoryType;

public interface CategoryTypeDao {

	List<CategoryTypeDto> getCategoryTypeList(Integer eorId);

	CategoryType saveOrUpdateCategoryType(CategoryType categoryType);

	List<CategoryTypeComboDto> getCategoryTypeComboList(Integer eorId);

	List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Integer eorId, Integer costGroupId);
}
