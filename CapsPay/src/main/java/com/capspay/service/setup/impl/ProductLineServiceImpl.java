package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ProductLineDao;
import com.capspay.dto.setup.ProductLineDto;
import com.capspay.model.setup.ProductLine;
import com.capspay.service.setup.ProductLineService;

/**
 * This service class performs CRUD operation for the ax_product_line(setup
 * ProductLine) table
 * 
 * @author svangara
 * 
 */
@Service(value = "productLineService")
@Transactional
public class ProductLineServiceImpl implements ProductLineService {
	private static final Logger logger = LoggerFactory.getLogger(ProductLineServiceImpl.class);

	@Autowired
	ProductLineDao productLineDao;

	/**
	 * get all ProductLine values from database and assign it to list of
	 * ProductLine dtos.
	 */
	@Override
	public List<ProductLineDto> getProductLineList() {
		List<ProductLine> productLineList = productLineDao.getProductLineList();
		logger.info("ProductLineServiceImpl -> getProductLineList");
		List<ProductLineDto> result = new ArrayList<ProductLineDto>();
		for (ProductLine productLine : productLineList) {
			ProductLineDto productLineDto = new ProductLineDto();
			BeanUtils.copyProperties(productLine, productLineDto);
			result.add(productLineDto);
		}
		return result;
	}

	/**
	 * adding/updating setup ProductLine values to database.
	 */

	@Override
	public ProductLineDto saveOrUpdateProductLine(ProductLineDto productLineDto) {
		ProductLine productLine = new ProductLine();
		BeanUtils.copyProperties(productLineDto, productLine);
		if (productLine.getProductLineId() <= 0) {
			productLine.setProductLineId(null);
		}
		productLine = this.productLineDao.saveOrUpdateProductLine(productLine);
		logger.info("ProductLineServiceImpl -> saveOrUpdateProductLine");
		BeanUtils.copyProperties(productLine, productLineDto);
		return productLineDto;
	}

	public void setProductLineDao(ProductLineDao productLineDao) {
		this.productLineDao = productLineDao;
	}
}
