package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.GLAccountComboDto;
import com.capspay.dto.eor.GLAccountDto;
import com.capspay.service.eor.GLAccountService;
import com.capspay.utils.ResponseList;

/**
 * This controller is used to perform CRUD operation on pr_gl_acct(setup
 * GLAccount) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class GLAccountController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(GLAccountController.class);

	@Autowired
	private GLAccountService glAccountService;

	/**
	 * get all GLAccount list of setup section
	 * 
	 * @return
	 */

	@RequestMapping(value = "/glAccountController/getGLAccountList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<GLAccountDto>> getGLAccountList (
			@RequestParam Integer page, @RequestParam Integer startIndex,
			@RequestParam Integer pageSize, @RequestParam String sortColumn,
			@RequestParam String sortDirection, String filter) throws Exception {
		logger.info("GLAccountController -> getGLAccountList");
		try {
			sortDirection = escapeHtml(sortDirection);
			sortColumn = escapeHtml(sortColumn);
			filter = escapeHtml(filter);
			filter = unescapeHtml(filter);
			List<GLAccountDto> glAccountDtos = glAccountService.getGLAccountList(page, startIndex, pageSize, sortColumn,sortDirection, filter);
			Integer totalRecords = glAccountService.getTotalGLAccount(filter);

			ResponseList<List<GLAccountDto>> response = new ResponseList<List<GLAccountDto>>(glAccountDtos, totalRecords, true);

			return response;

		} catch (Exception e) {
			throw e;
			//return new ResponseList<List<GLAccountDto>>(null, 0L, false);
		}

	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * pr_gl_acct(GLAccount) table data
	 * 
	 */
	@RequestMapping(value = "/glAccountController/saveOrUpdateGLAccount", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	GLAccountDto saveOrUpdateGLAccount(@RequestBody GLAccountDto glAccountDto) throws Exception {
		logger.info("GLAccountController -> saveOrUpdateGLAccount");
		try {
			glAccountDto = encodeClass(GLAccountDto.class, glAccountDto);
			glAccountDto = this.glAccountService.saveOrUpdateGLAccount(glAccountDto);
			return glAccountDto;
		} catch (Exception e) {
		     throw e;
		}
	}
	
	/**
	 * this return all glAccount Combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/glAccountController/getGLAccountComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<GLAccountComboDto> getGLAccountComboList(String filterParam) throws Exception {
		logger.info("GLAccountController -> getGLAccountComboList");
		filterParam = escapeHtml(filterParam);
		List<GLAccountComboDto> glAccountComboDtoList = this.glAccountService.getGLAccountComboList(filterParam);
		return glAccountComboDtoList;
	}

	public void setGlAccountService(GLAccountService glAccountService) {
		this.glAccountService = glAccountService;
	}

}
