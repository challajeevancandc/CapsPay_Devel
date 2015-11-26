package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ProductLineDao;
import com.capspay.dto.combo.ProductLineComboDto;
import com.capspay.dto.setup.ProductLineDto;
import com.capspay.model.setup.ProductLine;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ProductLineService;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "productLineService")
@Transactional
public class ProductLineServiceImpl extends ConcurrencyControllServiceUtility implements ProductLineService {
	private static final Logger logger = LoggerFactory.getLogger(ProductLineServiceImpl.class);

	@Autowired
	ProductLineDao productLineDao;

	@Override
	public List<ProductLineDto> getProductLineList() throws Exception {
		logger.info("ProductLineServiceImpl -> getProductLineList");
		try {
			List<ProductLine> productLineList = productLineDao.getProductLineList();
			List<ProductLineDto> result = new ArrayList<ProductLineDto>();
			for (ProductLine productLine : productLineList) {
				ProductLineDto productLineDto = new ProductLineDto();
				BeanUtils.copyProperties(productLine, productLineDto);
				result.add(productLineDto);
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public ProductLineDto saveOrUpdateProductLine(ProductLineDto productLineDto) throws Exception {
		logger.info("ProductLineServiceImpl -> saveOrUpdateProductLine");
		try {
			ProductLine productLine = new ProductLine();
			
			//Concurrency control
			if (productLineDto.getProductLineId() != null && productLineDto.getProductLineId() > 0) {
				productLine = getEntityById(ProductLine.class, productLineDto.getProductLineId());
				checkConcurrencyControl(productLine.getUpdateCount(), productLineDto.getUpdateCount());
			}
			
			//Save/Update/Delete ProductLine
			BeanUtils.copyProperties(productLineDto, productLine);
			if (productLine.getProductLineId() == null || productLine.getProductLineId() <= 0) {
				productLine.setProductLineId(null);
				productLine.setUpdateCount(0);
			} else {
				productLine.setUpdateCount(productLineDto.getUpdateCount() + 1);
			}
			productLine.setUpdateDatetime(new Date());
			productLine = this.productLineDao.saveOrUpdateProductLine(productLine);
			BeanUtils.copyProperties(productLine, productLineDto);
			return productLineDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public List<ProductLineComboDto> getProductLineComboList() throws Exception {
		logger.info("ProductLineServiceImpl -> getProductLineComboList");
		List<ProductLineComboDto> productLineComboList = new ArrayList<ProductLineComboDto>();
		try {
			productLineComboList = productLineDao.getProductLineComboList();
		} catch (Exception e) {
			throw e;
		}
		return productLineComboList;
	}

	public void setProductLineDao(ProductLineDao productLineDao) {
		this.productLineDao = productLineDao;
	}
}
