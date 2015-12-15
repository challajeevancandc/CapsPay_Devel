package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.model.setup.CategoryType;

public interface CategoryTypeDao {

	List<CategoryType> getCategoryTypeList(Integer eorId);

	CategoryType saveOrUpdateCategoryType(CategoryType categoryType);

	List<CategoryTypeComboDto> getCategoryTypeComboList(Integer eorId);

	List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Integer eorId, Integer costGroupId);
}
