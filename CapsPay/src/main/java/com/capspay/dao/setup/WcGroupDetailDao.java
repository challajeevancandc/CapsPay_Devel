package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.WcCode;
import com.capspay.model.setup.WcGroupDetail;

public interface WcGroupDetailDao {

	List<WcGroupDetail> getWcGroupDetailList(Integer wcGroupId, String state);

	WcGroupDetail saveOrUpateWcGroupDetail(WcGroupDetail wcGroupDetail);

	WcCode getWcCodeById(final Integer wcCodeId);
}
