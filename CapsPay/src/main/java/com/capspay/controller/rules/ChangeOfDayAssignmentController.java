package com.capspay.controller.rules;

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
import com.capspay.dto.rules.ChangeOfDayAssignmentDto;
import com.capspay.service.rules.ChangeOfDayAssignmentService;



/**
 * Change Of Day Assignment Controller
 * @author svangara
 *
 */

@RestController
public class ChangeOfDayAssignmentController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ChangeOfDayAssignmentController.class);
	
	@Autowired
	private ChangeOfDayAssignmentService changeOfDayAssignmentService;
	
	/**
	 * get all Change Of Day Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/changeOfDayAssignmentController/getChangeOfDayAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<ChangeOfDayAssignmentDto> getChangeOfDayAssignmentList(Long contractId) throws Exception {
		logger.info("ChangeOfDayAssignmentController -> getChangeOfDayAssignmentList");
		List<ChangeOfDayAssignmentDto> changeOfDayAssignmentDto=new ArrayList<ChangeOfDayAssignmentDto>();
		try {
			changeOfDayAssignmentDto = changeOfDayAssignmentService.getChangeOfDayAssignmentList(contractId);

		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return changeOfDayAssignmentDto;
	}
	
	/**
	 * For adding/Updating/Deleting Change Of Day Assignment
	 * 
	 */
	@RequestMapping(value = "/changeOfDayAssignmentController/saveOrUpdateChangeOfDayAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ChangeOfDayAssignmentDto saveOrUpdateChangeOfDayAssignment(@RequestBody ChangeOfDayAssignmentDto changeOfDayAssignmentDto) throws Exception {
		try {
			changeOfDayAssignmentDto = this.changeOfDayAssignmentService.saveOrUpdateChangeOfDayAssignment(changeOfDayAssignmentDto);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return changeOfDayAssignmentDto;
	}
}
