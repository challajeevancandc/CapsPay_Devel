package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ProductLineDto;

public interface ProductLineService {

	List<ProductLineDto> getProductLineList();

	ProductLineDto saveOrUpdateProductLine(ProductLineDto productLineDto);
}
