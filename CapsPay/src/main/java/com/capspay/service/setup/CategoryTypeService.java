package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.CategoryTypeDto;

public interface CategoryTypeService {

	List<CategoryTypeDto> getCategoryTypeList(Long ideor);

	CategoryTypeDto saveOrUpdateCategoryType(CategoryTypeDto categoryTypeDto);
}
