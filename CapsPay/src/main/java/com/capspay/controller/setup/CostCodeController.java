package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.CostCodeComboDto;
import com.capspay.service.setup.CostCodeService;

@RestController
public class CostCodeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(CostCodeController.class);

	@Autowired
	private CostCodeService costCodeService;

	@RequestMapping(value = "/costCodeController/getCostCodeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<CostCodeComboDto> getCostCodeComboList(String tk1Value, String tk2Value, String tk3Value, String tk4Value, String tk5Value) throws Exception {
		List<CostCodeComboDto> costCodeComboDtoList = new ArrayList<CostCodeComboDto>();
		try {
			logger.info("costCodeController -> getCostCodeComboList");
			tk1Value = escapeHtml(tk1Value);
			tk2Value = escapeHtml(tk2Value);
			tk3Value = escapeHtml(tk3Value);
			tk4Value = escapeHtml(tk4Value);
			tk5Value = escapeHtml(tk5Value);
			costCodeComboDtoList = this.costCodeService.getCostCodeComboList(tk1Value, tk2Value, tk3Value, tk4Value, tk5Value);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return costCodeComboDtoList;
	}

	public void setCostCodeService(CostCodeService costCodeService) {
		this.costCodeService = costCodeService;
	}

}
