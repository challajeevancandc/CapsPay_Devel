package com.capspay.service.symmetry;

import com.capspay.dto.symmetry.TaxIDListResponseDTO;

public interface TaxIdListService {

    Boolean saveTaxItems(TaxIDListResponseDTO taxItemList) throws Exception;
}
