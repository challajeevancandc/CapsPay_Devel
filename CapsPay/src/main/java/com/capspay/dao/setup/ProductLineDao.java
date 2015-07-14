package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ProductLine;

public interface ProductLineDao {

	List<ProductLine> getProductLineList();

	ProductLine saveOrUpdateProductLine(ProductLine productLine);
}
