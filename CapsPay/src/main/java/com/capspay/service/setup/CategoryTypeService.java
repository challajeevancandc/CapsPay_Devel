package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.CategoryTypeDto;

/**
 * Service layer to access the all setup CategoryType list 
 * @author svangara
 *
 */
public interface CategoryTypeService {

	List<CategoryTypeDto> getCategoryTypeList(Long ideor);
	CategoryTypeDto saveOrUpdateCategoryType(CategoryTypeDto categoryTypeDto);
}
