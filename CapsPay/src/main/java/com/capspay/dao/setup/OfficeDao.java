package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.model.setup.Office;

public interface OfficeDao {

	List<OfficeDto> getOfficeList(Integer eorId);

	Office saveOrUpdateOffice(Office office);

	List<OfficeComboDto> getOfficeComboList(Integer isVirtualOffice);
}
