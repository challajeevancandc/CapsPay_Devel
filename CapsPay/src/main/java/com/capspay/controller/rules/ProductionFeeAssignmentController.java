package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.rules.ProductionFeeAssignmentDto;
import com.capspay.service.rules.ProductionFeeAssignmentService;



/**
 * Production Fee Assignment Controller
 * @author svangara
 *
 */

@RestController
public class ProductionFeeAssignmentController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ProductionFeeAssignmentController.class);
	
	@Autowired
	private ProductionFeeAssignmentService productionFeeAssignmentService;
	
	/**
	 * get all Production Fee Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/productionFeeAssignmentController/getProductionFeeAssignmentList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProductionFeeAssignmentDto> getProductionFeeAssignmentList(Integer contractId) throws Exception {
		logger.info("ProductionFeeAssignmentController -> getProductionFeeAssignmentList");
		return productionFeeAssignmentService.getProductionFeeAssignmentList(contractId);
	}
	
	/**
	 * For adding/Updating/Deleting Production Fee Assignment
	 * 
	 */
	@RequestMapping(value = "/productionFeeAssignmentController/saveOrUpdateProductionFeeAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ProductionFeeAssignmentDto saveOrUpdateProductionFeeAssignment(@RequestBody ProductionFeeAssignmentDto productionFeeAssignmentDto) throws Exception {
		logger.info("ProductionFeeAssignmentController -> saveOrUpdateProductionFeeAssignment");
		productionFeeAssignmentDto = encodeClass(ProductionFeeAssignmentDto.class, productionFeeAssignmentDto);
		return this.productionFeeAssignmentService.saveOrUpdateProductionFeeAssignment(productionFeeAssignmentDto);
	}
}
