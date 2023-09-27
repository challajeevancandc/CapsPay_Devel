package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.StateMinCallDto;

public interface StateMinCallService {

	List<StateMinCallDto> getStateMinCallList(Integer unionLocalId) throws Exception;

	StateMinCallDto saveOrUpdateStateMinCall(StateMinCallDto stateMinCallDto) throws Exception;
}
