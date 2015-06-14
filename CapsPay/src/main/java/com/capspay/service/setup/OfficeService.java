package com.capspay.service.setup;

import java.util.List;

import com.capspay.model.setup.Office;

public interface OfficeService {

	List<Office> getOfficesList();
	void saveOrUpdateOffice(Office office);
}
