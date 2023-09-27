package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.StateMinCallDto;
import com.capspay.model.setup.StateMinCall;

public interface StateMinCallDao {

	List<StateMinCallDto> getStateMinCallList(Integer unionLocalId);

	StateMinCall saveOrUpdateStateMinCall(StateMinCall stateMinCall);

}
