package com.capspay.service.rules.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.ProductionFeeAssignmentDao;
import com.capspay.dto.rules.ProductionFeeAssignmentDto;
import com.capspay.model.rules.ProductionFeeAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.ProductionFeeAssignmentService;

@Service(value = "productionFeeAssignmentService")
@Transactional
public class ProductionFeeAssignmentServiceImpl extends ConcurrencyControllServiceUtility implements ProductionFeeAssignmentService {
	private static final Logger logger = LoggerFactory.getLogger(ProductionFeeAssignmentServiceImpl.class);

	@Autowired
	ProductionFeeAssignmentDao productionFeeAssignmentDao;

	/**
	 * get all Production FeeAssignment values from database and assign it to list of
	 * ProductionFeeAssignment Dto.
	 */
	@Override
	public List<ProductionFeeAssignmentDto> getProductionFeeAssignmentList(Integer contractId) throws Exception {
		logger.info("ProductionFeeAssignmentServiceImpl -> getProductionFeeAssignmentList");
		try {
			List<ProductionFeeAssignmentDto> productionFeeAssignmentList = productionFeeAssignmentDao.getProductionFeeAssignmentList(contractId);	
			return productionFeeAssignmentList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup Production FeeAssignment values to database.
	 */

	@Override
	public ProductionFeeAssignmentDto saveOrUpdateProductionFeeAssignment(ProductionFeeAssignmentDto productionFeeAssignmentDto) throws Exception {
		logger.info("ProductionFeeAssignmentServiceImpl -> saveOrUpdateProductionFeeAssignment");
		try {
			ProductionFeeAssignment productionFeeAssignment = new ProductionFeeAssignment();
			if (productionFeeAssignmentDto.getProductionFeeAssignemntId() != null && productionFeeAssignmentDto.getProductionFeeAssignemntId() > 0) {
				productionFeeAssignment = getEntityById(ProductionFeeAssignment.class, productionFeeAssignmentDto.getProductionFeeAssignemntId());
				checkConcurrencyControl(productionFeeAssignment.getUpdateCount(),productionFeeAssignmentDto.getUpdateCount());
			}
			BeanUtils.copyProperties(productionFeeAssignmentDto, productionFeeAssignment);
			
			if (productionFeeAssignment.getProductionFeeAssignemntId() == null || productionFeeAssignment.getProductionFeeAssignemntId() <= 0) {
				productionFeeAssignment.setProductionFeeAssignemntId(null);
				productionFeeAssignment.setUpdateCount(0);
			} else {
				productionFeeAssignment.setUpdateCount(productionFeeAssignmentDto.getUpdateCount() + 1);
			}
			productionFeeAssignment.setUpdateDatetime(new Date());
			
			if (productionFeeAssignment.getContractUnionScheduleId() == null || productionFeeAssignment.getContractUnionScheduleId() == 0) {
				productionFeeAssignment.setContractUnionScheduleId(null);
			}
			if (productionFeeAssignment.getContractUnionId() == null || productionFeeAssignment.getContractUnionId() == 0) {
				productionFeeAssignment.setContractUnionId(null);
			}
			if (productionFeeAssignment.getContractUnionScheduleOccupationId() == null || productionFeeAssignment.getContractUnionScheduleOccupationId() == 0) {
				productionFeeAssignment.setContractUnionScheduleOccupationId(null);
			}
			if (productionFeeAssignment.getBudgetTypeId() == null || productionFeeAssignment.getBudgetTypeId() == 0) {
				productionFeeAssignment.setBudgetTypeId(null);
			}
			if (productionFeeAssignment.getProjectCategoryId() == null || productionFeeAssignment.getProjectCategoryId() == 0) {
				productionFeeAssignment.setProjectCategoryId(null);
			}
			if (productionFeeAssignment.getProjectSpecialRuleId() == null || productionFeeAssignment.getProjectSpecialRuleId() == 0) {
				productionFeeAssignment.setProjectSpecialRuleId(null);
			}
			
			productionFeeAssignment = this.productionFeeAssignmentDao.saveOrUpdateProductionFeeAssignment(productionFeeAssignment);
			BeanUtils.copyProperties(productionFeeAssignment, productionFeeAssignmentDto);
			return productionFeeAssignmentDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setProductionFeeAssignmentDao(ProductionFeeAssignmentDao productionFeeAssignmentDao) {
		this.productionFeeAssignmentDao = productionFeeAssignmentDao;
	}

}
