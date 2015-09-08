package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.CategoryType;

public interface CategoryTypeDao {

	List<CategoryType> getCategoryTypeList(Long ideor);

	CategoryType saveOrUpdateCategoryType(CategoryType categoryType);

	List<CategoryType> getCategoryTypeComboList(Long ideor, String filterParam);
}
