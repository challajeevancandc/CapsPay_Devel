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
public class GLAccountController {
	private static final Logger logger = LoggerFactory
			.getLogger(GLAccountController.class);

	@Autowired
	private GLAccountService glAccountService;

	/**
	 * get all GLAccount list of setup section
	 * 
	 * @return
	 */

	@RequestMapping(value = "/glAccountController/getGLAccountList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<GLAccountDto>> getGLAccountList(
			@RequestParam Integer page, @RequestParam Integer startIndex,
			@RequestParam Integer pageSize, @RequestParam String sortColumn,
			@RequestParam String sortDirection, String filter) {
		try {
			logger.info("GLAccountController -> getGLAccountList");
			List<GLAccountDto> glAccountDtos = glAccountService
					.getGLAccountList(page, startIndex, pageSize, sortColumn,
							sortDirection, filter);
			Long totalRecords = glAccountService.getTotalGLAccount(filter);

			ResponseList<List<GLAccountDto>> response = new ResponseList<List<GLAccountDto>>(
					glAccountDtos, totalRecords, true);

			return response;

		} catch (Exception e) {
			return new ResponseList<List<GLAccountDto>>(null, 0L, false);
		}

	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * pr_gl_acct(GLAccount) table data
	 * 
	 */
	@RequestMapping(value = "/glAccountController/saveOrUpdateGLAccount", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	GLAccountDto saveOrUpdateGLAccount(@RequestBody GLAccountDto glAccountDto) {
		try {
			logger.info("GLAccountController -> saveOrUpdateGLAccount");
			glAccountDto = this.glAccountService
					.saveOrUpdateGLAccount(glAccountDto);
			glAccountDto.setSuccess(true);
			return glAccountDto;
		} catch (Exception e) {
			e.printStackTrace();
			return glAccountDto;
		}
	}
	
	/**
	 * this return all glAccount Combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/glAccountController/getGLAccountComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<GLAccountComboDto> getGLAccountComboList(String filterParam) {
		logger.info("GLAccountController -> getGLAccountComboList");
		List<GLAccountComboDto> glAccountComboDtoList = this.glAccountService
				.getGLAccountComboList(filterParam);
		return glAccountComboDtoList;
	}

	public void setGlAccountService(GLAccountService glAccountService) {
		this.glAccountService = glAccountService;
	}

}
