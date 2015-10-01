package com.capspay.dao.eor;

import java.util.List;
import com.capspay.dto.eor.EorDto;
import com.capspay.model.eor.Eor;

public interface EorDao {

	List<EorDto> getEorList();
	Eor saveOrUpdateEor(Eor eor);
	List<Eor> getEorComboList(String filterParam);
}
