package com.capspay.controller.setup;

import java.util.ArrayList;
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
import com.capspay.dto.combo.ProductLineComboDto;
import com.capspay.dto.setup.ProductLineDto;
import com.capspay.service.setup.ProductLineService;

/**
 * This controller is used to perform CRUD operation on ax_product_line(setup
 * ProductLine) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class ProductLineController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ProductLineController.class);

	@Autowired
	private ProductLineService productLineService;

	/**
	 * get all ProductLine list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/productLineController/getProductLineList", method = RequestMethod.GET)
	@ResponseBody
	public List<ProductLineDto> getProductLineList() throws Exception {
		logger.info("ProductLineController -> getProductLineList");
		List<ProductLineDto> productLineDtos = productLineService.getProductLineList();
		return productLineDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// ax_product_line(ProductLine) table data
	@RequestMapping(value = "/productLineController/saveOrUpdateProductLine", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ProductLineDto saveOrUpdateProductLine(@RequestBody ProductLineDto productLineDto) throws Exception {
		try {
			logger.info("ProductLineController -> saveOrUpdateProductLine");
			productLineDto = this.productLineService.saveOrUpdateProductLine(productLineDto);
			return productLineDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/productLineController/getProductLineComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<ProductLineComboDto> getProductLineComboList() throws Exception {
		logger.info("ProductLineController -> getProductLineComboList");
		List<ProductLineComboDto> productLineComboList = new ArrayList<ProductLineComboDto>();
		try {
			productLineComboList = this.productLineService.getProductLineComboList();
		} catch (Exception e) {
			throw e;
		}
		return productLineComboList;		
	}
	
	public void setProductLineService(ProductLineService productLineService) {
		this.productLineService = productLineService;
	}
}
