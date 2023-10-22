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
import com.capspay.dto.setup.StateMinCallDto;
import com.capspay.service.setup.StateMinCallService;
import com.capspay.utils.ApplicationConstants;

/**
 * 
 * @author varun.malempati
 * 
 */

@RestController
public class StateMinCallController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(StateMinCallController.class);

	@Autowired
	private StateMinCallService stateMinCallService;

	@RequestMapping(value = "/stateMinCallController/getStateMinCallList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<StateMinCallDto> getStateMinCallList(Integer unionLocalId) throws Exception {

		logger.info("StateMinCallController -> getStateMinCallList");
		List<StateMinCallDto> stateMinCallDtos = new ArrayList<StateMinCallDto>();
		if(unionLocalId != null && unionLocalId != 0) {
		stateMinCallDtos = stateMinCallService.getStateMinCallList(unionLocalId);
		}
		return stateMinCallDtos;

	}

	@RequestMapping(value = "/stateMinCallController/saveOrUpdateStateMinCall", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	StateMinCallDto saveOrUpdateStateMinCall(@RequestBody StateMinCallDto stateMinCallDto) throws Exception {
		try {
			logger.info("StateMinCallController -> saveOrUpdateStateMinCall");
			stateMinCallDto = encodeClass(StateMinCallDto.class, stateMinCallDto);
			stateMinCallDto = this.stateMinCallService.saveOrUpdateStateMinCall(stateMinCallDto);
			if (stateMinCallDto.getUpdateCount() == -1) {
				// Message if record already exists
				stateMinCallDto.setMessage("The minimum call hours already exists for the selected State/Locality and Effective Date - can not add.");
			}else {
				stateMinCallDto.setMessage(ApplicationConstants.EMPTY_STRING);
			}

		} catch (Exception e) {
			throw e;
		}
		return stateMinCallDto;

	}
}
